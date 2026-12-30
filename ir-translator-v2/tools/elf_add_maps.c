/*
 * elf_add_maps.c -- append .funcmap and .helpermap to an AArch64/RISC-V64 ELF.
 *
 * Upgrade of aarch64_text_add_funcmap_rbtree.pl (reconstruct_elf): emits BOTH
 * sections, operating on a real binary ELF file instead of a readelf dump.
 *
 * ============================ .helpermap ============================
 * Script:  foreach symbol in the symbol table, in increasing index order:
 *              if (name is a known helper name)
 *                  $helpermap_data .= pack("VV", $sym->{index}, $helper_hash{$name});
 * Layout:  array of 8-byte records { uint32 sym_index; uint32 helper_id; }
 *          No type/binding filtering; duplicate names are emitted too.
 * Header:  SHT_PROGBITS, SHF_ALLOC, sh_addralign = 8, sh_entsize = 8.
 *
 * The helper id is obtained from the CHD minimal perfect hash API
 *     int32_t helper_name_hash(const char *name)
 * copied verbatim from helper_hash.h further down in this file (or via
 * -DUSE_EXTERNAL_HELPER_HASH_H to #include "helper_hash.h").  IDs are NOT
 * hardcoded: init_helper_hash() calls the API once per name at startup.
 * kHelperNames[] is still needed as the membership set, because the perfect
 * hash maps EVERY string into [0, HELPER_HASH_N-1], including unknown ones.
 *
 * Name alias: the ELF symbol is "helper_memset", but the perfect hash was
 * built from helper.aarch64.txt where that helper is registered as "memset".
 * So for that entry the id is helper_name_hash("memset") (= 121), not
 * helper_name_hash("helper_memset") (= 743, which belongs to a different
 * helper).  kHelperAliases[] holds these sym-name -> hash-name rules.
 *
 * NOTE: because ids now come from helper_hash.h, they differ from the old
 * Perl-derived hardcoded ids for 7 names (helper_addss, helper_single_step,
 * helper_pfnacc, helper_shl_i64, helper_pmovsxbw_ymm, helper_fbld_ST0,
 * helper_emms).  The name list itself is the user's 1069-entry list, sorted
 * by name (the unsorted "helper_memset" line at the end of the old table
 * made bsearch() unable to find it).
 *
 * ============================= .funcmap =============================
 * Script:  foreach symbol with type == FUNC(2) && bind == GLOBAL(1)
 *          whose name matches /Fx([0-9a-f]+)$/i:
 *              key   = hex($1)
 *              value = st_value - .text's sh_addr   (skip if negative)
 *          sort by key, build a balanced BST (mid = int((lo+hi)/2)),
 *          recolour by depth (level 0 = BLACK, 1 = RED, alternating),
 *          then assign each node its in-order index (collect_nodes_in_order).
 * Layout:  header  { uint32 root_index; uint32 node_count; }
 *          then node_count 32-byte records, in in-order sequence:
 *              +0  uint32 left_index     (0xFFFFFFFF if none)
 *              +4  uint32 right_index    (0xFFFFFFFF if none)
 *              +8  uint8  colour         (0 = black, 1 = red)
 *              +9  uint8  pad[3]         (zero)
 *              +12 uint64 key            (NOTE: unaligned, exactly as packed)
 *              +20 uint64 value
 *              +28 uint32 zero
 *          With zero descriptors the section is the 8-byte header
 *          { 0xFFFFFFFF, 0 } only.
 * Header:  SHT_PROGBITS, SHF_ALLOC, sh_addralign = 32, sh_entsize = 32.
 *
 * ======================== how the output is built ========================
 * The whole input file is copied unchanged, then these are appended:
 *   - an extended copy of .shstrtab containing ".funcmap\0" and
 *     ".helpermap\0" (existing strings are reused, not duplicated),
 *   - .funcmap data (file offset aligned to 32),
 *   - .helpermap data (file offset aligned to 8),
 *   - a fresh section-header table: old headers + the new ones (16-aligned).
 * Only e_shoff / e_shnum / e_shstrndx are patched in the ELF header.
 * Program headers, segments, symbol tables and all existing section data are
 * untouched; the old section-header table / .shstrtab become trailing bytes.
 *
 * sh_addr values are assigned after the last allocated section, 32-aligned
 * for .funcmap and 8-aligned for .helpermap (the script's intent; the script
 * itself starts from "last non-zero sh_addr", which is 0 for ET_REL).
 *
 * ELF64 (ELFCLASS64) required; ELFDATA2LSB and ELFDATA2MSB both handled;
 * extended section numbering (e_shnum == 0 / SHN_XINDEX) is preserved.
 * Record bytes follow the input ELF's byte order by default (little for
 * normal aarch64/riscv64). --le forces little-endian for strict script parity
 * (Perl's V / Q< pack templates are always little-endian).
 *
 * Build:
 *   gcc -O2 -Wall -Wextra -std=c11 -o elf_add_maps elf_add_maps.c
 *   gcc -O2 -DUSE_EXTERNAL_HELPER_HASH_H -I. -o elf_add_maps elf_add_maps.c
 *        (the latter #includes the separate helper_hash.h instead)
 *
 * Usage:
 *   elf_add_maps [options] input.elf
 *     -o FILE        output (default: <input>.helpermap.elf; may equal input)
 *     -v, --verbose  list matched helper symbols and func descriptors
 *     --hash FILE    override helper name/ID list ('"name" => ID,' or
 *                    '"name" => "hash_name",' lines; the latter resolves the
 *                    id through helper_name_hash())
 *     --no-alloc     clear SHF_ALLOC and sh_addr (useful for ET_EXEC/ET_DYN)
 *     --le           force little-endian record bytes
 *     --no-funcmap   add only .helpermap (the previous tool's behaviour)
 *     --force        add sections even if they already exist
 *     -h, --help     show help
 *
 * Example:
 *   ./elf_add_maps -v -o tb.maps.o tb.o
 *   readelf -S -x .funcmap -x .helpermap tb.maps.o
 *
 * Public domain / CC0. No external dependencies beyond the C library.
 */

#define _POSIX_C_SOURCE 200809L
#define _FILE_OFFSET_BITS 64

#include <ctype.h>
#include <errno.h>
#include <inttypes.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

#ifdef USE_EXTERNAL_HELPER_HASH_H
# include "helper_hash.h"
#else
/* ---- verbatim copy of helper_hash.h (keeps this a single file) ---- */
/*
 * Minimal Perfect Hash for the helper function names in helper.aarch64.txt
 *
 *   Names            : 1070
 *   Table / slots    : 1070   (0 overhead, 100% utilization)
 *   Collisions       : 0   (verified by test_helper_hash.c)
 *   Buckets          : 1070
 *   Seed array       : 1070 * 4 = 4280 bytes
 *
 * Algorithm: CHD (Compress-Hash-Displace), uint32_t arithmetic throughout.
 *   primary   : h = NB*2654435761; h = h*33 + c   -> bucket = h % NB
 *   secondary : h = seeds[bucket]; h = h*31 + c  -> slot   = h % N
 *
 * Usage:
 *   int slot = helper_name_hash("helper_aot_park");   // 0 .. 1070-1
 */

#ifndef HELPER_HASH_H
#define HELPER_HASH_H

#include <stdint.h>

#define HELPER_HASH_N  1070
#define HELPER_HASH_NB 1070

/* Per-bucket seeds computed by CHD; 482 non-zero entries. */
static const uint32_t helper_hash_seeds[HELPER_HASH_NB] = {
    0, 0, 1, 0, 0, 0, 0, 0, 1, 0,
    8, 1, 2, 0, 2, 2, 5, 0, 0, 0,
    1, 0, 0, 1, 7, 0, 0, 0, 1, 0,
    3, 1, 0, 1, 0, 2, 0, 2, 0, 0,
    0, 3, 0, 1, 0, 1, 0, 17, 2, 0,
    8, 0, 1, 0, 1, 0, 0, 0, 0, 0,
    0, 2, 0, 2, 0, 0, 4, 3, 4, 0,
    0, 0, 0, 0, 3, 0, 0, 0, 0, 0,
    0, 0, 1, 0, 0, 0, 0, 0, 0, 8,
    0, 0, 0, 1, 0, 1, 0, 0, 3, 0,
    0, 0, 0, 18, 0, 0, 0, 0, 0, 6,
    0, 0, 1, 0, 0, 0, 0, 3, 0, 4,
    3, 2, 0, 0, 0, 0, 0, 1, 0, 0,
    0, 0, 3, 3, 1, 0, 0, 0, 0, 0,
    1, 0, 0, 2, 0, 5, 2, 0, 0, 3,
    0, 0, 0, 0, 2, 0, 0, 0, 0, 0,
    0, 2, 0, 1, 0, 0, 0, 0, 0, 0,
    0, 3, 5, 0, 0, 0, 1, 1, 0, 1,
    0, 1, 0, 2, 0, 0, 0, 1, 0, 0,
    0, 4, 3, 0, 0, 0, 0, 7, 4, 2,
    0, 0, 0, 0, 0, 0, 0, 0, 3, 2,
    1, 0, 0, 2, 0, 1, 0, 5, 1, 0,
    8, 0, 2, 0, 0, 0, 1, 1, 1, 8,
    0, 1, 4, 0, 3, 0, 1, 1, 0, 0,
    0, 1, 0, 3, 9, 0, 4, 0, 7, 0,
    0, 0, 0, 1, 0, 0, 0, 0, 5, 0,
    0, 1, 13, 0, 1, 1, 1, 1, 0, 4,
    2, 2, 1, 2, 10, 0, 0, 4, 0, 0,
    0, 1, 0, 0, 0, 12, 0, 2, 2, 0,
    0, 1, 1, 0, 0, 10, 0, 0, 0, 6,
    1, 0, 0, 0, 2, 15, 0, 0, 0, 0,
    0, 1, 1, 0, 1, 0, 0, 0, 0, 0,
    5, 4, 0, 0, 2, 0, 0, 4, 0, 2,
    10, 2, 0, 1, 0, 1, 0, 0, 0, 0,
    2, 0, 1, 0, 27, 0, 0, 0, 0, 0,
    3, 0, 0, 5, 0, 0, 3, 0, 0, 0,
    1, 0, 0, 0, 8, 0, 3, 0, 5, 1,
    1, 0, 0, 0, 0, 0, 4, 3, 0, 3,
    0, 0, 0, 2, 1, 1, 13, 3, 0, 0,
    1, 3, 0, 0, 1, 7, 0, 0, 15, 0,
    0, 1, 0, 0, 0, 0, 20, 0, 0, 0,
    0, 0, 0, 1, 2, 4, 0, 3, 2, 0,
    3, 0, 0, 0, 20, 0, 0, 8, 0, 0,
    4, 1, 0, 0, 0, 0, 2, 0, 2, 0,
    0, 16, 1, 0, 0, 2, 1, 5, 0, 16,
    0, 0, 0, 0, 0, 7, 11, 0, 0, 1,
    13, 0, 1, 0, 2, 0, 0, 5, 1, 0,
    0, 0, 1, 1, 4, 0, 0, 12, 2, 10,
    6, 1, 11, 0, 3, 5, 1, 0, 0, 0,
    0, 1, 0, 0, 0, 0, 0, 6, 0, 0,
    0, 0, 0, 0, 0, 0, 7, 4, 0, 0,
    1, 8, 1, 4, 12, 0, 0, 1, 2, 0,
    3, 0, 11, 8, 0, 0, 1, 2, 2, 5,
    0, 0, 0, 6, 0, 3, 9, 0, 2, 2,
    0, 0, 0, 3, 0, 0, 4, 0, 13, 6,
    0, 5, 0, 7, 0, 26, 4, 0, 0, 11,
    0, 0, 0, 0, 0, 0, 12, 0, 0, 1,
    0, 0, 1, 4, 0, 0, 0, 0, 20, 3,
    0, 14, 0, 0, 5, 0, 3, 22, 0, 2,
    0, 1, 0, 5, 0, 3, 13, 0, 5, 0,
    0, 2, 0, 0, 0, 0, 3, 0, 0, 0,
    5, 3, 0, 12, 0, 0, 4, 0, 5, 0,
    0, 0, 2, 1, 1, 11, 0, 0, 0, 1,
    2, 0, 2, 0, 0, 0, 0, 0, 1, 4,
    1, 4, 28, 0, 2, 1, 0, 10, 2, 7,
    2, 0, 4, 2, 0, 1, 6, 2, 2, 1,
    0, 4, 5, 3, 2, 1, 15, 3, 0, 1,
    0, 5, 5, 0, 8, 0, 2, 0, 0, 10,
    0, 1, 0, 0, 0, 7, 0, 3, 3, 0,
    0, 17, 0, 2, 0, 0, 0, 0, 9, 0,
    0, 0, 1, 0, 5, 8, 0, 2, 0, 5,
    0, 6, 0, 8, 0, 0, 10, 0, 4, 0,
    5, 0, 0, 8, 6, 0, 3, 1, 0, 0,
    1, 4, 0, 0, 0, 7, 0, 15, 0, 0,
    6, 5, 7, 20, 10, 0, 0, 0, 0, 0,
    0, 8, 0, 1, 4, 0, 0, 2, 5, 0,
    0, 7, 3, 6, 0, 0, 0, 1, 0, 0,
    3, 9, 0, 6, 0, 0, 12, 1, 3, 9,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    1, 3, 0, 0, 0, 0, 0, 2, 0, 6,
    0, 0, 0, 16, 0, 0, 5, 0, 18, 8,
    0, 2, 4, 0, 10, 16, 0, 0, 3, 0,
    0, 3, 0, 0, 0, 1, 0, 13, 20, 0,
    0, 26, 58, 22, 0, 27, 9, 2, 1, 0,
    0, 0, 12, 0, 0, 0, 0, 0, 7, 0,
    5, 0, 3, 4, 0, 5, 0, 3, 0, 0,
    3, 0, 0, 3, 0, 4, 0, 7, 10, 29,
    4, 0, 0, 23, 0, 0, 1, 0, 9, 0,
    7, 0, 0, 9, 14, 19, 1, 0, 12, 0,
    24, 25, 3, 0, 0, 14, 3, 0, 0, 0,
    22, 0, 4, 0, 2, 5, 0, 0, 0, 0,
    19, 24, 0, 0, 12, 0, 13, 0, 0, 0,
    0, 0, 1, 1, 0, 20, 58, 0, 7, 0,
    47, 73, 0, 0, 3, 0, 7, 21, 0, 0,
    9, 0, 2, 0, 29, 0, 0, 42, 14, 0,
    1, 10, 0, 0, 20, 0, 0, 14, 2, 8,
    4, 8, 23, 0, 44, 0, 0, 0, 0, 16,
    0, 10, 0, 14, 3, 0, 0, 10, 42, 5,
    554, 0, 0, 2, 50, 0, 1, 0, 19, 0,
    41, 91, 0, 0, 4, 0, 0, 21, 2, 13,
    62, 42, 0, 35, 31, 49, 6, 13, 8, 4,
    11, 2, 0, 0, 0, 2, 4, 147, 0, 0,
    32, 0, 3, 3, 3, 10, 41, 24, 86, 0,
    0, 81, 35, 0, 0, 0, 3, 3, 34210, 10,
    1, 0, 113, 1, 19, 0, 0, 63, 54, 1,
    19, 0, 0, 173, 0, 68, 159, 0, 0, 945,
    57, 0, 28, 70, 0, 0, 94, 0, 512, 1141,
};

