#!/usr/bin/env python3
"""
Materialize sizeof(CPUState) / sizeof(CPUArchState) (and optionally field
offsets) for one QEMU build, without hardcoding any number.

Mechanism
---------
1. Read <build-dir>/compile_commands.json and pick a compile command for a
   target-specific .c file (it already carries -DNEED_CPU_H, -I target/<arch>,
   -I <build>/include, the per-target config-target.h, etc.).
2. Compile a tiny probe .c with that *exact* command, only swapping the input
   and -o paths.
3. Read the sizes straight out of the resulting .o's ELF symbol table.
   Each probe is a tentative definition -> .bss -> symbol size == sizeof(T),
   and .bss costs zero bytes in the file.

This never executes anything, so it is safe for cross builds, and it does not
require the QEMU binary to carry debug info.

Usage
-----
  gen_qemu_sizes.py --build-dir /path/to/qemu/build --target i386 \
                    --out qemu_cpu_sizes.h
  gen_qemu_sizes.py --build-dir ... --target i386 \
                    --offset 'CPUArchState:regs[0]' \
                    --offset 'CPUArchState:xmm_regs[0]'

  # x86: collect CPUArchState.sse_status (a float_status field) and offsets
  # of individual float_status members measured from CPUArchState.
  gen_qemu_sizes.py --build-dir ... --target i386 \
                    --sse-status \
                    --sse-status-member float_rounding_mode \
                    --sse-status-member float_exception_flags

The x86 float_status probes emit, among others:
  QEMU_SIZEOF_FLOAT_STATUS
  QEMU_SIZEOF_CPUARCHSTATE_SSE_STATUS
  QEMU_OFFSETOF_CPUARCHSTATE_SSE_STATUS
  QEMU_OFFSETOF_FLOAT_STATUS_<MEMBER>
  QEMU_OFFSETOF_CPUARCHSTATE_SSE_STATUS_<MEMBER>

CPUState.exit_request (the bool that cpu_exit()/qemu_cpu_kick() use to ask a
vCPU to leave generated code) is probed by default and emitted as integer
literals:
  QEMU_SIZEOF_CPUSTATE_EXIT_REQUEST
  QEMU_OFFSETOF_CPUSTATE_EXIT_REQUEST
The probe asserts the field really is bool (and therefore 1 byte); use
--exit-request-field to override the designator and --no-exit-request to skip.

Additional tentative-definition probes yield, for EVERY member of the
QEMUAOT_AUX auxiliary structure at CPUState.neg.qemuaot_aux, the byte distance
from that member to the start of CPUArchState (env):

  sizeof(CPUState) - offsetof(CPUState, neg.qemuaot_aux.<member>)

(equivalently: sizeof(CPUState) -
 (size_t)&(((CPUState*)0)->neg.qemuaot_aux.<member>)).  Each is emitted as an
INTEGER LITERAL macro DISTANCE_FROM_<MEMBER>_TO_ENV, e.g.
DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV; the historical short name
DISTANCE_FROM_SSP_TO_ENV is kept as a same-valued alias for the
shadow_stack_pointer member.  Literals are required because consumers include
qemu_cpu_sizes.h with a DIFFERENT set of QEMU headers - a sizeof() expression
would either not compile there or describe the wrong layout, and a literal also
works in #if.  Like every other value here, these come from ELF symbol sizes,
so nothing is executed and the probes work for cross builds too.

Requires: python3 + the compiler recorded in compile_commands.json.
No binutils/nm needed (ELF parsing is done here).
"""

import argparse
import json
import os
import re
import shlex
import struct
import subprocess
import sys
import tempfile

PROBE_PREFIX = "qemu_size_probe_"
OFF_PREFIX = "qemu_off_probe_"

# Dedicated probe symbols for CPUArchState.<float_status field>.
FLOAT_STATUS_DEFAULT_OWNER = "CPUArchState"
FLOAT_STATUS_DEFAULT_TYPE = "float_status"
FLOAT_STATUS_DEFAULT_FIELD = "sse_status"

FLOAT_TYPE_SIZE_PROBE = PROBE_PREFIX + "float_status_type"
FLOAT_FIELD_SIZE_PROBE = PROBE_PREFIX + "float_status_field"
FLOAT_BASE_OFF_PROBE = "qemu_float_status_base_off_probe_"
FLOAT_TYPE_MEMBER_OFF_PREFIX = "qemu_float_status_type_member_off_probe_"
FLOAT_ABS_MEMBER_OFF_PREFIX = "qemu_float_status_abs_member_off_probe_"