static inline uint32_t helper_primary_hash(const char *name)
{
    uint32_t h = (uint32_t)((uint64_t)HELPER_HASH_NB * 2654435761ULL);
    for (const char *p = name; *p; p++) {
        h = ((h << 5) + h + (uint8_t)*p);   /* h*33 + c */
    }
    return h;
}

static inline uint32_t helper_secondary_hash(const char *name, uint32_t seed)
{
    uint32_t h = seed;
    for (const char *p = name; *p; p++) {
        h = h * 31 + (uint8_t)*p;
    }
    return h;
}

/* Returns a unique slot in [0, HELPER_HASH_N-1] for every known name. */
static inline int32_t helper_name_hash(const char *name)
{
    uint32_t bucket = helper_primary_hash(name) % HELPER_HASH_NB;
    uint32_t seed   = helper_hash_seeds[bucket];
    return (int32_t)(helper_secondary_hash(name, seed) % HELPER_HASH_N);
}

#endif /* HELPER_HASH_H */
/* ---- end of helper_hash.h ---- */
#endif /* USE_EXTERNAL_HELPER_HASH_H */

#define ELFCLASS64      2
#define ELFDATA2LSB     1
#define ELFDATA2MSB     2
#define EV_CURRENT      1
#define ET_REL          1
#define EM_AARCH64      183
#define EM_RISCV        243
#define SHT_NULL        0
#define SHT_PROGBITS    1
#define SHT_SYMTAB      2
#define SHT_STRTAB      3
#define SHT_NOBITS      8
#define SHT_DYNSYM      11
#define SHF_ALLOC       0x2
#define STB_GLOBAL      1
#define STT_FUNC        2
#define SHN_UNDEF       0
#define SHN_XINDEX      0xffff
#define SHN_LORESERVE   0xff00
#define EHDR64_SIZE     64
#define SHDR64_SIZE     64
#define SYM64_SIZE      24
#define RB_BLACK        0
#define RB_RED          1
#define NONE_IDX        0xffffffffu
#define FUNCMAP_NAME    ".funcmap"
#define HELPERMAP_NAME  ".helpermap"

static int g_be = 0;       /* input ELF byte order: 1 = big endian */
static int g_rec_be = 0;   /* byte order used for map record bytes */
static int g_verbose = 0;

static uint64_t rdn(const uint8_t *p, int n)
{
    uint64_t v = 0;
    if (g_be) { for (int i = 0; i < n; ++i) v = (v << 8) | p[i]; }
    else      { for (int i = n - 1; i >= 0; --i) v = (v << 8) | p[i]; }
    return v;
}
static void wrn(uint8_t *p, uint64_t v, int n, int be)
{
    if (be) { for (int i = n - 1; i >= 0; --i) { p[i] = (uint8_t)(v & 0xff); v >>= 8; } }
    else    { for (int i = 0; i < n; ++i)     { p[i] = (uint8_t)(v & 0xff); v >>= 8; } }
}
#define rd16(p) ((uint16_t)rdn((p), 2))
#define rd32(p) ((uint32_t)rdn((p), 4))
#define rd64(p) ((uint64_t)rdn((p), 8))
#define wrf(p, v, n) wrn((p), (v), (n), g_be)
#define wrr(p, v, n) wrn((p), (v), (n), g_rec_be)

static uint64_t align_up(uint64_t v, uint64_t a) { return (v + a - 1) & ~(a - 1); }

static void die(const char *fmt, ...)
{
    va_list ap; va_start(ap, fmt);
    fputs("elf_add_maps: ", stderr); vfprintf(stderr, fmt, ap); fputc('\n', stderr);
    va_end(ap); exit(1);
}
static void warn(const char *fmt, ...)
{
    va_list ap; va_start(ap, fmt);
    fputs("elf_add_maps: warning: ", stderr); vfprintf(stderr, fmt, ap); fputc('\n', stderr);
    va_end(ap);
}

typedef struct {
    uint16_t e_type, e_machine, e_ehsize, e_phentsize, e_phnum, e_shentsize;
    uint16_t e_shnum, e_shstrndx;
    uint32_t e_version, e_flags;
    uint64_t e_entry, e_phoff, e_shoff;
} Ehdr;

typedef struct {
    uint32_t sh_name, sh_type, sh_link, sh_info;
    uint64_t sh_flags, sh_addr, sh_offset, sh_size, sh_addralign, sh_entsize;
} Shdr;

static void parse_ehdr(const uint8_t *b, Ehdr *e)
{
    e->e_type      = rd16(b + 0x10); e->e_machine   = rd16(b + 0x12);
    e->e_version   = rd32(b + 0x14); e->e_entry     = rd64(b + 0x18);
    e->e_phoff     = rd64(b + 0x20); e->e_shoff     = rd64(b + 0x28);
    e->e_flags     = rd32(b + 0x30); e->e_ehsize    = rd16(b + 0x34);
    e->e_phentsize = rd16(b + 0x36); e->e_phnum     = rd16(b + 0x38);
    e->e_shentsize = rd16(b + 0x3a); e->e_shnum     = rd16(b + 0x3c);
    e->e_shstrndx  = rd16(b + 0x3e);
}
static void parse_shdr(const uint8_t *p, Shdr *s)
{
    s->sh_name      = rd32(p + 0);  s->sh_type      = rd32(p + 4);
    s->sh_flags     = rd64(p + 8);  s->sh_addr      = rd64(p + 16);
    s->sh_offset    = rd64(p + 24); s->sh_size      = rd64(p + 32);
    s->sh_link      = rd32(p + 40); s->sh_info      = rd32(p + 44);
    s->sh_addralign = rd64(p + 48); s->sh_entsize   = rd64(p + 56);
}
static void emit_shdr(uint8_t *p, const Shdr *s)
{
    memset(p, 0, SHDR64_SIZE);
    wrf(p + 0,  s->sh_name,      4); wrf(p + 4,  s->sh_type,      4);
    wrf(p + 8,  s->sh_flags,     8); wrf(p + 16, s->sh_addr,      8);
    wrf(p + 24, s->sh_offset,    8); wrf(p + 32, s->sh_size,      8);
    wrf(p + 40, s->sh_link,      4); wrf(p + 44, s->sh_info,      4);
    wrf(p + 48, s->sh_addralign, 8); wrf(p + 56, s->sh_entsize,   8);
}

static int range_ok(uint64_t off, uint64_t len, size_t fsize)
{
    return off <= (uint64_t)fsize && len <= (uint64_t)fsize - off;
}
static const char *table_string(const uint8_t *tab, size_t tabsz, uint64_t off)
{
    if (off >= (uint64_t)tabsz) return "";
    const char *s = (const char *)tab + off;
    if (!memchr(s, '\0', tabsz - (size_t)off)) return "";
    return s;
}
/* Exact, NUL-delimited lookup in a string table. */
static uint64_t find_string(const uint8_t *tab, size_t sz, const char *name)
{
    size_t n = strlen(name);
    for (size_t p = 0; p < sz; ) {
        size_t e = p;
        while (e < sz && tab[e]) ++e;
        if (e - p == n && !memcmp(tab + p, name, n)) return p;
        if (e >= sz) break;
        p = e + 1;
    }
    return UINT64_MAX;
}

/* ---- QEMU perfect helper hash -> helper ids ----
 *
 * kHelperNames[] is the membership set.  helper_name_hash() (embedded above,
 * from helper_hash.h) is a *minimal perfect hash*: every string, even an
 * unknown one, produces a slot in [0, HELPER_HASH_N-1].  So we first check
 * membership by name, then ask the API for the id.
 *
 * kHelperAliases[] maps an ELF symbol name to the name that must be passed
 * to helper_name_hash().  Currently the only such case is "helper_memset",
 * registered as "memset" in helper.aarch64.txt.
 */
typedef struct { const char *name; } HelperName;

static const HelperName kHelperNames[] = {
    {"helper_aaa"},
    {"helper_aad"},
    {"helper_aam"},
    {"helper_aas"},
    {"helper_addpd_xmm"},
    {"helper_addpd_ymm"},
    {"helper_addps_xmm"},
    {"helper_addps_ymm"},
    {"helper_addsd"},
    {"helper_addss"},
    {"helper_addsubpd_xmm"},
    {"helper_addsubpd_ymm"},
    {"helper_addsubps_xmm"},
    {"helper_addsubps_ymm"},
    {"helper_aesdec_xmm"},
    {"helper_aesdec_ymm"},
    {"helper_aesdeclast_xmm"},
    {"helper_aesdeclast_ymm"},
    {"helper_aesenc_xmm"},
    {"helper_aesenc_ymm"},
    {"helper_aesenclast_xmm"},
    {"helper_aesenclast_ymm"},
    {"helper_aesimc_xmm"},
    {"helper_aeskeygenassist_xmm"},
    {"helper_aot_park"},
    {"helper_atomic_add_fetchb"},
    {"helper_atomic_add_fetchl_be"},
    {"helper_atomic_add_fetchl_le"},
    {"helper_atomic_add_fetchq_be"},
    {"helper_atomic_add_fetchq_le"},
    {"helper_atomic_add_fetchw_be"},
    {"helper_atomic_add_fetchw_le"},
    {"helper_atomic_and_fetchb"},
    {"helper_atomic_and_fetchl_be"},
    {"helper_atomic_and_fetchl_le"},
    {"helper_atomic_and_fetchq_be"},
    {"helper_atomic_and_fetchq_le"},
    {"helper_atomic_and_fetchw_be"},
    {"helper_atomic_and_fetchw_le"},
    {"helper_atomic_cmpxchgb"},
    {"helper_atomic_cmpxchgl_be"},
    {"helper_atomic_cmpxchgl_le"},
    {"helper_atomic_cmpxchgo_be"},
    {"helper_atomic_cmpxchgo_le"},
    {"helper_atomic_cmpxchgq_be"},
    {"helper_atomic_cmpxchgq_le"},
    {"helper_atomic_cmpxchgw_be"},
    {"helper_atomic_cmpxchgw_le"},
    {"helper_atomic_fetch_addb"},
    {"helper_atomic_fetch_addl_be"},
    {"helper_atomic_fetch_addl_le"},
    {"helper_atomic_fetch_addq_be"},
    {"helper_atomic_fetch_addq_le"},
    {"helper_atomic_fetch_addw_be"},
    {"helper_atomic_fetch_addw_le"},
    {"helper_atomic_fetch_andb"},
    {"helper_atomic_fetch_andl_be"},
    {"helper_atomic_fetch_andl_le"},
    {"helper_atomic_fetch_andq_be"},
    {"helper_atomic_fetch_andq_le"},
    {"helper_atomic_fetch_andw_be"},
    {"helper_atomic_fetch_andw_le"},
    {"helper_atomic_fetch_orb"},
    {"helper_atomic_fetch_orl_be"},
    {"helper_atomic_fetch_orl_le"},
    {"helper_atomic_fetch_orq_be"},
    {"helper_atomic_fetch_orq_le"},
    {"helper_atomic_fetch_orw_be"},
    {"helper_atomic_fetch_orw_le"},
    {"helper_atomic_fetch_smaxb"},
    {"helper_atomic_fetch_smaxl_be"},
    {"helper_atomic_fetch_smaxl_le"},
    {"helper_atomic_fetch_smaxq_be"},
    {"helper_atomic_fetch_smaxq_le"},
    {"helper_atomic_fetch_smaxw_be"},
    {"helper_atomic_fetch_smaxw_le"},
    {"helper_atomic_fetch_sminb"},
    {"helper_atomic_fetch_sminl_be"},
    {"helper_atomic_fetch_sminl_le"},
    {"helper_atomic_fetch_sminq_be"},
    {"helper_atomic_fetch_sminq_le"},
    {"helper_atomic_fetch_sminw_be"},
    {"helper_atomic_fetch_sminw_le"},
    {"helper_atomic_fetch_umaxb"},
    {"helper_atomic_fetch_umaxl_be"},
    {"helper_atomic_fetch_umaxl_le"},
    {"helper_atomic_fetch_umaxq_be"},
    {"helper_atomic_fetch_umaxq_le"},
    {"helper_atomic_fetch_umaxw_be"},
    {"helper_atomic_fetch_umaxw_le"},
    {"helper_atomic_fetch_uminb"},
    {"helper_atomic_fetch_uminl_be"},
    {"helper_atomic_fetch_uminl_le"},
    {"helper_atomic_fetch_uminq_be"},
    {"helper_atomic_fetch_uminq_le"},
    {"helper_atomic_fetch_uminw_be"},
    {"helper_atomic_fetch_uminw_le"},
    {"helper_atomic_fetch_xorb"},
    {"helper_atomic_fetch_xorl_be"},
    {"helper_atomic_fetch_xorl_le"},
    {"helper_atomic_fetch_xorq_be"},
    {"helper_atomic_fetch_xorq_le"},
    {"helper_atomic_fetch_xorw_be"},
    {"helper_atomic_fetch_xorw_le"},
    {"helper_atomic_or_fetchb"},
    {"helper_atomic_or_fetchl_be"},
    {"helper_atomic_or_fetchl_le"},
    {"helper_atomic_or_fetchq_be"},
    {"helper_atomic_or_fetchq_le"},
    {"helper_atomic_or_fetchw_be"},
    {"helper_atomic_or_fetchw_le"},
    {"helper_atomic_smax_fetchb"},
    {"helper_atomic_smax_fetchl_be"},
    {"helper_atomic_smax_fetchl_le"},
    {"helper_atomic_smax_fetchq_be"},
    {"helper_atomic_smax_fetchq_le"},
    {"helper_atomic_smax_fetchw_be"},
    {"helper_atomic_smax_fetchw_le"},
    {"helper_atomic_smin_fetchb"},
    {"helper_atomic_smin_fetchl_be"},
    {"helper_atomic_smin_fetchl_le"},
    {"helper_atomic_smin_fetchq_be"},
    {"helper_atomic_smin_fetchq_le"},
    {"helper_atomic_smin_fetchw_be"},
    {"helper_atomic_smin_fetchw_le"},
    {"helper_atomic_umax_fetchb"},
    {"helper_atomic_umax_fetchl_be"},
    {"helper_atomic_umax_fetchl_le"},
    {"helper_atomic_umax_fetchq_be"},
    {"helper_atomic_umax_fetchq_le"},
    {"helper_atomic_umax_fetchw_be"},
    {"helper_atomic_umax_fetchw_le"},
    {"helper_atomic_umin_fetchb"},
    {"helper_atomic_umin_fetchl_be"},
    {"helper_atomic_umin_fetchl_le"},
    {"helper_atomic_umin_fetchq_be"},
    {"helper_atomic_umin_fetchq_le"},
    {"helper_atomic_umin_fetchw_be"},
    {"helper_atomic_umin_fetchw_le"},
    {"helper_atomic_xchgb"},
    {"helper_atomic_xchgl_be"},
    {"helper_atomic_xchgl_le"},
    {"helper_atomic_xchgq_be"},
    {"helper_atomic_xchgq_le"},
    {"helper_atomic_xchgw_be"},
    {"helper_atomic_xchgw_le"},
    {"helper_atomic_xor_fetchb"},
    {"helper_atomic_xor_fetchl_be"},
    {"helper_atomic_xor_fetchl_le"},
    {"helper_atomic_xor_fetchq_be"},
    {"helper_atomic_xor_fetchq_le"},
    {"helper_atomic_xor_fetchw_be"},
    {"helper_atomic_xor_fetchw_le"},
    {"helper_blendpd_xmm"},
    {"helper_blendpd_ymm"},
    {"helper_blendps_xmm"},
    {"helper_blendps_ymm"},
    {"helper_blendvpd_xmm"},
    {"helper_blendvpd_ymm"},
    {"helper_blendvps_xmm"},
    {"helper_blendvps_ymm"},
    {"helper_bnd_jmp"},
    {"helper_bndck"},
    {"helper_bndldx32"},
    {"helper_bndldx64"},
    {"helper_bndstx32"},
    {"helper_bndstx64"},
    {"helper_boundl"},
    {"helper_boundw"},
    {"helper_cc_compute_all"},
    {"helper_cc_compute_c"},
    {"helper_cc_compute_nz"},
    {"helper_clrsb_i32"},
    {"helper_clrsb_i64"},
    {"helper_clts"},
    {"helper_clz_i32"},
    {"helper_clz_i64"},
    {"helper_cmpeqpd_xmm"},
    {"helper_cmpeqpd_ymm"},
    {"helper_cmpeqps_xmm"},
    {"helper_cmpeqps_ymm"},
    {"helper_cmpeqsd"},
    {"helper_cmpeqspd_xmm"},
    {"helper_cmpeqspd_ymm"},
    {"helper_cmpeqsps_xmm"},
    {"helper_cmpeqsps_ymm"},
    {"helper_cmpeqss"},
    {"helper_cmpeqssd"},
    {"helper_cmpeqsss"},
    {"helper_cmpequpd_xmm"},
    {"helper_cmpequpd_ymm"},
    {"helper_cmpequps_xmm"},
    {"helper_cmpequps_ymm"},
    {"helper_cmpequsd"},
    {"helper_cmpequspd_xmm"},
    {"helper_cmpequspd_ymm"},
    {"helper_cmpequsps_xmm"},
    {"helper_cmpequsps_ymm"},
    {"helper_cmpequss"},
    {"helper_cmpequssd"},
    {"helper_cmpequsss"},
    {"helper_cmpfalsepd_xmm"},
    {"helper_cmpfalsepd_ymm"},
    {"helper_cmpfalseps_xmm"},
    {"helper_cmpfalseps_ymm"},
    {"helper_cmpfalsesd"},
    {"helper_cmpfalsespd_xmm"},
    {"helper_cmpfalsespd_ymm"},
    {"helper_cmpfalsesps_xmm"},
    {"helper_cmpfalsesps_ymm"},
    {"helper_cmpfalsess"},
    {"helper_cmpfalsessd"},
    {"helper_cmpfalsesss"},
    {"helper_cmpgepd_xmm"},
    {"helper_cmpgepd_ymm"},
    {"helper_cmpgeps_xmm"},
    {"helper_cmpgeps_ymm"},
    {"helper_cmpgeqpd_xmm"},
    {"helper_cmpgeqpd_ymm"},
    {"helper_cmpgeqps_xmm"},
    {"helper_cmpgeqps_ymm"},
    {"helper_cmpgeqsd"},
    {"helper_cmpgeqss"},
    {"helper_cmpgesd"},
    {"helper_cmpgess"},
    {"helper_cmpgtpd_xmm"},
    {"helper_cmpgtpd_ymm"},
    {"helper_cmpgtps_xmm"},
    {"helper_cmpgtps_ymm"},
    {"helper_cmpgtqpd_xmm"},
    {"helper_cmpgtqpd_ymm"},
    {"helper_cmpgtqps_xmm"},
    {"helper_cmpgtqps_ymm"},
    {"helper_cmpgtqsd"},
    {"helper_cmpgtqss"},
    {"helper_cmpgtsd"},
    {"helper_cmpgtss"},
    {"helper_cmplepd_xmm"},
    {"helper_cmplepd_ymm"},
    {"helper_cmpleps_xmm"},
    {"helper_cmpleps_ymm"},
    {"helper_cmpleqpd_xmm"},
    {"helper_cmpleqpd_ymm"},
    {"helper_cmpleqps_xmm"},
    {"helper_cmpleqps_ymm"},
    {"helper_cmpleqsd"},
    {"helper_cmpleqss"},
    {"helper_cmplesd"},
    {"helper_cmpless"},
    {"helper_cmpltpd_xmm"},
    {"helper_cmpltpd_ymm"},
    {"helper_cmpltps_xmm"},
    {"helper_cmpltps_ymm"},
    {"helper_cmpltqpd_xmm"},
    {"helper_cmpltqpd_ymm"},
    {"helper_cmpltqps_xmm"},
    {"helper_cmpltqps_ymm"},
    {"helper_cmpltqsd"},
    {"helper_cmpltqss"},
    {"helper_cmpltsd"},
    {"helper_cmpltss"},
    {"helper_cmpneqpd_xmm"},
    {"helper_cmpneqpd_ymm"},
    {"helper_cmpneqps_xmm"},
    {"helper_cmpneqps_ymm"},
    {"helper_cmpneqqpd_xmm"},
    {"helper_cmpneqqpd_ymm"},
    {"helper_cmpneqqps_xmm"},
    {"helper_cmpneqqps_ymm"},
    {"helper_cmpneqqsd"},
    {"helper_cmpneqqss"},
    {"helper_cmpneqsd"},
    {"helper_cmpneqss"},
    {"helper_cmpnequpd_xmm"},
    {"helper_cmpnequpd_ymm"},
    {"helper_cmpnequps_xmm"},
    {"helper_cmpnequps_ymm"},
    {"helper_cmpnequsd"},
    {"helper_cmpnequspd_xmm"},
    {"helper_cmpnequspd_ymm"},
    {"helper_cmpnequsps_xmm"},
    {"helper_cmpnequsps_ymm"},
    {"helper_cmpnequss"},
    {"helper_cmpnequssd"},
    {"helper_cmpnequsss"},
    {"helper_cmpngepd_xmm"},
    {"helper_cmpngepd_ymm"},
    {"helper_cmpngeps_xmm"},
    {"helper_cmpngeps_ymm"},
    {"helper_cmpngeqpd_xmm"},
    {"helper_cmpngeqpd_ymm"},
    {"helper_cmpngeqps_xmm"},
    {"helper_cmpngeqps_ymm"},
    {"helper_cmpngeqsd"},
    {"helper_cmpngeqss"},
    {"helper_cmpngesd"},
    {"helper_cmpngess"},
    {"helper_cmpngtpd_xmm"},
    {"helper_cmpngtpd_ymm"},
    {"helper_cmpngtps_xmm"},
    {"helper_cmpngtps_ymm"},
    {"helper_cmpngtqpd_xmm"},
    {"helper_cmpngtqpd_ymm"},
    {"helper_cmpngtqps_xmm"},
    {"helper_cmpngtqps_ymm"},
    {"helper_cmpngtqsd"},
    {"helper_cmpngtqss"},
    {"helper_cmpngtsd"},
    {"helper_cmpngtss"},
    {"helper_cmpnlepd_xmm"},
    {"helper_cmpnlepd_ymm"},
    {"helper_cmpnleps_xmm"},
    {"helper_cmpnleps_ymm"},
    {"helper_cmpnleqpd_xmm"},
    {"helper_cmpnleqpd_ymm"},
    {"helper_cmpnleqps_xmm"},
    {"helper_cmpnleqps_ymm"},
    {"helper_cmpnleqsd"},
    {"helper_cmpnleqss"},
    {"helper_cmpnlesd"},
    {"helper_cmpnless"},
    {"helper_cmpnltpd_xmm"},
    {"helper_cmpnltpd_ymm"},
    {"helper_cmpnltps_xmm"},
    {"helper_cmpnltps_ymm"},
    {"helper_cmpnltqpd_xmm"},
    {"helper_cmpnltqpd_ymm"},
    {"helper_cmpnltqps_xmm"},
    {"helper_cmpnltqps_ymm"},
    {"helper_cmpnltqsd"},
    {"helper_cmpnltqss"},
    {"helper_cmpnltsd"},
    {"helper_cmpnltss"},
    {"helper_cmpordpd_xmm"},
    {"helper_cmpordpd_ymm"},
    {"helper_cmpordps_xmm"},
    {"helper_cmpordps_ymm"},
    {"helper_cmpordsd"},
    {"helper_cmpordspd_xmm"},
    {"helper_cmpordspd_ymm"},
    {"helper_cmpordsps_xmm"},
    {"helper_cmpordsps_ymm"},
    {"helper_cmpordss"},
    {"helper_cmpordssd"},
    {"helper_cmpordsss"},
    {"helper_cmptruepd_xmm"},
    {"helper_cmptruepd_ymm"},
    {"helper_cmptrueps_xmm"},
    {"helper_cmptrueps_ymm"},
    {"helper_cmptruesd"},
    {"helper_cmptruespd_xmm"},
    {"helper_cmptruespd_ymm"},
    {"helper_cmptruesps_xmm"},
    {"helper_cmptruesps_ymm"},
    {"helper_cmptruess"},
    {"helper_cmptruessd"},
    {"helper_cmptruesss"},
    {"helper_cmpunordpd_xmm"},
    {"helper_cmpunordpd_ymm"},
    {"helper_cmpunordps_xmm"},
    {"helper_cmpunordps_ymm"},
    {"helper_cmpunordsd"},
    {"helper_cmpunordspd_xmm"},
    {"helper_cmpunordspd_ymm"},
    {"helper_cmpunordsps_xmm"},
    {"helper_cmpunordsps_ymm"},
    {"helper_cmpunordss"},
    {"helper_cmpunordssd"},
    {"helper_cmpunordsss"},
    {"helper_comisd"},
    {"helper_comiss"},
    {"helper_cpuid"},
    {"helper_cr4_testbit"},
    {"helper_crc32"},
    {"helper_ctpop_i32"},
    {"helper_ctpop_i64"},
    {"helper_ctz_i32"},
    {"helper_ctz_i64"},
    {"helper_cvtdq2pd_xmm"},
    {"helper_cvtdq2pd_ymm"},
    {"helper_cvtdq2ps_xmm"},
    {"helper_cvtdq2ps_ymm"},
    {"helper_cvtpd2dq_xmm"},
    {"helper_cvtpd2dq_ymm"},
    {"helper_cvtpd2pi"},
    {"helper_cvtpd2ps_xmm"},
    {"helper_cvtpd2ps_ymm"},
    {"helper_cvtph2ps_xmm"},
    {"helper_cvtph2ps_ymm"},
    {"helper_cvtpi2pd"},
    {"helper_cvtpi2ps"},
    {"helper_cvtps2dq_xmm"},
    {"helper_cvtps2dq_ymm"},
    {"helper_cvtps2pd_xmm"},
    {"helper_cvtps2pd_ymm"},
    {"helper_cvtps2ph_xmm"},
    {"helper_cvtps2ph_ymm"},
    {"helper_cvtps2pi"},
    {"helper_cvtsd2si"},
    {"helper_cvtsd2sq"},
    {"helper_cvtsd2ss"},
    {"helper_cvtsi2sd"},
    {"helper_cvtsi2ss"},
    {"helper_cvtsq2sd"},
    {"helper_cvtsq2ss"},
    {"helper_cvtss2sd"},
    {"helper_cvtss2si"},
    {"helper_cvtss2sq"},
    {"helper_cvttpd2dq_xmm"},
    {"helper_cvttpd2dq_ymm"},
    {"helper_cvttpd2pi"},
    {"helper_cvttps2dq_xmm"},
    {"helper_cvttps2dq_ymm"},
    {"helper_cvttps2pi"},
    {"helper_cvttsd2si"},
    {"helper_cvttsd2sq"},
    {"helper_cvttss2si"},
    {"helper_cvttss2sq"},
    {"helper_daa"},
    {"helper_das"},
    {"helper_div_i32"},
    {"helper_div_i64"},
    {"helper_divb_AL"},
    {"helper_divl_EAX"},
    {"helper_divpd_xmm"},
    {"helper_divpd_ymm"},
    {"helper_divps_xmm"},
    {"helper_divps_ymm"},
    {"helper_divq_EAX"},
    {"helper_divsd"},
    {"helper_divss"},
    {"helper_divu_i32"},
    {"helper_divu_i64"},
    {"helper_divw_AX"},
    {"helper_dppd_xmm"},
    {"helper_dpps_xmm"},
    {"helper_dpps_ymm"},
    {"helper_dump_load"},
    {"helper_dump_registers"},
    {"helper_dump_store"},
    {"helper_emms"},
    {"helper_enter_mmx"},
    {"helper_exit_atomic"},
    {"helper_extrq_i"},
    {"helper_extrq_r"},
    {"helper_f2xm1"},
    {"helper_fabs_ST0"},
    {"helper_fadd_ST0_FT0"},
    {"helper_fadd_STN_ST0"},
    {"helper_fbld_ST0"},
    {"helper_fbst_ST0"},
    {"helper_fchs_ST0"},
    {"helper_fclex"},
    {"helper_fcom_ST0_FT0"},
    {"helper_fcomi_ST0_FT0"},
    {"helper_fcos"},
    {"helper_fdecstp"},
    {"helper_fdiv_ST0_FT0"},
    {"helper_fdiv_STN_ST0"},
    {"helper_fdivr_ST0_FT0"},
    {"helper_fdivr_STN_ST0"},
    {"helper_ffree_STN"},
    {"helper_fildl_FT0"},
    {"helper_fildl_ST0"},
    {"helper_fildll_ST0"},
    {"helper_fincstp"},
    {"helper_fist_ST0"},
    {"helper_fistl_ST0"},
    {"helper_fistll_ST0"},
    {"helper_fistt_ST0"},
    {"helper_fisttl_ST0"},
    {"helper_fisttll_ST0"},
    {"helper_fld1_ST0"},
    {"helper_fldcw"},
    {"helper_fldenv"},
    {"helper_fldl2e_ST0"},
    {"helper_fldl2t_ST0"},
    {"helper_fldl_FT0"},
    {"helper_fldl_ST0"},
    {"helper_fldlg2_ST0"},
    {"helper_fldln2_ST0"},
    {"helper_fldpi_ST0"},
    {"helper_flds_FT0"},
    {"helper_flds_ST0"},
    {"helper_fldt_ST0"},
    {"helper_fldz_FT0"},
    {"helper_fldz_ST0"},
    {"helper_fma4pd_xmm"},
    {"helper_fma4pd_ymm"},
    {"helper_fma4ps_xmm"},
    {"helper_fma4ps_ymm"},
    {"helper_fma4sd"},
    {"helper_fma4ss"},
    {"helper_fmov_FT0_STN"},
    {"helper_fmov_ST0_FT0"},
    {"helper_fmov_ST0_STN"},
    {"helper_fmov_STN_ST0"},
    {"helper_fmul_ST0_FT0"},
    {"helper_fmul_STN_ST0"},
    {"helper_fninit"},
    {"helper_fnstcw"},
    {"helper_fnstsw"},
    {"helper_fpatan"},
    {"helper_fpop"},
    {"helper_fprem"},
    {"helper_fprem1"},
    {"helper_fptan"},
    {"helper_fpush"},
    {"helper_frndint"},
    {"helper_frstor"},
    {"helper_fsave"},
    {"helper_fscale"},
    {"helper_fsin"},
    {"helper_fsincos"},
    {"helper_fsqrt"},
    {"helper_fstenv"},
    {"helper_fstl_ST0"},
    {"helper_fsts_ST0"},
    {"helper_fstt_ST0"},
    {"helper_fsub_ST0_FT0"},
    {"helper_fsub_STN_ST0"},
    {"helper_fsubr_ST0_FT0"},
    {"helper_fsubr_STN_ST0"},
    {"helper_fucom_ST0_FT0"},
    {"helper_fucomi_ST0_FT0"},
    {"helper_fwait"},
    {"helper_fxam_ST0"},
    {"helper_fxchg_ST0_STN"},
    {"helper_fxrstor"},
    {"helper_fxsave"},
    {"helper_fxtract"},
    {"helper_fyl2x"},
    {"helper_fyl2xp1"},
    {"helper_gvec_abs16"},
    {"helper_gvec_abs32"},
    {"helper_gvec_abs64"},
    {"helper_gvec_abs8"},
    {"helper_gvec_add16"},
    {"helper_gvec_add32"},
    {"helper_gvec_add64"},
    {"helper_gvec_add8"},
    {"helper_gvec_adds16"},
    {"helper_gvec_adds32"},
    {"helper_gvec_adds64"},
    {"helper_gvec_adds8"},
    {"helper_gvec_and"},
    {"helper_gvec_andc"},
    {"helper_gvec_andcs"},
    {"helper_gvec_ands"},
    {"helper_gvec_bitsel"},
    {"helper_gvec_dup16"},
    {"helper_gvec_dup32"},
    {"helper_gvec_dup64"},
    {"helper_gvec_dup8"},
    {"helper_gvec_eq16"},
    {"helper_gvec_eq32"},
    {"helper_gvec_eq64"},
    {"helper_gvec_eq8"},
    {"helper_gvec_eqs16"},
    {"helper_gvec_eqs32"},
    {"helper_gvec_eqs64"},
    {"helper_gvec_eqs8"},
    {"helper_gvec_eqv"},
    {"helper_gvec_le16"},
    {"helper_gvec_le32"},
    {"helper_gvec_le64"},
    {"helper_gvec_le8"},
    {"helper_gvec_les16"},
    {"helper_gvec_les32"},
    {"helper_gvec_les64"},
    {"helper_gvec_les8"},
    {"helper_gvec_leu16"},
    {"helper_gvec_leu32"},
    {"helper_gvec_leu64"},
    {"helper_gvec_leu8"},
    {"helper_gvec_leus16"},
    {"helper_gvec_leus32"},
    {"helper_gvec_leus64"},
    {"helper_gvec_leus8"},
    {"helper_gvec_lt16"},
    {"helper_gvec_lt32"},
    {"helper_gvec_lt64"},
    {"helper_gvec_lt8"},
    {"helper_gvec_lts16"},
    {"helper_gvec_lts32"},
    {"helper_gvec_lts64"},
    {"helper_gvec_lts8"},
    {"helper_gvec_ltu16"},
    {"helper_gvec_ltu32"},
    {"helper_gvec_ltu64"},
    {"helper_gvec_ltu8"},
    {"helper_gvec_ltus16"},
    {"helper_gvec_ltus32"},
    {"helper_gvec_ltus64"},
    {"helper_gvec_ltus8"},
    {"helper_gvec_mov"},
    {"helper_gvec_mul16"},
    {"helper_gvec_mul32"},
    {"helper_gvec_mul64"},
    {"helper_gvec_mul8"},
    {"helper_gvec_muls16"},
    {"helper_gvec_muls32"},
    {"helper_gvec_muls64"},
    {"helper_gvec_muls8"},
    {"helper_gvec_nand"},
    {"helper_gvec_ne16"},
    {"helper_gvec_ne32"},
    {"helper_gvec_ne64"},
    {"helper_gvec_ne8"},
    {"helper_gvec_neg16"},
    {"helper_gvec_neg32"},
    {"helper_gvec_neg64"},
    {"helper_gvec_neg8"},
    {"helper_gvec_nor"},
    {"helper_gvec_not"},
    {"helper_gvec_or"},
    {"helper_gvec_orc"},
    {"helper_gvec_ors"},
    {"helper_gvec_rotl16i"},
    {"helper_gvec_rotl16v"},
    {"helper_gvec_rotl32i"},
    {"helper_gvec_rotl32v"},
    {"helper_gvec_rotl64i"},
    {"helper_gvec_rotl64v"},
    {"helper_gvec_rotl8i"},
    {"helper_gvec_rotl8v"},
    {"helper_gvec_rotr16v"},
    {"helper_gvec_rotr32v"},
    {"helper_gvec_rotr64v"},
    {"helper_gvec_rotr8v"},
    {"helper_gvec_sar16i"},
    {"helper_gvec_sar16v"},
    {"helper_gvec_sar32i"},
    {"helper_gvec_sar32v"},
    {"helper_gvec_sar64i"},
    {"helper_gvec_sar64v"},
    {"helper_gvec_sar8i"},
    {"helper_gvec_sar8v"},
    {"helper_gvec_shl16i"},
    {"helper_gvec_shl16v"},
    {"helper_gvec_shl32i"},
    {"helper_gvec_shl32v"},
    {"helper_gvec_shl64i"},
    {"helper_gvec_shl64v"},
    {"helper_gvec_shl8i"},
    {"helper_gvec_shl8v"},
    {"helper_gvec_shr16i"},
    {"helper_gvec_shr16v"},
    {"helper_gvec_shr32i"},
    {"helper_gvec_shr32v"},
    {"helper_gvec_shr64i"},
    {"helper_gvec_shr64v"},
    {"helper_gvec_shr8i"},
    {"helper_gvec_shr8v"},
    {"helper_gvec_smax16"},
    {"helper_gvec_smax32"},
    {"helper_gvec_smax64"},
    {"helper_gvec_smax8"},
    {"helper_gvec_smin16"},
    {"helper_gvec_smin32"},
    {"helper_gvec_smin64"},
    {"helper_gvec_smin8"},
    {"helper_gvec_ssadd16"},
    {"helper_gvec_ssadd32"},
    {"helper_gvec_ssadd64"},
    {"helper_gvec_ssadd8"},
    {"helper_gvec_sssub16"},
    {"helper_gvec_sssub32"},
    {"helper_gvec_sssub64"},
    {"helper_gvec_sssub8"},
    {"helper_gvec_sub16"},
    {"helper_gvec_sub32"},
    {"helper_gvec_sub64"},
    {"helper_gvec_sub8"},
    {"helper_gvec_subs16"},
    {"helper_gvec_subs32"},
    {"helper_gvec_subs64"},
    {"helper_gvec_subs8"},
    {"helper_gvec_umax16"},
    {"helper_gvec_umax32"},
    {"helper_gvec_umax64"},
    {"helper_gvec_umax8"},
    {"helper_gvec_umin16"},
    {"helper_gvec_umin32"},
    {"helper_gvec_umin64"},
    {"helper_gvec_umin8"},
    {"helper_gvec_usadd16"},
    {"helper_gvec_usadd32"},
    {"helper_gvec_usadd64"},
    {"helper_gvec_usadd8"},
    {"helper_gvec_ussub16"},
    {"helper_gvec_ussub32"},
    {"helper_gvec_ussub64"},
    {"helper_gvec_ussub8"},
    {"helper_gvec_xor"},
    {"helper_gvec_xors"},
    {"helper_haddpd_xmm"},
    {"helper_haddpd_ymm"},
    {"helper_haddps_xmm"},
    {"helper_haddps_ymm"},
    {"helper_hsubpd_xmm"},
    {"helper_hsubpd_ymm"},
    {"helper_hsubps_xmm"},
    {"helper_hsubps_ymm"},
    {"helper_icebp"},
    {"helper_idivb_AL"},
    {"helper_idivl_EAX"},
    {"helper_idivq_EAX"},
    {"helper_idivw_AX"},
    {"helper_insertq_i"},
    {"helper_insertq_r"},
    {"helper_into"},
    {"helper_iret_ind"},
    {"helper_iret_protected"},
    {"helper_iret_real"},
    {"helper_jit"},
    {"helper_jmp_ind"},
    {"helper_lar"},
    {"helper_lcall_protected"},
    {"helper_lcall_real"},
    {"helper_ld_i128"},
    {"helper_ldmxcsr"},
    {"helper_ljmp_protected"},
    {"helper_lldt"},
    {"helper_load_seg"},
    {"helper_lookup_tb_ptr"},
    {"helper_lret_protected"},
    {"helper_lsl"},
    {"helper_ltr"},
    {"helper_maskmov_mmx"},
    {"helper_maskmov_xmm"},
    {"helper_maxpd_xmm"},
    {"helper_maxpd_ymm"},
    {"helper_maxps_xmm"},
    {"helper_maxps_ymm"},
    {"helper_maxsd"},
    {"helper_maxss"},
    {"helper_memset"},
    {"helper_minpd_xmm"},
    {"helper_minpd_ymm"},
    {"helper_minps_xmm"},
    {"helper_minps_ymm"},
    {"helper_minsd"},
    {"helper_minss"},
    {"helper_movmskpd_xmm"},
    {"helper_movmskpd_ymm"},
    {"helper_movmskps_xmm"},
    {"helper_movmskps_ymm"},
    {"helper_mpsadbw_xmm"},
    {"helper_mpsadbw_ymm"},
    {"helper_mulpd_xmm"},
    {"helper_mulpd_ymm"},
    {"helper_mulps_xmm"},
    {"helper_mulps_ymm"},
    {"helper_mulsd"},
    {"helper_mulsh_i64"},
    {"helper_mulss"},
    {"helper_muluh_i64"},
    {"helper_nonatomic_cmpxchgo"},
    {"helper_packssdw_mmx"},
    {"helper_packssdw_xmm"},
    {"helper_packssdw_ymm"},
    {"helper_packsswb_mmx"},
    {"helper_packsswb_xmm"},
    {"helper_packsswb_ymm"},
    {"helper_packusdw_xmm"},
    {"helper_packusdw_ymm"},
    {"helper_packuswb_mmx"},
    {"helper_packuswb_xmm"},
    {"helper_packuswb_ymm"},
    {"helper_palignr_mmx"},
    {"helper_palignr_xmm"},
    {"helper_palignr_ymm"},
    {"helper_pause"},
    {"helper_pavgb_mmx"},
    {"helper_pavgb_xmm"},
    {"helper_pavgb_ymm"},
    {"helper_pavgw_mmx"},
    {"helper_pavgw_xmm"},
    {"helper_pavgw_ymm"},
    {"helper_pblendvb_xmm"},
    {"helper_pblendvb_ymm"},
    {"helper_pblendw_xmm"},
    {"helper_pblendw_ymm"},
    {"helper_pclmulqdq_xmm"},
    {"helper_pclmulqdq_ymm"},
    {"helper_pcmpestri_xmm"},
    {"helper_pcmpestrm_xmm"},
    {"helper_pcmpistri_xmm"},
    {"helper_pcmpistrm_xmm"},
    {"helper_pdep"},
    {"helper_pext"},
    {"helper_pf2id"},
    {"helper_pf2iw"},
    {"helper_pfacc"},
    {"helper_pfadd"},
    {"helper_pfcmpeq"},
    {"helper_pfcmpge"},
    {"helper_pfcmpgt"},
    {"helper_pfmax"},
    {"helper_pfmin"},
    {"helper_pfmul"},
    {"helper_pfnacc"},
    {"helper_pfpnacc"},
    {"helper_pfrcp"},
    {"helper_pfrsqrt"},
    {"helper_pfsub"},
    {"helper_pfsubr"},
    {"helper_phaddd_mmx"},
    {"helper_phaddd_xmm"},
    {"helper_phaddd_ymm"},
    {"helper_phaddsw_mmx"},
    {"helper_phaddsw_xmm"},
    {"helper_phaddsw_ymm"},
    {"helper_phaddw_mmx"},
    {"helper_phaddw_xmm"},
    {"helper_phaddw_ymm"},
    {"helper_phminposuw_xmm"},
    {"helper_phsubd_mmx"},
    {"helper_phsubd_xmm"},
    {"helper_phsubd_ymm"},
    {"helper_phsubsw_mmx"},
    {"helper_phsubsw_xmm"},
    {"helper_phsubsw_ymm"},
    {"helper_phsubw_mmx"},
    {"helper_phsubw_xmm"},
    {"helper_phsubw_ymm"},
    {"helper_pi2fd"},
    {"helper_pi2fw"},
    {"helper_pmaddubsw_mmx"},
    {"helper_pmaddubsw_xmm"},
    {"helper_pmaddubsw_ymm"},
    {"helper_pmaddwd_mmx"},
    {"helper_pmaddwd_xmm"},
    {"helper_pmaddwd_ymm"},
    {"helper_pmovdldup_xmm"},
    {"helper_pmovdldup_ymm"},
    {"helper_pmovshdup_xmm"},
    {"helper_pmovshdup_ymm"},
    {"helper_pmovsldup_xmm"},
    {"helper_pmovsldup_ymm"},
    {"helper_pmovsxbd_xmm"},
    {"helper_pmovsxbd_ymm"},
    {"helper_pmovsxbq_xmm"},
    {"helper_pmovsxbq_ymm"},
    {"helper_pmovsxbw_xmm"},
    {"helper_pmovsxbw_ymm"},
    {"helper_pmovsxdq_xmm"},
    {"helper_pmovsxdq_ymm"},
    {"helper_pmovsxwd_xmm"},
    {"helper_pmovsxwd_ymm"},
    {"helper_pmovsxwq_xmm"},
    {"helper_pmovsxwq_ymm"},
    {"helper_pmovzxbd_xmm"},
    {"helper_pmovzxbd_ymm"},
    {"helper_pmovzxbq_xmm"},
    {"helper_pmovzxbq_ymm"},
    {"helper_pmovzxbw_xmm"},
    {"helper_pmovzxbw_ymm"},
    {"helper_pmovzxdq_xmm"},
    {"helper_pmovzxdq_ymm"},
    {"helper_pmovzxwd_xmm"},
    {"helper_pmovzxwd_ymm"},
    {"helper_pmovzxwq_xmm"},
    {"helper_pmovzxwq_ymm"},
    {"helper_pmuldq_xmm"},
    {"helper_pmuldq_ymm"},
    {"helper_pmulhrsw_mmx"},
    {"helper_pmulhrsw_xmm"},
    {"helper_pmulhrsw_ymm"},
    {"helper_pmulhrw_mmx"},
    {"helper_pmulhuw_mmx"},
    {"helper_pmulhuw_xmm"},
    {"helper_pmulhuw_ymm"},
    {"helper_pmulhw_mmx"},
    {"helper_pmulhw_xmm"},
    {"helper_pmulhw_ymm"},
    {"helper_pmuludq_mmx"},
    {"helper_pmuludq_xmm"},
    {"helper_pmuludq_ymm"},
    {"helper_psadbw_mmx"},
    {"helper_psadbw_xmm"},
    {"helper_psadbw_ymm"},
    {"helper_pshufb_mmx"},
    {"helper_pshufb_xmm"},
    {"helper_pshufb_ymm"},
    {"helper_pshufd_xmm"},
    {"helper_pshufd_ymm"},
    {"helper_pshufhw_xmm"},
    {"helper_pshufhw_ymm"},
    {"helper_pshuflw_xmm"},
    {"helper_pshuflw_ymm"},
    {"helper_pshufw_mmx"},
    {"helper_psignb_mmx"},
    {"helper_psignb_xmm"},
    {"helper_psignb_ymm"},
    {"helper_psignd_mmx"},
    {"helper_psignd_xmm"},
    {"helper_psignd_ymm"},
    {"helper_psignw_mmx"},
    {"helper_psignw_xmm"},
    {"helper_psignw_ymm"},
    {"helper_pslld_mmx"},
    {"helper_pslld_xmm"},
    {"helper_pslld_ymm"},
    {"helper_pslldq_xmm"},
    {"helper_pslldq_ymm"},
    {"helper_psllq_mmx"},
    {"helper_psllq_xmm"},
    {"helper_psllq_ymm"},
    {"helper_psllw_mmx"},
    {"helper_psllw_xmm"},
    {"helper_psllw_ymm"},
    {"helper_psrad_mmx"},
    {"helper_psrad_xmm"},
    {"helper_psrad_ymm"},
    {"helper_psraw_mmx"},
    {"helper_psraw_xmm"},
    {"helper_psraw_ymm"},
    {"helper_psrld_mmx"},
    {"helper_psrld_xmm"},
    {"helper_psrld_ymm"},
    {"helper_psrldq_xmm"},
    {"helper_psrldq_ymm"},
    {"helper_psrlq_mmx"},
    {"helper_psrlq_xmm"},
    {"helper_psrlq_ymm"},
    {"helper_psrlw_mmx"},
    {"helper_psrlw_xmm"},
    {"helper_psrlw_ymm"},
    {"helper_pswapd"},
    {"helper_ptest_xmm"},
    {"helper_ptest_ymm"},
    {"helper_punpckhbw_mmx"},
    {"helper_punpckhbw_xmm"},
    {"helper_punpckhbw_ymm"},
    {"helper_punpckhdq_mmx"},
    {"helper_punpckhdq_xmm"},
    {"helper_punpckhdq_ymm"},
    {"helper_punpckhqdq_xmm"},
    {"helper_punpckhqdq_ymm"},
    {"helper_punpckhwd_mmx"},
    {"helper_punpckhwd_xmm"},
    {"helper_punpckhwd_ymm"},
    {"helper_punpcklbw_mmx"},
    {"helper_punpcklbw_xmm"},
    {"helper_punpcklbw_ymm"},
    {"helper_punpckldq_mmx"},
    {"helper_punpckldq_xmm"},
    {"helper_punpckldq_ymm"},
    {"helper_punpcklqdq_xmm"},
    {"helper_punpcklqdq_ymm"},
    {"helper_punpcklwd_mmx"},
    {"helper_punpcklwd_xmm"},
    {"helper_punpcklwd_ymm"},
    {"helper_raise_exception"},
    {"helper_raise_interrupt"},
    {"helper_rcpps_xmm"},
    {"helper_rcpps_ymm"},
    {"helper_rcpss"},
    {"helper_rdpid"},
    {"helper_rdpkru"},
    {"helper_rdpmc"},
    {"helper_rdrand"},
    {"helper_rdtsc"},
    {"helper_read_eflags"},
    {"helper_rechecking_single_step"},
    {"helper_rem_i32"},
    {"helper_rem_i64"},
    {"helper_remu_i32"},
    {"helper_remu_i64"},
    {"helper_roundpd_xmm"},
    {"helper_roundpd_ymm"},
    {"helper_roundps_xmm"},
    {"helper_roundps_ymm"},
    {"helper_roundsd_xmm"},
    {"helper_roundss_xmm"},
    {"helper_rsqrtps_xmm"},
    {"helper_rsqrtps_ymm"},
    {"helper_rsqrtss"},
    {"helper_sar_i64"},
    {"helper_sha1msg1"},
    {"helper_sha1msg2"},
    {"helper_sha1nexte"},
    {"helper_sha1rnds4_f0"},
    {"helper_sha1rnds4_f1"},
    {"helper_sha1rnds4_f2"},
    {"helper_sha1rnds4_f3"},
    {"helper_sha256msg1"},
    {"helper_sha256msg2"},
    {"helper_sha256rnds2"},
    {"helper_shl_i64"},
    {"helper_shr_i64"},
    {"helper_shufpd_xmm"},
    {"helper_shufpd_ymm"},
    {"helper_shufps_xmm"},
    {"helper_shufps_ymm"},
    {"helper_single_step"},
    {"helper_sqrtpd_xmm"},
    {"helper_sqrtpd_ymm"},
    {"helper_sqrtps_xmm"},
    {"helper_sqrtps_ymm"},
    {"helper_sqrtsd"},
    {"helper_sqrtss"},
    {"helper_st_i128"},
    {"helper_subpd_xmm"},
    {"helper_subpd_ymm"},
    {"helper_subps_xmm"},
    {"helper_subps_ymm"},
    {"helper_subsd"},
    {"helper_subss"},
    {"helper_syscall"},
    {"helper_sysenter"},
    {"helper_sysexit"},
    {"helper_sysret"},
    {"helper_ucomisd"},
    {"helper_ucomiss"},
    {"helper_update_mxcsr"},
    {"helper_verr"},
    {"helper_verw"},
    {"helper_vpermd_ymm"},
    {"helper_vpermdq_ymm"},
    {"helper_vpermilpd_imm_xmm"},
    {"helper_vpermilpd_imm_ymm"},
    {"helper_vpermilpd_xmm"},
    {"helper_vpermilpd_ymm"},
    {"helper_vpermilps_imm_xmm"},
    {"helper_vpermilps_imm_ymm"},
    {"helper_vpermilps_xmm"},
    {"helper_vpermilps_ymm"},
    {"helper_vpermq_ymm"},
    {"helper_vpgatherdd_xmm"},
    {"helper_vpgatherdd_ymm"},
    {"helper_vpgatherdq_xmm"},
    {"helper_vpgatherdq_ymm"},
    {"helper_vpgatherqd_xmm"},
    {"helper_vpgatherqd_ymm"},
    {"helper_vpgatherqq_xmm"},
    {"helper_vpgatherqq_ymm"},
    {"helper_vpmaskmovd_st_xmm"},
    {"helper_vpmaskmovd_st_ymm"},
    {"helper_vpmaskmovd_xmm"},
    {"helper_vpmaskmovd_ymm"},
    {"helper_vpmaskmovq_st_xmm"},
    {"helper_vpmaskmovq_st_ymm"},
    {"helper_vpmaskmovq_xmm"},
    {"helper_vpmaskmovq_ymm"},
    {"helper_vpsllvd_xmm"},
    {"helper_vpsllvd_ymm"},
    {"helper_vpsllvq_xmm"},
    {"helper_vpsllvq_ymm"},
    {"helper_vpsravd_xmm"},
    {"helper_vpsravd_ymm"},
    {"helper_vpsravq_xmm"},
    {"helper_vpsravq_ymm"},
    {"helper_vpsrlvd_xmm"},
    {"helper_vpsrlvd_ymm"},
    {"helper_vpsrlvq_xmm"},
    {"helper_vpsrlvq_ymm"},
    {"helper_vtestpd_xmm"},
    {"helper_vtestpd_ymm"},
    {"helper_vtestps_xmm"},
    {"helper_vtestps_ymm"},
    {"helper_write_eflags"},
    {"helper_wrpkru"},
    {"helper_xgetbv"},
    {"helper_xrstor"},
    {"helper_xsave"},
    {"helper_xsaveopt"},
    {"helper_xsetbv"},
};