# Distance from each QEMUAOT_AUX member to CPUArchState.
# Sized like the other probes: array length == value + 1 (so the ELF
# symbol size minus 1 is the value), never an empty array.
#
# QEMUAOT_AUX is __attribute__((packed)) in the QEMU tree; offsetof() handles
# that correctly, so no manual packing assumptions are made here.
QEMUAOT_AUX_DEFAULT_PATH = "neg.qemuaot_aux"
QEMUAOT_AUX_DEFAULT_MEMBERS = (
    "counters_helper_default",
    "counters_helper_qemuaot",
    "counter_x86_bb",
    "counter_x86_inst",
    "counter_call_default",
    "counter_call_qemuaot",
    "aot_stack",
    "runtime_stack",
    "riscv64_thread_pointer",
    "shadow_stack_pointer",
)
AUX_DISTANCE_PROBE_PREFIX = PROBE_PREFIX + "aux_distance_"

# Legacy short name: DISTANCE_FROM_SSP_TO_ENV still refers to the
# shadow_stack_pointer member of QEMUAOT_AUX.
SSP_DISTANCE_DEFAULT_FIELD = (QEMUAOT_AUX_DEFAULT_PATH +
                              ".shadow_stack_pointer")
SSP_DISTANCE_PROBE = PROBE_PREFIX + "distance_from_ssp_to_env"

# CPUState.exit_request: bool flag set with store-release by cpu_exit() and
# read with load-acquire by the owning vCPU thread.  Emitted as literals so
# consumers (which include a different set of QEMU headers) can use #if.
EXIT_REQUEST_DEFAULT_FIELD = "exit_request"
EXIT_REQUEST_SIZE_PROBE = PROBE_PREFIX + "cpu_state_exit_request_size"
EXIT_REQUEST_OFF_PROBE = PROBE_PREFIX + "cpu_state_exit_request_off"


def distance_macro(member):
    return "DISTANCE_FROM_" + c_macro_ident(member) + "_TO_ENV"

_IDENT = r"[A-Za-z_][A-Za-z0-9_]*"
_FIELD_PATH_RE = re.compile(
    r"^" + _IDENT + r"(?:(?:\." + _IDENT + r")|(?:\[[0-9]+\]))*$")
_TYPE_NAME_RE = re.compile(
    r"^(?:(?:struct|union|enum)\s+)?" + _IDENT + r"$")


# --------------------------------------------------------------------------
# small C-name helpers
# --------------------------------------------------------------------------
def c_macro_ident(value):
    """Turn a C field/type designator into a stable uppercase macro suffix."""
    ident = re.sub(r"[^0-9A-Za-z_]+", "_", value).strip("_")
    if not ident:
        ident = "FIELD"
    if ident[0].isdigit():
        ident = "_" + ident
    return ident.upper()


def validate_c_field_path(value, optname):
    """Validate a member-designator usable in offsetof()."""
    if not _FIELD_PATH_RE.match(value):
        raise SystemExit(
            "%s expects a C member designator such as 'sse_status', "
            "'vfp.fp_status', or 'foo[0].bar'; got %r" % (optname, value))
    return value


def validate_c_type_name(value, optname):
    """Validate a simple C type/typedef name usable in sizeof()/_Generic."""
    value = value.strip()
    if not _TYPE_NAME_RE.match(value):
        raise SystemExit(
            "%s expects a C type name such as 'CPUArchState', "
            "'struct CPUArchState', or 'float_status'; got %r"
            % (optname, value))
    return value