typedef struct { const char *sym_name; const char *hash_name; } HelperAlias;

static const HelperAlias kHelperAliases[] = {
    { "helper_memset", "memset" },
};

/* Runtime table: name -> id, with ids supplied by helper_name_hash(). */
typedef struct { const char *name; uint32_t id; } HelperEntry;
static HelperEntry *g_hash = NULL;
static size_t g_hash_count = 0;

/* Returns the name to hash for a given ELF symbol name (itself, unless aliased). */
static const char *hash_name_for(const char *sym_name)
{
    for (size_t i = 0; i < sizeof(kHelperAliases) / sizeof(kHelperAliases[0]); ++i)
        if (!strcmp(sym_name, kHelperAliases[i].sym_name))
            return kHelperAliases[i].hash_name;
    return sym_name;
}

static int cmp_key_entry(const void *key, const void *elem)
{
    return strcmp((const char *)key, ((const HelperEntry *)elem)->name);
}
static int cmp_entry_entry(const void *a, const void *b)
{
    return strcmp(((const HelperEntry *)a)->name, ((const HelperEntry *)b)->name);
}
static const HelperEntry *lookup_helper(const char *name)
{
    return (const HelperEntry *)bsearch(name, g_hash, g_hash_count,
                                        sizeof(HelperEntry), cmp_key_entry);
}

/* Build g_hash from kHelperNames[] by calling the perfect-hash API for each id. */
static void init_helper_hash(void)
{
    size_t n = sizeof(kHelperNames) / sizeof(kHelperNames[0]);
    HelperEntry *arr = (HelperEntry *)calloc(n, sizeof(*arr));
    uint8_t *seen = (uint8_t *)calloc(HELPER_HASH_N, 1);
    if (!arr || !seen) die("out of memory");
    for (size_t i = 0; i < n; ++i) {
        const char *sym = kHelperNames[i].name;
        const char *hn  = hash_name_for(sym);
        int32_t slot = helper_name_hash(hn);
        if (slot < 0 || slot >= HELPER_HASH_N)
            die("helper_name_hash(\"%s\") returned out-of-range slot %" PRId32, hn, slot);
        arr[i].name = sym;
        arr[i].id   = (uint32_t)slot;
        if (seen[slot])
            warn("helper id %u is shared by '%s' and an earlier entry", (unsigned)slot, sym);
        else
            seen[slot] = 1;
    }
    /* kHelperNames[] is sorted; bsearch() relies on it. */
    for (size_t i = 1; i < n; ++i)
        if (strcmp(arr[i - 1].name, arr[i].name) >= 0)
            die("internal helper name table not sorted at '%s'", arr[i].name);
    free(seen);
    g_hash = arr;
    g_hash_count = n;
}