# --------------------------------------------------------------------------
# minimal ELF symbol-size reader
# --------------------------------------------------------------------------
def elf_symbol_sizes(path):
    """{symbol_name: size} for defined symbols, from the ELF symtab."""
    with open(path, "rb") as f:
        data = f.read()

    if data[:4] != b"\x7fELF":
        raise SystemExit(f"{path}: not an ELF file")

    ei_class, ei_data = data[4], data[5]
    if ei_class not in (1, 2):
        raise SystemExit(f"{path}: unknown ELF class {ei_class}")
    is64 = ei_class == 2
    end = "<" if ei_data == 1 else ">"

    if is64:
        (e_shoff,) = struct.unpack_from(end + "Q", data, 0x28)
        e_shentsize, e_shnum, e_shstrndx = struct.unpack_from(end + "HHH", data, 0x3A)
    else:
        (e_shoff,) = struct.unpack_from(end + "I", data, 0x20)
        e_shentsize, e_shnum, e_shstrndx = struct.unpack_from(end + "HHH", data, 0x2E)

    def shdr(i):
        off = e_shoff + i * e_shentsize
        if is64:
            name, typ, _flags, _addr, offset, size, link, _info, _align, entsize = \
                struct.unpack_from(end + "IIQQQQIIQQ", data, off)
        else:
            name, typ, _flags, _addr, offset, size, link, _info, _align, entsize = \
                struct.unpack_from(end + "IIIIIIIIII", data, off)
        return name, typ, offset, size, link, entsize

    # section name table
    _, _, shstr_off, shstr_size, _, _ = shdr(e_shstrndx)
    shstr = data[shstr_off:shstr_off + shstr_size]

    symtab = None
    strtab = None
    for i in range(e_shnum):
        name, typ, offset, size, link, entsize = shdr(i)
        nm = shstr[name:shstr.index(b"\0")].decode("utf-8", "replace")
        if typ == 2:  # SHT_SYMTAB
            symtab = (offset, size, entsize, link)
    if symtab is None:
        raise SystemExit(f"{path}: no .symtab (object stripped?)")

    off, size, entsize, link = symtab
    _, _, stroff, strsize, _, _ = shdr(link)
    strtab = data[stroff:stroff + strsize]

    out = {}
    n = size // (entsize or 1)
    for k in range(n):
        o = off + k * entsize
        if is64:
            st_name, st_info, _other, st_shndx, _val, st_size = \
                struct.unpack_from(end + "IBBHQQ", data, o)
        else:
            st_name, _val, st_size, st_info, _other, st_shndx = \
                struct.unpack_from(end + "IIIBBH", data, o)
        if st_shndx == 0:  # SHN_UNDEF
            continue
        nm = strtab[st_name:strtab.index(b"\0", st_name)].decode("utf-8", "replace")
        out[nm] = st_size
    return out


# --------------------------------------------------------------------------
# locate a usable compile command
# --------------------------------------------------------------------------
def pick_command(build_dir, target, prefer=None):
    cdb = os.path.join(build_dir, "compile_commands.json")
    if not os.path.exists(cdb):
        raise SystemExit(
            f"{cdb} not found.\n"
            f"  Generate it with:  ninja -C {build_dir} -t compdb > {cdb}\n"
            f"  (or configure meson with -Dgenerate_compile_commands=true)")
    with open(cdb) as f:
        entries = json.load(f)

    def args_of(e):
        if "arguments" in e:
            return list(e["arguments"])
        return shlex.split(e["command"])

    want = [f"target{os.sep}{target}{os.sep}", f"target/{target}/"]
    cands = []
    for e in entries:
        src = e.get("file", "")
        if not src.endswith(".c"):
            continue
        if not any(w in src for w in want):
            continue
        a = args_of(e)
        # must be a real compile (-c), not a link
        if "-c" not in a:
            continue
        cands.append((src, a, e.get("directory", build_dir)))

    if not cands:
        raise SystemExit(f"no target/{target}/*.c entry in {cdb}")

    if prefer:
        for src, a, d in cands:
            if prefer in os.path.basename(src):
                return src, a, d
    # prefer a "central" file: it is most likely to pull in cpu.h
    for name in ("cpu.c", "helper.c", "translate.c", "machine.c", "op_helper.c"):
        for src, a, d in cands:
            if os.path.basename(src) == name:
                return src, a, d
    return cands[0]


PROBE_TEMPLATE = """\
/* Generated by gen_qemu_sizes.py -- do not edit. */
#include "qemu/osdep.h"
#include <stddef.h>
#include "cpu.h"
#include "hw/core/cpu.h"
#if defined(__has_include)
#  if __has_include("fpu/softfloat.h")
#    include "fpu/softfloat.h"
#  endif
#else
#  include "fpu/softfloat.h"
#endif

/* Tentative definitions: each lands in .bss, so the ELF symbol size is
   exactly sizeof(T) while costing zero bytes in the object file.
   +1 keeps the array non-empty for a zero offset. */
%(probes)s
"""