/* Override both the name set and the ids.  Two line forms are accepted:
 *   "symbol_name" => 123,                  explicit id
 *   "symbol_name" => "hash_name",          id via helper_name_hash("hash_name")
 * The second form is how an alias such as helper_memset -> memset is expressed.
 */
static void load_hash_file(const char *path)
{
    FILE *f = fopen(path, "r");
    if (!f) die("cannot open hash file '%s': %s", path, strerror(errno));
    HelperEntry *arr = NULL;
    size_t n = 0, cap = 0;
    char line[4096];
    while (fgets(line, sizeof line, f)) {
        char *q1 = strchr(line, '"'); if (!q1) continue;
        char *q2 = strchr(q1 + 1, '"'); if (!q2) continue;
        size_t len = (size_t)(q2 - (q1 + 1));
        char *arrow = strstr(q2 + 1, "=>");
        if (!arrow || len == 0) continue;
        char *p = arrow + 2;
        while (*p && isspace((unsigned char)*p)) ++p;

        uint32_t id;
        if (*p == '"') {
            char *q3 = strchr(p + 1, '"');
            if (!q3 || q3 == p + 1) continue;
            size_t hl = (size_t)(q3 - (p + 1));
            char *hn = (char *)malloc(hl + 1);
            if (!hn) die("out of memory");
            memcpy(hn, p + 1, hl); hn[hl] = '\0';
            int32_t slot = helper_name_hash(hn);
            if (slot < 0 || slot >= HELPER_HASH_N)
                die("helper_name_hash(\"%s\") returned out-of-range slot %" PRId32, hn, slot);
            free(hn);
            id = (uint32_t)slot;
        } else {
            if (!isdigit((unsigned char)*p)) continue;
            errno = 0; char *end = NULL;
            unsigned long v = strtoul(p, &end, 10);
            if (end == p || errno || v > 0xffffffffUL) continue;
            id = (uint32_t)v;
        }
        if (n == cap) {
            cap = cap ? cap * 2 : 256;
            HelperEntry *t = (HelperEntry *)realloc(arr, cap * sizeof(*arr));
            if (!t) die("out of memory");
            arr = t;
        }
        char *name = (char *)malloc(len + 1);
        if (!name) die("out of memory");
        memcpy(name, q1 + 1, len); name[len] = '\0';
        arr[n].name = name; arr[n].id = id; ++n;
    }
    fclose(f);
    if (n == 0) die("hash file '%s' contains no \"name\" => ID entries", path);
    qsort(arr, n, sizeof(*arr), cmp_entry_entry);
    for (size_t i = 1; i < n; ++i)
        if (!strcmp(arr[i - 1].name, arr[i].name) && arr[i - 1].id != arr[i].id)
            warn("hash file has conflicting IDs for '%s'", arr[i].name);
    g_hash = arr; g_hash_count = n;
}

/* ---- collected data ---- */
typedef struct { uint32_t sym_index; uint32_t helper_id; } Record;
typedef struct { uint64_t key, value, seq; const char *name; } FDesc;
typedef struct {
    uint64_t key, value;
    int color, left, right, index;
} FNode;

static void *xrealloc(void *p, size_t n)
{
    void *q = realloc(p, n);
    if (!q) die("out of memory");
    return q;
}
static void push_record(Record **a, size_t *n, size_t *cap, Record r)
{
    if (*n == *cap) { *cap = *cap ? *cap * 2 : 128; *a = xrealloc(*a, *cap * sizeof(**a)); }
    (*a)[(*n)++] = r;
}
static void push_fdesc(FDesc **a, size_t *n, size_t *cap, FDesc d)
{
    if (*n == *cap) { *cap = *cap ? *cap * 2 : 64; *a = xrealloc(*a, *cap * sizeof(**a)); }
    (*a)[(*n)++] = d;
}

/* Reproduce /Fx([0-9a-f]+)$/i, returning the parsed (wrapping) 64-bit key. */
static int match_fx(const char *name, uint64_t *key)
{
    size_t n = strlen(name);
    if (n < 3) return 0;
    size_t s = n;
    while (s > 0 && isxdigit((unsigned char)name[s - 1])) --s;
    if (s == n || s < 2) return 0;
    if (tolower((unsigned char)name[s - 2]) != 'f') return 0;
    if (tolower((unsigned char)name[s - 1]) != 'x') return 0;
    uint64_t v = 0;
    for (size_t i = s; i < n; ++i) {
        unsigned char c = (unsigned char)name[i];
        unsigned d = isdigit(c) ? (unsigned)(c - '0')
                                : (unsigned)(tolower(c) - 'a' + 10);
        v = v * 16 + d;                       /* wraps like a 64-bit UV */
    }
    *key = v;
    return 1;
}

/* Scan all symbol tables of one type; fills helper records and func descriptors. */
static uint64_t scan_symtabs(uint32_t want_type, const uint8_t *buf, size_t fsize,
                             const Shdr *sh, uint64_t shnum, uint64_t text_addr,
                             Record **recs, size_t *nrec, size_t *rcap,
                             FDesc **fdesc, size_t *nfdesc, size_t *fcap)
{
    uint64_t tables = 0;
    for (uint64_t i = 0; i < shnum; ++i) {
        const Shdr *st = &sh[i];
        if (st->sh_type != want_type) continue;
        ++tables;
        if (!range_ok(st->sh_offset, st->sh_size, fsize)) {
            warn("symbol table at section %" PRIu64 " is out of file bounds", i); continue;
        }
        if (st->sh_link >= shnum) {
            warn("symbol table at section %" PRIu64 " has bad sh_link", i); continue;
        }
        const Shdr *str = &sh[st->sh_link];
        if (!range_ok(str->sh_offset, str->sh_size, fsize)) {
            warn("string table for section %" PRIu64 " is out of file bounds", i); continue;
        }
        uint64_t entsize = st->sh_entsize ? st->sh_entsize : SYM64_SIZE;
        if (entsize < SYM64_SIZE) {
            warn("symbol table at section %" PRIu64 " has sh_entsize < 24", i); continue;
        }
        uint64_t nsyms = st->sh_size / entsize;
        const uint8_t *strp = buf + str->sh_offset;
        size_t strsz = (size_t)str->sh_size;
        for (uint64_t j = 0; j < nsyms; ++j) {
            const uint8_t *sym = buf + st->sh_offset + j * entsize;
            uint32_t st_name = rd32(sym);
            uint8_t  st_info = sym[4];
            uint64_t st_value = rd64(sym + 8);
            const char *name = table_string(strp, strsz, st_name);
            if (!*name) continue;

            const HelperEntry *he = lookup_helper(name);
            if (he) {
                Record r = { (uint32_t)j, he->id };
                push_record(recs, nrec, rcap, r);
                if (g_verbose) {
                    const char *hn = hash_name_for(name);
                    if (hn != name)
                        printf("  helper  [%6" PRIu64 "] %-46s -> id %u (helper_name_hash(\"%s\"))\n",
                               j, name, he->id, hn);
                    else
                        printf("  helper  [%6" PRIu64 "] %-46s -> id %u\n", j, name, he->id);
                }
            }

            /* Script: type == FUNC(2) && bind == GLOBAL(1) && /Fx([0-9a-f]+)$/i */
            if ((st_info >> 4) == STB_GLOBAL && (st_info & 0xf) == STT_FUNC) {
                uint64_t key;
                if (match_fx(name, &key) && st_value >= text_addr) {
                    FDesc d = { key, st_value - text_addr, j, name };
                    push_fdesc(fdesc, nfdesc, fcap, d);
                    if (g_verbose)
                        printf("  funcmap [%6" PRIu64 "] %-46s key=0x%" PRIx64
                               " value=0x%" PRIx64 "\n", j, name, key, d.value);
                }
            }
        }
    }
    return tables;
}

static int cmp_fdesc(const void *a, const void *b)
{
    const FDesc *x = a, *y = b;
    if (x->key < y->key) return -1;
    if (x->key > y->key) return 1;
    if (x->seq < y->seq) return -1;       /* Perl's sort is stable */
    if (x->seq > y->seq) return 1;
    return 0;
}

/* build_balanced_bst(): mid = int((start+end)/2), recurse left/right */
static int build_balanced(FNode *nd, int lo, int hi)
{
    if (lo > hi) return -1;
    int mid = (lo + hi) / 2;
    nd[mid].left  = build_balanced(nd, lo, mid - 1);
    nd[mid].right = build_balanced(nd, mid + 1, hi);
    return mid;
}
/* recolor_by_level(): level % 2 == 0 -> BLACK, else RED */
static void recolor(FNode *nd, int i, int level)
{
    if (i < 0) return;
    nd[i].color = (level % 2 == 0) ? RB_BLACK : RB_RED;
    recolor(nd, nd[i].left,  level + 1);
    recolor(nd, nd[i].right, level + 1);
}
/* collect_nodes_in_order(): left, self (index = counter++), right */
static void inorder(FNode *nd, int i, int *order, size_t *counter)
{
    if (i < 0) return;
    inorder(nd, nd[i].left, order, counter);
    size_t k = (*counter)++;
    nd[i].index = (int)k;
    order[k] = i;
    inorder(nd, nd[i].right, order, counter);
}

/* Build the exact .funcmap byte image. */
static uint8_t *emit_funcmap(FDesc *desc, size_t n, size_t *len)
{
    size_t sz = n ? 8 + 32 * n : 8;
    uint8_t *b = (uint8_t *)calloc(1, sz);
    if (!b) die("out of memory");
    if (n == 0) {
        wrr(b,     NONE_IDX, 4);
        wrr(b + 4, 0, 4);
        *len = sz;
        return b;
    }
    qsort(desc, n, sizeof(*desc), cmp_fdesc);
    FNode *nd = (FNode *)calloc(n, sizeof(*nd));
    int *order = (int *)calloc(n, sizeof(*order));
    if (!nd || !order) die("out of memory");
    for (size_t i = 0; i < n; ++i) {
        nd[i].key = desc[i].key; nd[i].value = desc[i].value;
        nd[i].left = nd[i].right = nd[i].index = -1;
    }
    int root = build_balanced(nd, 0, (int)n - 1);
    recolor(nd, root, 0);
    size_t cnt = 0;
    inorder(nd, root, order, &cnt);

    wrr(b,     (uint32_t)nd[root].index, 4);
    wrr(b + 4, (uint32_t)n, 4);
    for (size_t i = 0; i < n; ++i) {
        int ni = order[i];
        uint8_t *p = b + 8 + 32 * i;
        uint32_t l = nd[ni].left  < 0 ? NONE_IDX : (uint32_t)nd[nd[ni].left].index;
        uint32_t r = nd[ni].right < 0 ? NONE_IDX : (uint32_t)nd[nd[ni].right].index;
        wrr(p,      l, 4);
        wrr(p + 4,  r, 4);
        p[8] = (uint8_t)nd[ni].color;
        p[9] = p[10] = p[11] = 0;
        wrr(p + 12, nd[ni].key,   8);
        wrr(p + 20, nd[ni].value, 8);
        wrr(p + 28, 0, 4);
    }
    if (g_verbose)
        printf("  funcmap tree: %zu nodes, root index %d, header { %u, %u }\n",
               n, nd[root].index, nd[root].index, (unsigned)n);
    free(order); free(nd);
    *len = sz;
    return b;
}

static uint8_t *emit_helpermap(Record *recs, size_t nrec, size_t *len)
{
    size_t sz = nrec * 8;
    uint8_t *b = (uint8_t *)calloc(1, sz ? sz : 1);
    if (!b) die("out of memory");
    for (size_t i = 0; i < nrec; ++i) {
        wrr(b + 8 * i,     recs[i].sym_index, 4);
        wrr(b + 8 * i + 4, recs[i].helper_id, 4);
    }
    *len = sz;
    return b;
}

static uint8_t *read_file(const char *path, size_t *size)
{
    FILE *f = fopen(path, "rb");
    if (!f) die("cannot open '%s': %s", path, strerror(errno));
    if (fseek(f, 0, SEEK_END) != 0) die("cannot seek '%s'", path);
    long sz = ftell(f);
    if (sz < 0) die("cannot determine size of '%s'", path);
    rewind(f);
    uint8_t *b = (uint8_t *)malloc((size_t)sz ? (size_t)sz : 1);
    if (!b) die("out of memory");
    if (sz > 0 && fread(b, 1, (size_t)sz, f) != (size_t)sz) die("short read on '%s'", path);
    fclose(f); *size = (size_t)sz;
    return b;
}

/* One new section's recipe. */
typedef struct {
    const char *name;
    uint8_t *data;
    size_t size;
    uint64_t file_align, addr_align, entsize, addr, offset;
    int enabled;
} NewSec;

static void usage(FILE *f)
{
    fputs(
        "Usage: elf_add_maps [options] input.elf\n"
        "  -o FILE        output ELF (default: <input>.helpermap.elf)\n"
        "  -v, --verbose  list matched symbols and func descriptors\n"
        "  --hash FILE    override helper name/ID list ('\"name\" => ID,'\n"
        "                 or '\"name\" => \"hash_name\",' lines)\n"
        "  --no-alloc     clear SHF_ALLOC and sh_addr\n"
        "  --le           force little-endian record bytes\n"
        "  --no-funcmap   add only .helpermap (previous behaviour)\n"
        "  --force        add sections even if they already exist\n"
        "  -h, --help     show this help\n", f);
}