def build_probe(offsets, float_cfg=None, distance_probes=None,
                exit_request_cfg=None):
    lines = [
        "char %sCPUState[sizeof(CPUState)];" % PROBE_PREFIX,
        "char %sCPUArchState[sizeof(CPUArchState)];" % PROBE_PREFIX,
    ]

    if exit_request_cfg:
        field = exit_request_cfg["field"]
        lines += [
            "",
            "/* CPUState.%s (bool) */" % field,
            "#if defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L",
            "_Static_assert(_Generic(((CPUState *)0)->%s, bool: 1, default: 0),"
            % field,
            '               "CPUState.%s is not bool");' % field,
            "#endif",
            "typedef char qemu_cpu_state_exit_request_size_check["
            "(sizeof(((CPUState *)0)->%s) == sizeof(bool)) ? 1 : -1];" % field,
            "char %s[sizeof(((CPUState *)0)->%s)];" % (EXIT_REQUEST_SIZE_PROBE, field),
            "char %s[offsetof(CPUState, %s) + 1u];" % (EXIT_REQUEST_OFF_PROBE, field),
        ]

    for symbol, field in (distance_probes or []):
        lines.append("")
        lines.append("/* Distance from CPUState.%s to env. */" % field)
        lines.append(
            "char %s[sizeof(CPUState) - offsetof(CPUState, %s) + 1u];"
            % (symbol, field))

    if float_cfg:
        owner = float_cfg["owner"]
        ftype = float_cfg["type"]
        field = float_cfg["field"]
        members = float_cfg["members"]

        lines.append("")
        lines.append("/* CPUArchState floating-point status probe. */")
        lines.append("#if defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L")
        lines.append(
            "_Static_assert(_Generic(((%s *)0)->%s, %s: 1, default: 0),"
            % (owner, field, ftype))
        lines.append('               "%s.%s is not a %s");'
                     % (owner, field, ftype))
        lines.append("#endif")
        lines.append(
            "typedef char qemu_float_status_size_check["
            "(sizeof(((%s *)0)->%s) == sizeof(%s)) ? 1 : -1];"
            % (owner, field, ftype))
        lines.append("char %s[sizeof(%s)]; /* sizeof(%s) */"
                     % (FLOAT_TYPE_SIZE_PROBE, ftype, ftype))
        lines.append("char %s[sizeof(((%s *)0)->%s)]; /* sizeof(%s.%s) */"
                     % (FLOAT_FIELD_SIZE_PROBE, owner, field, owner, field))
        lines.append("char %s[offsetof(%s, %s) + 1u]; /* offsetof(%s, %s) */"
                     % (FLOAT_BASE_OFF_PROBE, owner, field, owner, field))

        for i, member in enumerate(members):
            lines.append(
                "typedef char qemu_float_status_member_check_%d["
                "(offsetof(%s, %s.%s) == "
                "offsetof(%s, %s) + offsetof(%s, %s)) ? 1 : -1];"
                % (i, owner, field, member, owner, field, ftype, member))
            lines.append(
                "char %s%d[offsetof(%s, %s) + 1u]; /* offsetof(%s, %s) */"
                % (FLOAT_TYPE_MEMBER_OFF_PREFIX, i, ftype, member,
                   ftype, member))
            lines.append(
                "char %s%d[offsetof(%s, %s.%s) + 1u]; /* offsetof(%s, %s.%s) */"
                % (FLOAT_ABS_MEMBER_OFF_PREFIX, i, owner, field, member,
                   owner, field, member))

    for i, (ty, field) in enumerate(offsets):
        lines.append("char %s%d[offsetof(%s, %s) + 1u]; /* %s.%s */"
                     % (OFF_PREFIX, i, ty, field, ty, field))
    return PROBE_TEMPLATE % {"probes": "\n".join(lines)}