int main(int argc, char **argv)
{
    const char *in_path = NULL, *out_path = NULL, *hash_path = NULL;
    int use_alloc = 1, force_le = 0, want_funcmap = 1, force = 0;

    for (int i = 1; i < argc; ++i) {
        const char *a = argv[i];
        if (!strcmp(a, "-h") || !strcmp(a, "--help")) { usage(stdout); return 0; }
        else if (!strcmp(a, "-o")) { if (i + 1 >= argc) die("-o needs a file name"); out_path = argv[++i]; }
        else if (!strncmp(a, "--output=", 9)) out_path = a + 9;
        else if (!strcmp(a, "-v") || !strcmp(a, "--verbose")) g_verbose = 1;
        else if (!strcmp(a, "--hash")) { if (i + 1 >= argc) die("--hash needs a file name"); hash_path = argv[++i]; }
        else if (!strncmp(a, "--hash=", 7)) hash_path = a + 7;
        else if (!strcmp(a, "--no-alloc")) use_alloc = 0;
        else if (!strcmp(a, "--le")) force_le = 1;
        else if (!strcmp(a, "--no-funcmap")) want_funcmap = 0;
        else if (!strcmp(a, "--force")) force = 1;
        else if (a[0] == '-') { fprintf(stderr, "unknown option: %s\n", a); usage(stderr); return 1; }
        else { if (in_path) die("more than one input file given"); in_path = a; }
    }
    if (!in_path) { usage(stderr); return 1; }
    if (hash_path) load_hash_file(hash_path);
    else init_helper_hash();
    if (!out_path) {
        size_t l = strlen(in_path);
        char *p = (char *)malloc(l + 16);
        if (!p) die("out of memory");
        memcpy(p, in_path, l); memcpy(p + l, ".helpermap.elf", 15);
        out_path = p;
    }

    size_t fsize = 0;
    uint8_t *buf = read_file(in_path, &fsize);
    if (fsize < EHDR64_SIZE) die("'%s' is too small to be an ELF64 file", in_path);
    if (buf[0] != 0x7f || buf[1] != 'E' || buf[2] != 'L' || buf[3] != 'F')
        die("'%s' is not an ELF file", in_path);
    if (buf[4] != ELFCLASS64) die("only ELF64 is supported (aarch64 / riscv64)");
    if (buf[5] == ELFDATA2LSB) g_be = 0;
    else if (buf[5] == ELFDATA2MSB) g_be = 1;
    else die("unknown ELF data encoding %u", buf[5]);
    g_rec_be = force_le ? 0 : g_be;
    if (buf[6] != EV_CURRENT) die("unsupported ELF ident version %u", buf[6]);

    Ehdr eh; parse_ehdr(buf, &eh);
    if (eh.e_machine != EM_AARCH64 && eh.e_machine != EM_RISCV)
        warn("e_machine=%u is neither EM_AARCH64(183) nor EM_RISCV(243); continuing",
             eh.e_machine);
    if (eh.e_shentsize != SHDR64_SIZE) die("e_shentsize=%u, expected 64", eh.e_shentsize);
    if (eh.e_shoff == 0) die("input has no section header table");
    if (eh.e_shoff > (uint64_t)fsize || (uint64_t)fsize - eh.e_shoff < SHDR64_SIZE)
        die("section header table lies outside the file");

    uint64_t shnum = eh.e_shnum;
    if (shnum == 0) shnum = rd64(buf + eh.e_shoff + 32);
    if (shnum < 1 || shnum > ((uint64_t)fsize - eh.e_shoff) / SHDR64_SIZE)
        die("implausible section count %" PRIu64, shnum);

    Shdr *sh = (Shdr *)calloc((size_t)shnum, sizeof(*sh));
    if (!sh) die("out of memory");
    for (uint64_t i = 0; i < shnum; ++i)
        parse_shdr(buf + eh.e_shoff + i * SHDR64_SIZE, &sh[i]);

    uint64_t shstrndx = eh.e_shstrndx;
    if (shstrndx == SHN_XINDEX) shstrndx = rd32(buf + eh.e_shoff + 40);
    if (shstrndx == SHN_UNDEF)
        die("input has no .shstrtab (e_shstrndx=0); cannot name the new sections");
    if (shstrndx >= shnum) die("e_shstrndx %" PRIu64 " is out of range", shstrndx);
    if (sh[shstrndx].sh_type != SHT_STRTAB)
        warn("section %" PRIu64 " is used as .shstrtab but has type %u",
             shstrndx, sh[shstrndx].sh_type);
    if (!range_ok(sh[shstrndx].sh_offset, sh[shstrndx].sh_size, fsize))
        die(".shstrtab lies outside the file");

    const uint8_t *shstr = buf + sh[shstrndx].sh_offset;
    size_t shstr_sz = (size_t)sh[shstrndx].sh_size;

    /* Refuse to duplicate sections (unless --force). */
    if (!force) {
        for (uint64_t i = 0; i < shnum; ++i) {
            const char *nm = table_string(shstr, shstr_sz, sh[i].sh_name);
            if (!strcmp(nm, FUNCMAP_NAME) || !strcmp(nm, HELPERMAP_NAME))
                die("input already has a %s section (use --force to add another)", nm);
        }
    }

    /* .text's sh_addr, used as the base for func descriptor values. */
    uint64_t text_addr = 0;
    for (uint64_t i = 0; i < shnum; ++i) {
        if (!strcmp(table_string(shstr, shstr_sz, sh[i].sh_name), ".text")) {
            text_addr = sh[i].sh_addr; break;
        }
    }

    /* ---- gather data ---- */
    Record *recs = NULL;   size_t nrec = 0, rcap = 0;
    FDesc  *fdesc = NULL;  size_t nfdesc = 0, fcap = 0;
    uint64_t tables = scan_symtabs(SHT_SYMTAB, buf, fsize, sh, shnum, text_addr,
                                   &recs, &nrec, &rcap, &fdesc, &nfdesc, &fcap);
    if (tables == 0) {
        warn("no SHT_SYMTAB found; falling back to dynamic symbol tables");
        tables = scan_symtabs(SHT_DYNSYM, buf, fsize, sh, shnum, text_addr,
                              &recs, &nrec, &rcap, &fdesc, &nfdesc, &fcap);
    }
    if (tables == 0) warn("no symbol table at all; both maps will be empty");

    /* ---- build the two section images ---- */
    NewSec news[2];
    memset(news, 0, sizeof news);
    news[0].name = FUNCMAP_NAME;   news[0].enabled = want_funcmap;
    news[0].file_align = 32; news[0].addr_align = 32; news[0].entsize = 32;
    news[1].name = HELPERMAP_NAME; news[1].enabled = 1;
    news[1].file_align = 8;  news[1].addr_align = 8;  news[1].entsize = 8;
    news[0].data = emit_funcmap(fdesc, nfdesc, &news[0].size);
    news[1].data = emit_helpermap(recs, nrec, &news[1].size);

    if (want_funcmap)
        printf(".funcmap:   %zu descriptors -> %zu bytes (%zu records)\n",
               nfdesc, news[0].size, nfdesc ? (news[0].size - 8) / 32 : 0);
    else
        printf(".funcmap:   disabled (--no-funcmap)\n");
    printf(".helpermap: %zu symbols     -> %zu bytes (%zu records)\n",
           nrec, news[1].size, nrec);

    /* ---- section-name strings ---- */
    uint64_t name_off[2];
    size_t extra_shstr = 0;
    for (int i = 0; i < 2; ++i) {
        if (!news[i].enabled) { name_off[i] = 0; continue; }
        name_off[i] = find_string(shstr, shstr_sz, news[i].name);
        if (name_off[i] == UINT64_MAX) {
            name_off[i] = shstr_sz + extra_shstr;
            extra_shstr += strlen(news[i].name) + 1;
        }
    }
    if (shstr_sz + extra_shstr > 0xffffffffULL) die(".shstrtab would exceed 4 GiB");

    /* ---- sh_addr assignment (the script's ordering, aligned) ---- */
    uint64_t max_end = 0;
    if (use_alloc) {
        for (uint64_t i = 0; i < shnum; ++i)
            if ((sh[i].sh_flags & SHF_ALLOC) && sh[i].sh_addr != 0) {
                uint64_t end = sh[i].sh_addr + sh[i].sh_size;
                if (end > max_end) max_end = end;
            }
    }
    uint64_t cursor = max_end;
    for (int i = 0; i < 2; ++i) {
        if (!news[i].enabled) continue;
        cursor = align_up(cursor, news[i].addr_align);
        news[i].addr = use_alloc ? cursor : 0;
        cursor += news[i].size;
    }

    /* ---- build output ---- */
    size_t extra = (extra_shstr ? shstr_sz + extra_shstr : 0) + 64;
    for (int i = 0; i < 2; ++i)
        if (news[i].enabled) extra += news[i].file_align + news[i].size;
    extra += 16 + (size_t)((shnum + 2) * SHDR64_SIZE) + 64;
    if ((uint64_t)fsize + extra > (uint64_t)SIZE_MAX) die("output would be too large");
    uint8_t *out = (uint8_t *)malloc((size_t)fsize + extra);
    if (!out) die("out of memory");
    memcpy(out, buf, fsize);
    size_t off = fsize;

    if (extra_shstr) {
        size_t base = off;
        memcpy(out + off, shstr, shstr_sz); off += shstr_sz;
        for (int i = 0; i < 2; ++i) {
            if (!news[i].enabled || name_off[i] < shstr_sz) continue;
            size_t l = strlen(news[i].name) + 1;
            memcpy(out + off, news[i].name, l); off += l;
        }
        sh[shstrndx].sh_offset = base;
        sh[shstrndx].sh_size = shstr_sz + extra_shstr;
    }

    for (int i = 0; i < 2; ++i) {
        if (!news[i].enabled) continue;
        size_t so = (size_t)align_up(off, news[i].file_align);
        if (so > off) { memset(out + off, 0, so - off); off = so; }
        if (news[i].size) memcpy(out + off, news[i].data, news[i].size);
        news[i].offset = so;
        off += news[i].size;
    }

    size_t shoff = (size_t)align_up(off, 16);
    if (shoff > off) { memset(out + off, 0, shoff - off); off = shoff; }

    uint64_t nnew = 0;
    for (int i = 0; i < 2; ++i) if (news[i].enabled) ++nnew;
    uint64_t new_shnum = shnum + nnew;
    if (new_shnum >= SHN_LORESERVE) { eh.e_shnum = 0; sh[0].sh_size = new_shnum; }
    else                            { eh.e_shnum = (uint16_t)new_shnum; sh[0].sh_size = 0; }
    if (shstrndx >= SHN_LORESERVE) { eh.e_shstrndx = SHN_XINDEX; sh[0].sh_link = (uint32_t)shstrndx; }
    else                           { eh.e_shstrndx = (uint16_t)shstrndx; sh[0].sh_link = 0; }

    for (uint64_t i = 0; i < shnum; ++i) { emit_shdr(out + off, &sh[i]); off += SHDR64_SIZE; }
    for (int i = 0; i < 2; ++i) {
        if (!news[i].enabled) continue;
        Shdr ns; memset(&ns, 0, sizeof ns);
        ns.sh_name      = (uint32_t)name_off[i];
        ns.sh_type      = SHT_PROGBITS;
        ns.sh_flags     = use_alloc ? SHF_ALLOC : 0;
        ns.sh_addr      = news[i].addr;
        ns.sh_offset    = news[i].offset;
        ns.sh_size      = news[i].size;
        ns.sh_link      = 0;
        ns.sh_info      = 0;
        ns.sh_addralign = news[i].file_align;
        ns.sh_entsize   = news[i].entsize;
        emit_shdr(out + off, &ns);
        off += SHDR64_SIZE;
    }

    wrf(out + 0x28, shoff,         8);
    wrf(out + 0x3c, eh.e_shnum,    2);
    wrf(out + 0x3e, eh.e_shstrndx, 2);

    FILE *of = fopen(out_path, "wb");
    if (!of) die("cannot write '%s': %s", out_path, strerror(errno));
    if (fwrite(out, 1, off, of) != off) die("short write on '%s'", out_path);
    if (fclose(of) != 0) die("cannot close '%s': %s", out_path, strerror(errno));
    struct stat st;
    if (stat(in_path, &st) == 0) chmod(out_path, st.st_mode & 07777);

    uint64_t idx = shnum;
    for (int i = 0; i < 2; ++i) {
        if (!news[i].enabled) continue;
        printf("wrote %-11s section %" PRIu64 ", offset 0x%" PRIx64
               ", size %zu, align %" PRIu64 ", entsize %" PRIu64 "\n",
               news[i].name, idx++, news[i].offset, news[i].size,
               news[i].file_align, news[i].entsize);
    }
    printf("output: '%s'\n", out_path);
    printf("verify: readelf -S -x .funcmap -x .helpermap '%s'\n", out_path);

    for (int i = 0; i < 2; ++i) free(news[i].data);
    free(recs); free(fdesc); free(sh); free(buf); free(out);
    return 0;
}