def compile_probe(args, cwd, src_path, obj_path):
    """Run the recorded command, swapping input and -o."""
    new = []
    skip_next = False
    saw_input = False
    for i, a in enumerate(args):
        if skip_next:
            skip_next = False
            continue
        if a == "-o":
            new += ["-o", obj_path]
            skip_next = True
            continue
        if a.startswith("-o") and len(a) > 2:
            new.append("-o" + obj_path)
            continue
        if a.endswith(".c") and not a.startswith("-") and not saw_input:
            # the recorded source file
            new.append(src_path)
            saw_input = True
            continue
        new.append(a)
    if not saw_input:
        new.append(src_path)

    r = subprocess.run(new, cwd=cwd, stdout=subprocess.PIPE,
                       stderr=subprocess.STDOUT, text=True)
    if r.returncode != 0 or not os.path.exists(obj_path):
        sys.stderr.write("probe compile failed:\n")
        sys.stderr.write("  cwd : %s\n" % cwd)
        sys.stderr.write("  cmd : %s\n" % " ".join(shlex.quote(x) for x in new))
        sys.stderr.write(r.stdout)
        raise SystemExit(1)
    return new


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--build-dir", required=True)
    ap.add_argument("--target", required=True, help="e.g. i386, x86_64, arm, aarch64")
    ap.add_argument("--out", default="qemu_cpu_sizes.h")
    ap.add_argument("--from-source", default=None,
                    help="basename of the .c whose flags to reuse (default: cpu.c)")
    ap.add_argument("--offset", action="append", default=None,
                    metavar="CPUArchState:field",
                    help="also emit offsetof(); repeatable")
    ap.add_argument("--sse-status", "--float-status-sse", dest="sse_status",
                    action="store_true",
                    help="collect sizeof(float_status), sizeof(CPUArchState.sse_status), "
                         "and offsetof(CPUArchState, sse_status); x86-specific")
    ap.add_argument("--float-status-owner", default=FLOAT_STATUS_DEFAULT_OWNER,
                    help="struct containing the float_status field "
                         "(default: CPUArchState)")
    ap.add_argument("--float-status-type", default=FLOAT_STATUS_DEFAULT_TYPE,
                    help="expected field type (default: float_status)")
    ap.add_argument("--float-status-field", default=FLOAT_STATUS_DEFAULT_FIELD,
                    help="field designator within the owner; may be nested "
                         "(default: sse_status)")
    ap.add_argument("--sse-status-member", "--float-status-member",
                    dest="sse_status_members", action="append", default=None,
                    metavar="MEMBER",
                    help="repeatable; emit offsetof(float_status, MEMBER) and "
                         "offsetof(CPUArchState, sse_status.MEMBER); implies "
                         "--sse-status")
    ap.add_argument("--aux-path", default=QEMUAOT_AUX_DEFAULT_PATH,
                    metavar="FIELD",
                    help="member designator of the QEMUAOT_AUX struct in "
                         "CPUState (default: %s)" % QEMUAOT_AUX_DEFAULT_PATH)
    ap.add_argument("--aux-member", dest="aux_members", action="append",
                    default=None, metavar="MEMBER",
                    help="repeatable; REPLACES the default QEMUAOT_AUX member "
                         "list (default: the %d members of QEMUAOT_AUX)"
                         % len(QEMUAOT_AUX_DEFAULT_MEMBERS))
    ap.add_argument("--no-aux-distance", dest="aux_distance",
                    action="store_false", default=True,
                    help="skip the DISTANCE_FROM_<MEMBER>_TO_ENV family")
    ap.add_argument("--ssp-distance-field", default=SSP_DISTANCE_DEFAULT_FIELD,
                    metavar="FIELD",
                    help="legacy short-name macro DISTANCE_FROM_SSP_TO_ENV: "
                         "field designator of the shadow stack pointer in "
                         "CPUState (default: %s)" % SSP_DISTANCE_DEFAULT_FIELD)
    ap.add_argument("--no-ssp-distance", dest="ssp_distance",
                    action="store_false", default=True,
                    help="skip only the legacy DISTANCE_FROM_SSP_TO_ENV alias")
    ap.add_argument("--exit-request-field", default=EXIT_REQUEST_DEFAULT_FIELD,
                    metavar="FIELD",
                    help="member designator of the exit_request bool in "
                         "CPUState (default: %s)" % EXIT_REQUEST_DEFAULT_FIELD)
    ap.add_argument("--no-exit-request", dest="exit_request",
                    action="store_false", default=True,
                    help="skip QEMU_SIZEOF/QEMU_OFFSETOF_CPUSTATE_EXIT_REQUEST")
    ap.add_argument("--keep", action="store_true", help="keep the probe .c/.o")
    a = ap.parse_args()

    offsets = []
    for spec in (a.offset or []):
        if ":" not in spec:
            raise SystemExit("--offset expects TYPE:FIELD, got %r" % spec)
        ty, field = spec.split(":", 1)
        offsets.append((ty.strip(), field.strip()))

    member_specs = a.sse_status_members or []
    float_requested = (
        a.sse_status or
        bool(member_specs) or
        a.float_status_owner != FLOAT_STATUS_DEFAULT_OWNER or
        a.float_status_type != FLOAT_STATUS_DEFAULT_TYPE or
        a.float_status_field != FLOAT_STATUS_DEFAULT_FIELD)

    float_cfg = None
    if float_requested:
        owner = validate_c_type_name(a.float_status_owner, "--float-status-owner")
        ftype = validate_c_type_name(a.float_status_type, "--float-status-type")
        field = validate_c_field_path(a.float_status_field.strip(),
                                      "--float-status-field")
        members = []
        for spec in member_specs:
            member = validate_c_field_path(spec.strip(), "--sse-status-member")
            if member not in members:
                members.append(member)
        float_cfg = {
            "owner": owner,
            "type": ftype,
            "field": field,
            "members": members,
        }
        if a.target not in ("i386", "x86_64"):
            sys.stderr.write(
                "Warning: %s.%s is an x86-specific field; target is %s.\n"
                % (owner, field, a.target))

    # --- QEMUAOT_AUX member -> env distances -------------------------------
    # Each entry is (member, full field designator, probe symbol).  The symbol
    # is index-based so any valid C member designator is safe as a C name.
    aux_path = validate_c_field_path(a.aux_path.strip(), "--aux-path")
    members = a.aux_members if a.aux_members else QEMUAOT_AUX_DEFAULT_MEMBERS
    aux_entries = []
    distance_probes = []
    if a.aux_distance:
        seen = set()
        for i, spec in enumerate(members):
            member = validate_c_field_path(spec.strip(), "--aux-member")
            field = aux_path + "." + member
            symbol = AUX_DISTANCE_PROBE_PREFIX + str(i)
            macro = distance_macro(member)
            if macro in seen:
                raise SystemExit("duplicate distance macro %s" % macro)
            seen.add(macro)
            aux_entries.append((member, field, symbol, macro))
            distance_probes.append((symbol, field))
        if not aux_entries:
            raise SystemExit("--aux-member given but empty list")

    # Legacy short name.  Reuse the matching probe when possible (no duplicate
    # .bss symbol), otherwise add one extra probe for the overridden field.
    ssp_field = None
    ssp_symbol = None
    if a.ssp_distance:
        ssp_field = validate_c_field_path(a.ssp_distance_field.strip(),
                                          "--ssp-distance-field")
        ssp_symbol = next((e[2] for e in aux_entries if e[1] == ssp_field), None)
        if ssp_symbol is None:
            ssp_symbol = SSP_DISTANCE_PROBE
            distance_probes.append((ssp_symbol, ssp_field))

    # --- CPUState.exit_request (bool) --------------------------------------
    exit_request_cfg = None
    if a.exit_request:
        exit_request_cfg = {
            "field": validate_c_field_path(a.exit_request_field.strip(),
                                           "--exit-request-field"),
        }

    src, args, cwd = pick_command(a.build_dir, a.target, a.from_source)

    tmpdir = tempfile.mkdtemp(prefix="qemu-sizes-") if a.keep else None
    work = tmpdir or tempfile.mkdtemp(prefix="qemu-sizes-")
    probe_c = os.path.join(work, "probe.c")
    probe_o = os.path.join(work, "probe.o")
    with open(probe_c, "w") as f:
        f.write(build_probe(offsets, float_cfg, distance_probes, exit_request_cfg))

    compile_probe(args, cwd, probe_c, probe_o)
    sizes = elf_symbol_sizes(probe_o)

    def need(sym):
        if sym not in sizes:
            raise SystemExit(
                "symbol %s missing from %s\n"
                "  (check that the probe compiled against the right target headers)"
                % (sym, probe_o))
        return sizes[sym]

    s_cs = need(PROBE_PREFIX + "CPUState")
    s_env = need(PROBE_PREFIX + "CPUArchState")
    aux_values = [(e[0], e[1], e[3], need(e[2]) - 1) for e in aux_entries]
    s_ssp_distance = (need(ssp_symbol) - 1) if ssp_symbol else None

    exit_request_values = None
    if exit_request_cfg:
        exit_request_values = {
            "size": need(EXIT_REQUEST_SIZE_PROBE),
            "off": need(EXIT_REQUEST_OFF_PROBE) - 1,
        }

    float_values = None
    if float_cfg:
        float_values = {
            "type_size": need(FLOAT_TYPE_SIZE_PROBE),
            "field_size": need(FLOAT_FIELD_SIZE_PROBE),
            "base_off": need(FLOAT_BASE_OFF_PROBE) - 1,
            "members": [],
        }
        for i, member in enumerate(float_cfg["members"]):
            float_values["members"].append({
                "member": member,
                "type_off": need(FLOAT_TYPE_MEMBER_OFF_PREFIX + str(i)) - 1,
                "abs_off": need(FLOAT_ABS_MEMBER_OFF_PREFIX + str(i)) - 1,
            })

    guard = "QEMU_CPU_SIZES_H"
    lines = [
        "/* Generated by gen_qemu_sizes.py -- do not edit, regenerate instead. */",
        "/*",
        " * source  : %s" % src,
        " * build   : %s" % os.path.abspath(a.build_dir),
        " * target  : %s" % a.target,
        " */",
        "#ifndef %s" % guard,
        "#define %s" % guard,
        "",
        "#define QEMU_SIZEOF_CPUSTATE      %d" % s_cs,
        "#define QEMU_SIZEOF_CPUARCHSTATE  %d" % s_env,
        "",
        "/* QEMU guarantees this (see QEMU_BUILD_BUG_ON in target-info-stub.c): */",
        "/*   offsetof(ArchCPU, parent_obj) == 0                                */",
        "/*   offsetof(ArchCPU, env)       == sizeof(CPUState)                  */",
        "#define QEMU_OFFSETOF_ENV_IN_ARCHCPU  QEMU_SIZEOF_CPUSTATE",
        "",
    ]
    if exit_request_values:
        lines += [
            "/* CPUState.%s (bool): the exit_request flag.  Integer literals:"
            % exit_request_cfg["field"],
            " * consumers include this header with a different set of QEMU",
            " * headers, so sizeof()/offsetof() expressions would be wrong. */",
            "#define QEMU_SIZEOF_CPUSTATE_EXIT_REQUEST     %d"
            % exit_request_values["size"],
            "#define QEMU_OFFSETOF_CPUSTATE_EXIT_REQUEST  %d"
            % exit_request_values["off"],
            "",
        ]
    if aux_values or s_ssp_distance is not None:
        lines += [
            "/* Byte distances from CPUState.%s.<member> to the start of" % aux_path,
            " * CPUArchState (env).  QEMU places CPUArchState immediately after",
            " * CPUState, so each value is",
            " *   sizeof(CPUState) - offsetof(CPUState, %s.<member>)" % aux_path,
            " * These MUST be integer literals: consumers include this header",
            " * with a different set of QEMU headers, where CPUState may be",
            " * undeclared or laid out differently, so a sizeof() expression",
            " * would be wrong (and would not work in #if).",
            " * Regenerate whenever QEMU changes (make qemu-cpu-sizes). */",
        ]
        for member, field, macro, value in aux_values:
            lines.append("/* CPUState.%s */" % field)
            lines.append("#define %s  %d" % (macro, value))
        if s_ssp_distance is not None:
            lines.append("/* Historical short name for CPUState.%s */" % ssp_field)
            lines.append("#define DISTANCE_FROM_SSP_TO_ENV  %d" % s_ssp_distance)
        lines.append("")
    if offsets:
        lines.append("/* offsetof() values */")
        for i, (ty, field) in enumerate(offsets):
            v = sizes[OFF_PREFIX + str(i)] - 1
            key = field.replace("[", "_").replace("]", "").replace(".", "_")
            lines.append("#define QEMU_OFFSET_%s_%s  %d" % (ty, key, v))
        lines.append("")

    if float_cfg:
        owner = float_cfg["owner"]
        ftype = float_cfg["type"]
        field = float_cfg["field"]
        owner_macro = c_macro_ident(owner)
        type_macro = c_macro_ident(ftype)
        field_macro = c_macro_ident(field)

        lines.append("/* %s.%s (type: %s) */" % (owner, field, ftype))
        lines.append("#define QEMU_SIZEOF_%s  %d"
                     % (type_macro, float_values["type_size"]))
        lines.append("#define QEMU_SIZEOF_%s_%s  %d"
                     % (owner_macro, field_macro, float_values["field_size"]))
        lines.append("#define QEMU_OFFSETOF_%s_%s  %d"
                     % (owner_macro, field_macro, float_values["base_off"]))
        lines.append("/* The probe enforces sizeof(%s.%s) == sizeof(%s). */"
                     % (owner, field, ftype))
        for item in float_values["members"]:
            member_macro = c_macro_ident(item["member"])
            lines.append("#define QEMU_OFFSETOF_%s_%s  %d"
                         % (type_macro, member_macro, item["type_off"]))
            lines.append("#define QEMU_OFFSETOF_%s_%s_%s  %d"
                         % (owner_macro, field_macro, member_macro,
                            item["abs_off"]))
        lines.append("")

    # compile-time self-check you can paste into the translator
    lines += [
        "/* Optional: paste into your translator to fail fast on a stale build.",
        " * Requires the values above to be re-generated whenever QEMU changes. */",
        "#if defined(__cplusplus) && __cplusplus >= 201103L",
        "#define QEMU_SIZES_CHECK(cs, env)                                  \\",
        "    static_assert((cs) == QEMU_SIZEOF_CPUSTATE,                    \\",
        "                  \"sizeof(CPUState) changed -- regenerate\");      \\",
        "    static_assert((env) == QEMU_SIZEOF_CPUARCHSTATE,               \\",
        "                  \"sizeof(CPUArchState) changed -- regenerate\")",
        "#elif defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L",
        "#define QEMU_SIZES_CHECK(cs, env)                                  \\",
        "    _Static_assert((cs) == QEMU_SIZEOF_CPUSTATE,                   \\",
        "                   \"sizeof(CPUState) changed -- regenerate\");     \\",
        "    _Static_assert((env) == QEMU_SIZEOF_CPUARCHSTATE,              \\",
        "                   \"sizeof(CPUArchState) changed -- regenerate\")",
        "#endif",
        "",
        "#endif /* %s */" % guard,
    ]

    with open(a.out, "w") as f:
        f.write("\n".join(lines) + "\n")

    print("reused flags from : %s" % src)
    print("sizeof(CPUState)     = %d  (0x%x)" % (s_cs, s_cs))
    print("sizeof(CPUArchState) = %d  (0x%x)" % (s_env, s_env))
    if exit_request_values:
        print("sizeof(CPUState.%s) = %d  (0x%x)"
              % (exit_request_cfg["field"], exit_request_values["size"],
                 exit_request_values["size"]))
        print("offsetof(CPUState, %s) = %d  (0x%x)"
              % (exit_request_cfg["field"], exit_request_values["off"],
                 exit_request_values["off"]))
    for member, field, macro, value in aux_values:
        print("%s = %d  (0x%x)" % (macro, value, value))
    if s_ssp_distance is not None:
        print("DISTANCE_FROM_SSP_TO_ENV = %d  (0x%x)"
              % (s_ssp_distance, s_ssp_distance))
    for i, (ty, field) in enumerate(offsets):
        print("offsetof(%s, %-20s) = %d" % (ty, field, sizes[OFF_PREFIX + str(i)] - 1))
    if float_cfg:
        owner = float_cfg["owner"]
        ftype = float_cfg["type"]
        field = float_cfg["field"]
        print("sizeof(%s) = %d  (0x%x)"
              % (ftype, float_values["type_size"], float_values["type_size"]))
        print("sizeof(%s.%s) = %d  (0x%x)"
              % (owner, field, float_values["field_size"], float_values["field_size"]))
        print("offsetof(%s, %s) = %d  (0x%x)"
              % (owner, field, float_values["base_off"], float_values["base_off"]))
        for item in float_values["members"]:
            print("offsetof(%s, %-20s) = %d"
                  % (ftype, item["member"], item["type_off"]))
            print("offsetof(%s, %s.%s) = %d"
                  % (owner, field, item["member"], item["abs_off"]))
    print("wrote %s" % a.out)
    if a.keep:
        print("probe kept in %s" % work)
    elif not a.keep:
        import shutil
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    main()
