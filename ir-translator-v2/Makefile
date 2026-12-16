LEX = flex
BISON = bison
ARCH_HOST := $(shell uname -m)
ARCH_TARGET := $(shell uname -m)
ifeq ($(ARCH_TARGET), aarch64)
	LLVM_PATH = /home/felix/Install/llvm
else ifeq ($(ARCH_TARGET), riscv64)
	LLVM_PATH = /home/felix/Install/llvm_riscv
endif
CFLAGS = -O0 -g -Wall -I/usr/include/glib-2.0 -I$(LLVM_PATH)/include
ifeq ($(ARCH_HOST), aarch64)
	CFLAGS += -I/usr/lib64/glib-2.0/include
else ifeq ($(ARCH_HOST), riscv64)
	CFLAGS += -I/usr/lib/riscv64-linux-gnu/glib-2.0/include
endif
LLVM_LDFLAGS := $(shell $(LLVM_PATH)/bin/llvm-config --ldflags --libs all 2>/dev/null | tr -d '\n')
LDFLAGS := $(LLVM_LDFLAGS) -lffi -lz -lstdc++ -lm -ltinfo -lzstd -lglib-2.0
ifeq ($(ARCH_HOST), aarch64)
	LDFLAGS += -L/usr/lib64
else ifeq ($(ARCH_HOST), riscv64)
	LDFLAGS += -L/usr/lib/riscv64-linux-gnu
endif

# ============================================================================
# QEMU TCG preprocessed-file collection
#
# Required variable:
#   QEMU_TOP   - path to the QEMU source tree (e.g. /path/to/qemu-runtime)
#
# Optional variables:
#   QEMU_BUILD - build directory (default: $(QEMU_TOP)/build)
#   QEMU_CC    - C compiler to use (default: clang)
#   QEMU_TARGET_LIST - target list (default: x86_64-linux-user)
#   QEMU_FPU_AES_SRC   - crypto/aes.c, appended to fpu_helper.c before the fpu
#                        preprocessed file is collected
#                        (default: $(QEMU_TOP)/crypto/aes.c)
#   QEMU_FPU_CLMUL_SRC - crypto/clmul.c, appended right after aes.c
#                        (default: $(QEMU_TOP)/crypto/clmul.c)
#
# Examples:
#   make qemu-preprocess QEMU_TOP=/home/felix/Github/qemu          # fpu_helper.c
#   make qemu-preprocess-tcg-runtime QEMU_TOP=/home/felix/Github/qemu
# ============================================================================

QEMU_BUILD ?= $(QEMU_TOP)/build
QEMU_CC ?= clang
QEMU_TARGET_LIST ?= x86_64-linux-user

# ---------- fpu_helper.c (target i386) --------------------------------------
QEMU_FPU_DIR := $(QEMU_TOP)/fpu
QEMU_TCG_DIR := $(QEMU_TOP)/target/i386/tcg
QEMU_FPU_HELPER := $(QEMU_TCG_DIR)/fpu_helper.c

# Files we create / modify (used by clean to undo everything).
# Evaluated at recipe time (not parse time) so QEMU_TOP set on the command
# line is honored, and we never match QEMU's own .inc files.
define COPIED_INCS
$(foreach f,$(notdir $(wildcard $(QEMU_FPU_DIR)/*.inc)),$(QEMU_TCG_DIR)/$f)
endef

# Marker file recording that fpu_helper.c was assembled (for clean restoration)
SOFTFLOAT_MARKER := $(QEMU_TCG_DIR)/.softfloat_prepended

# These sources are APPENDED to fpu_helper.c (in this order) so their helper
# bodies show up in the -E output collected for PREPROCESSED_OBJ_FPU.  Override
# individually if your QEMU tree keeps them somewhere else.
QEMU_FPU_AES_SRC   ?= $(QEMU_TOP)/crypto/aes.c
QEMU_FPU_CLMUL_SRC ?= $(QEMU_TOP)/crypto/clmul.c

# Every appended block is bracketed by its own sentinel, written INTO
# fpu_helper.c.  Idempotence is therefore checked on the file content, not on a
# marker file: a tree already preprocessed by an older Makefile still has
# .softfloat_prepended but may be missing one of these blocks, which is exactly
# the case we need to catch.
#
# IMPORTANT: the AES sentinel string must NOT be renamed.  Trees already
# preprocessed with the previous Makefile contain that exact string; renaming
# it would make us append aes.c a second time.
FPU_AES_SENTINEL   := IR-TRANSLATOR-V2-AES-APPENDED
FPU_CLMUL_SENTINEL := IR-TRANSLATOR-V2-CLMUL-APPENDED

# Each entry is '<sentinel>|<source path>', processed in order.  To append yet
# another source: add a ?= variable above and one quoted entry here - no recipe
# change needed.  ('|' is used as separator because paths never contain it.)
FPU_APPEND_LIST := \
	'$(FPU_AES_SENTINEL)|$(QEMU_FPU_AES_SRC)' \
	'$(FPU_CLMUL_SENTINEL)|$(QEMU_FPU_CLMUL_SRC)'

# Per-target object paths (relative to QEMU_BUILD)
PREPROCESSED_OBJ_FPU       := libqemu-$(QEMU_TARGET_LIST).a.p/target_i386_tcg_fpu_helper.c.o
PREPROCESSED_OBJ_TCG_RT    := libuser.a.p/accel_tcg_tcg-runtime.c.o
PREPROCESSED_OBJ_CC_HELPER := libqemu-$(QEMU_TARGET_LIST).a.p/target_i386_tcg_cc_helper.c.o
PREPROCESSED_OBJ_INT_HELPER := libqemu-$(QEMU_TARGET_LIST).a.p/target_i386_tcg_int_helper.c.o
PREPROCESSED_OBJ_USER_EXEC  := libuser.a.p/accel_tcg_user-exec.c.o

# Default (backward-compatible) preprocessed output
PREPROCESSED_OBJ := $(PREPROCESSED_OBJ_FPU)
PREPROCESSED_OUT := $(QEMU_BUILD)/$(PREPROCESSED_OBJ).E

# Build-log captured from V=1 (contains the full clang command line)
BUILD_LOG := $(QEMU_BUILD)/fpu_helper_build.log

# ----------------------------------------------------------------------------
# Makefile name to pass to recursive $(MAKE) calls (test-san, cov-run, ...).
# MAKEFILE_LIST also contains every -include'd .d file, so $(lastword ...) is
# NOT safe here: it would resolve to a dependency file instead of this
# Makefile.  The top-level makefile is always the FIRST entry.
# ----------------------------------------------------------------------------
TOP_MAKEFILE := $(firstword $(MAKEFILE_LIST))

# ----------------------------------------------------------------------------
# Automatic header dependencies
#
# Every compile asks the compiler to record the headers that translation unit
# really includes, into a <name>.d file sitting next to the <name>.o.  Those
# .d files are -include'd at the bottom of this Makefile, which is what makes
# a change to ANY header (tcg_ast.h, qemu_cpu_sizes.h, lexer.yy.h,
# parser.tab.h, ...) rebuild exactly the objects that include it and relink
# the affected binaries.  Hand-maintained "foo.o: foo.h" lines always rot, so
# there are none.
#
#   -MMD  generate dependencies for user headers only (not system headers)
#   -MP   emit a phony rule for each header, so deleting/renaming a header
#         does NOT break the build with "No rule to make target 'xxx.h'"
#   -MF   explicit .d path (works for .san/<san>/ and .cov/ objects too)
#   -MT   the exact object name as the target of the generated rule
#
# This is a recursively-expanded variable, so $@ is resolved per recipe.
# Override with DEPFLAGS= (empty) to disable dep generation entirely.
#
# qemu_cpu_sizes.h is generated on demand (see the rule below) and must exist
# BEFORE any .c that #includes it is compiled - including on the very first
# build, when no .d files exist yet, and under `make -j`.  It is therefore an
# order-only prerequisite of every compile rule: make builds it first, but its
# timestamp alone does not force a rebuild.  Actual content changes do force
# one, via the .d files.  (`tcg_mapper` already lists it as a normal prereq.)
# ----------------------------------------------------------------------------
DEPFLAGS ?= -MMD -MP -MF $(@:.o=.d) -MT $@
QEMU_CPU_SIZE_HDR := qemu_cpu_sizes.h

# Object lists are shared by the native build and the sanitizer build.
COMMON_OBJS  := parser.tab.o lexer.yy.o mapper_util.o helper_lookup.o \
	util.o expander.o operand_static_types.o i386_cpu.o
MAPPER_OBJS  := $(COMMON_OBJS) mapper.o tcg_llvm_tag.o tcg2llvm.o
PRINTER_OBJS := $(COMMON_OBJS) printer.o

all: tcg_mapper tcg_printer

tcg_mapper: qemu_cpu_sizes.h $(MAPPER_OBJS)
	gcc -o $@ $(MAPPER_OBJS) $(LDFLAGS) -lfl

tcg_printer: $(PRINTER_OBJS)
	gcc -o $@ $^ $(LDFLAGS) -lfl

parser.tab.o: parser.tab.c lexer.yy.h
lexer.yy.o: lexer.yy.c lexer.yy.h

%.o: %.c | $(QEMU_CPU_SIZE_HDR) qemu-cpu-sizes-distance
	gcc $(CFLAGS) $(DEPFLAGS) -c $< -o $@

lexer.yy.c lexer.yy.h: lexer.l
	$(LEX) -o lexer.yy.c --header-file=lexer.yy.h $^

parser.tab.c: parser.y
	$(BISON) -d $^

# `bison -d` writes parser.tab.c AND parser.tab.h together.  The .d files
# will list parser.tab.h as a prerequisite of any object that includes it, so
# make needs an explicit rule for the header too.  The test keeps this cheap:
# when bison has already produced both files, do nothing; if only the .c is
# present, regenerate from parser.y (also safe under parallel make).
parser.tab.h: parser.tab.c
	@test -f "$@" || $(BISON) -d parser.y

helper_lookup.c: helpers.gperf
	gperf -t -L ANSI-C -N lookup_helper $^ > helper_lookup.c

# ----------------------------------------------------------------------------
# DISTANCE_FROM_<MEMBER>_TO_ENV  (integer literals, emitted by
# gen_qemu_sizes.py)
#
# For EVERY member of the QEMUAOT_AUX auxiliary struct at
# CPUState.neg.qemuaot_aux, gen_qemu_sizes.py collects the byte distance from
# that member to the start of CPUArchState (env), alongside the other
# constants, using its existing mechanism (a tentative definition whose ELF
# symbol size equals the value - no execution, so cross builds still work):
#
#   sizeof(CPUState) - offsetof(CPUState, neg.qemuaot_aux.<member>)
#
# Each is written into qemu_cpu_sizes.h as an INTEGER LITERAL:
#   #define DISTANCE_FROM_COUNTERS_HELPER_DEFAULT_TO_ENV  <number>
#   ...
#   #define DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV     <number>
#   #define DISTANCE_FROM_SSP_TO_ENV                     <number>  (legacy alias)
# because the code that actually includes this header is built against a
# DIFFERENT set of QEMU headers, where CPUState may be undeclared or laid out
# differently.  A sizeof()/offsetof() expression would be wrong or would not
# compile there; a literal also works in #if.
#
# Like every other constant in the header, they are computed for THIS native
# machine from the QEMU build's own compile flags, which is why the header is
# kept locally until `make clean`.  Refresh with:
#   make qemu-cpu-sizes QEMU_CPU_SIZE_BUILD=/path/to/qemu-build
# (gen_qemu_sizes.py accepts --aux-path=... / --aux-member=... /
#  --no-aux-distance / --ssp-distance-field=... / --no-ssp-distance if a QEMU
#  tree names the struct or its members differently; see GEN_SIZES_FLAGS.)
#
# The separate compile-and-run probe that used to live here was removed: it
# could not reproduce the recorded compile command's cwd / -I paths and failed
# with "qemu/osdep.h file not found".  Reusing the generator's own
# compile_probe() (which swaps only the input and -o paths of an exact entry
# from compile_commands.json) fixes that for good.
#
# Migration via `qemu-cpu-sizes-distance`: headers produced by an older
# generator / Makefile are up to date from make's point of view, so their
# recipe never runs.  This phony order-only prerequisite of every compile rule
# runs on each make invocation, and prints a one-time hint when an existing
# header lacks the literal macro.  It never needs QEMU_CPU_SIZE_BUILD, never
# touches the header itself, and is a NO-OP (no mtime change, no rebuild from
# the .d files) once the macro is present.  Order-only is what makes this safe:
# a phony prerequisite forces ORDER but never marks .o / binaries out of date.
#
# `make templates` copies qemu_cpu_sizes.h into helper_templates/, so the
# literal travels with the header automatically.
# ----------------------------------------------------------------------------

# Extra switches for gen_qemu_sizes.py, if a QEMU tree needs them.
GEN_SIZES_FLAGS ?=

# Migration / consistency hint (phony, see the explanation above).
qemu-cpu-sizes-distance:
	@if [ -f "$(QEMU_CPU_SIZE_HDR)" ] && \
	   ! grep -Eq '^[[:space:]]*#[[:space:]]*define[[:space:]]+DISTANCE_FROM_SSP_TO_ENV[[:space:]]+[0-9]+' \
	        "$(QEMU_CPU_SIZE_HDR)"; then \
		echo "NOTE: $(QEMU_CPU_SIZE_HDR) has no numeric DISTANCE_FROM_*_TO_ENV constants."; \
		echo "      Regenerate once with: make qemu-cpu-sizes QEMU_CPU_SIZE_BUILD=/path/to/qemu-build"; \
	fi

ifeq ($(wildcard qemu_cpu_sizes.h),)
# Absent: pull in the sanity check so the failure message is a useful one.
 qemu_cpu_sizes.h: check-qemu-cpu-size-build
endif

qemu_cpu_sizes.h:
	@if [ -f "$@" ]; then \
		echo "qemu_cpu_sizes.h: already present, keeping it"; \
		echo "                  ('make qemu-cpu-sizes' to refresh, 'make clean' to drop)"; \
		exit 0; \
	fi; \
	if [ -z "$(QEMU_CPU_SIZE_BUILD)" ]; then \
		echo "ERROR: QEMU_CPU_SIZE_BUILD is not set."; \
		echo "Usage: make QEMU_CPU_SIZE_BUILD=/path/to/qemu-build"; \
		exit 1; \
	fi; \
	if [ ! -d "$(QEMU_CPU_SIZE_BUILD)" ]; then \
		echo "ERROR: QEMU_CPU_SIZE_BUILD directory '$(QEMU_CPU_SIZE_BUILD)' does not exist."; \
		exit 1; \
	fi; \
	echo "Generating qemu_cpu_sizes.h from $(QEMU_CPU_SIZE_BUILD) ..."; \
	ninja -C $(QEMU_CPU_SIZE_BUILD) -t compdb > $(QEMU_CPU_SIZE_BUILD)/compile_commands.json; \
	python3 gen_qemu_sizes.py --build-dir $(QEMU_CPU_SIZE_BUILD) --target i386 --sse-status $(GEN_SIZES_FLAGS) --out qemu_cpu_sizes.h; \
	echo "Generated qemu_cpu_sizes.h (kept until 'make clean')"

# Force a refresh even though the header already exists.
qemu-cpu-sizes: check-qemu-cpu-size-build
	ninja -C $(QEMU_CPU_SIZE_BUILD) -t compdb > $(QEMU_CPU_SIZE_BUILD)/compile_commands.json
	python3 gen_qemu_sizes.py --build-dir $(QEMU_CPU_SIZE_BUILD) --target i386 --sse-status $(GEN_SIZES_FLAGS) --out qemu_cpu_sizes.h
	@echo "Refreshed qemu_cpu_sizes.h from $(QEMU_CPU_SIZE_BUILD)"

check-qemu-cpu-size-build:
	@if [ -z "$(QEMU_CPU_SIZE_BUILD)" ]; then \
		echo "ERROR: QEMU_CPU_SIZE_BUILD is not set."; \
		echo "Usage: make QEMU_CPU_SIZE_BUILD=/path/to/qemu-build"; \
		exit 1; \
	fi
	@if [ ! -d "$(QEMU_CPU_SIZE_BUILD)" ]; then \
		echo "ERROR: QEMU_CPU_SIZE_BUILD directory '$(QEMU_CPU_SIZE_BUILD)' does not exist."; \
		exit 1; \
	fi

# ============================================================================
# QEMU TCG preprocessing targets
# ============================================================================
HELPER_TMPL_DIR  := collect_helper_templates

# Convenience entry point: fpu_helper.c
#   user-exec.c + softfloat.c are prepended, then crypto/aes.c and
#   crypto/clmul.c are APPENDED, before its -E preprocessed file is collected.
qemu-preprocess: check-qemu-top $(QEMU_BUILD)/Makefile copy-fpu-files prepare-fpu-helper capture-command-fpu preprocess-extract-fpu
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_FPU).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_FPU).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

# Convenience entry point: accel/tcg/tcg-runtime.c
# No .inc files copied, no source modification required.
qemu-preprocess-tcg-runtime: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-tcg-runtime preprocess-extract-tcg-runtime
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_TCG_RT).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_TCG_RT).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

# Convenience entry point: target/i386/tcg/cc_helper.c
# No .inc files copied, no source modification required.
qemu-preprocess-cc-helper: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-cc-helper preprocess-extract-cc-helper
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_CC_HELPER).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_CC_HELPER).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

# Convenience entry point: target/i386/tcg/int_helper.c
# No .inc files copied, no source modification required.
qemu-preprocess-int-helper: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-int-helper preprocess-extract-int-helper
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_INT_HELPER).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_INT_HELPER).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

# Convenience entry point: accel/tcg/user-exec.c
# No .inc files copied, no source modification required.
qemu-preprocess-user-exec: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-user-exec preprocess-extract-user-exec
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_USER_EXEC).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_USER_EXEC).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

# --- 1. sanity check ---------------------------------------------------------

check-qemu-top:
	@if [ -z "$(QEMU_TOP)" ]; then \
		echo "ERROR: QEMU_TOP is not set."; \
		echo "Usage: make qemu-preprocess QEMU_TOP=/path/to/qemu-source"; \
		exit 1; \
	fi
	@if [ ! -d "$(QEMU_TOP)" ]; then \
		echo "ERROR: QEMU_TOP directory '$(QEMU_TOP)' does not exist."; \
		exit 1; \
	fi
	@if [ ! -f "$(QEMU_TOP)/configure" ]; then \
		echo "ERROR: '$(QEMU_TOP)/configure' not found; is this a QEMU source tree?"; \
		exit 1; \
	fi
	@if [ ! -f "$(QEMU_FPU_HELPER)" ]; then \
		echo "ERROR: target file '$(QEMU_FPU_HELPER)' not found."; \
		exit 1; \
	fi
	@if [ ! -f "$(QEMU_TOP)/accel/tcg/tcg-runtime.c" ]; then \
		echo "ERROR: target file '$(QEMU_TOP)/accel/tcg/tcg-runtime.c' not found."; \
		exit 1; \
	fi
	@if [ ! -f "$(QEMU_TCG_DIR)/cc_helper.c" ]; then \
		echo "ERROR: target file '$(QEMU_TCG_DIR)/cc_helper.c' not found."; \
		exit 1; \
	fi
	@if [ ! -f "$(QEMU_TCG_DIR)/int_helper.c" ]; then \
		echo "ERROR: target file '$(QEMU_TCG_DIR)/int_helper.c' not found."; \
		exit 1; \
	fi
	@if [ ! -f "$(QEMU_TOP)/accel/tcg/user-exec.c" ]; then \
		echo "ERROR: target file '$(QEMU_TOP)/accel/tcg/user-exec.c' not found."; \
		exit 1; \
	fi

# --- 2. copy fpu/*.inc into target/i386/tcg/ --------------------------------
# (Only used by the fpu_helper.c target.)

copy-fpu-files:
	@mkdir -p $(QEMU_TCG_DIR)
	@for inc in $(call COPIED_INCS); do \
		base=$${inc##*/}; \
		cp -f "$(QEMU_FPU_DIR)/$$base" "$$inc"; \
		echo "copied: $(QEMU_FPU_DIR)/$$base -> $$inc"; \
	done

# --- 3. assemble fpu_helper.c -------------------------------------------------
# (Only used by the fpu_helper.c target / PREPROCESSED_OBJ_FPU.)
#
# One guarded step builds the file that is later passed through clang -E and
# collected into collect_helper_templates/:
#   1. prepend accel/tcg/user-exec.c + fpu/softfloat.c   (existing behaviour)
#   2. APPEND $(QEMU_TOP)/crypto/aes.c
#   3. APPEND $(QEMU_TOP)/crypto/clmul.c
#
# All operations are idempotent and reversible:
#   * the prepend is guarded by $(SOFTFLOAT_MARKER),
#   * each append is guarded by its own sentinel comment inside the file
#     (FPU_APPEND_LIST), so a partially-upgraded tree gets only the missing
#     blocks added,
#   * clean-qemu-source restores fpu_helper.c.orig and removes the marker,
#     which drops ALL appended blocks along with the prepend.
#
# Each append is built in a temp file and added with ONE `cat >>`, so an
# interruption can never leave a half-written (but sentinel-tagged) block.
# All sources are checked up-front, before the prepend, so a missing file
# cannot leave a half-modified QEMU tree.
prepare-fpu-helper:
	@set -e; \
	tmp=""; \
	trap 'rm -f "$$tmp"' EXIT; \
	for entry in $(FPU_APPEND_LIST); do \
		sentinel=$${entry%%|*}; src=$${entry#*|}; \
		if ! grep -qF "$$sentinel" "$(QEMU_FPU_HELPER)" 2>/dev/null; then \
			if [ ! -f "$$src" ]; then \
				echo "ERROR: $$src not found."; \
				echo "       QEMU_TOP=$(QEMU_TOP)"; \
				echo "       Override with QEMU_FPU_AES_SRC= / QEMU_FPU_CLMUL_SRC="; \
				exit 1; \
			fi; \
		fi; \
	done; \
	if [ -f "$(SOFTFLOAT_MARKER)" ]; then \
		echo "softfloat.c already prepended (marker exists): $(SOFTFLOAT_MARKER)"; \
	else \
		echo "Prepending $(QEMU_FPU_DIR)/softfloat.c to $(QEMU_FPU_HELPER) ..."; \
		cp -f "$(QEMU_FPU_HELPER)" "$(QEMU_FPU_HELPER).orig"; \
		cat "$(QEMU_TOP)/accel/tcg/user-exec.c" "$(QEMU_FPU_DIR)/softfloat.c" "$(QEMU_FPU_HELPER).orig" > "$(QEMU_FPU_HELPER)"; \
		touch "$(SOFTFLOAT_MARKER)"; \
		echo "done (original saved as fpu_helper.c.orig)."; \
	fi; \
	for entry in $(FPU_APPEND_LIST); do \
		sentinel=$${entry%%|*}; src=$${entry#*|}; \
		if grep -qF "$$sentinel" "$(QEMU_FPU_HELPER)" 2>/dev/null; then \
			echo "already appended to $(QEMU_FPU_HELPER) ($$sentinel present): $$src"; \
		else \
			echo "Appending $$src to $(QEMU_FPU_HELPER) ..."; \
			tmp="$$(mktemp)"; \
			printf '\n/* BEGIN %s: %s */\n' "$$sentinel" "$$src" > "$$tmp"; \
			cat "$$src" >> "$$tmp"; \
			printf '\n/* END %s */\n' "$$sentinel" >> "$$tmp"; \
			cat "$$tmp" >> "$(QEMU_FPU_HELPER)"; \
			rm -f "$$tmp"; tmp=""; \
			echo "done (appended before preprocessing)."; \
		fi; \
	done; \
	trap - EXIT

# Backward-compatible name: `make prepend-softfloat` still works and now
# performs both appends.
prepend-softfloat: prepare-fpu-helper

# --- 4. configure (shared) --------------------------------------------------

$(QEMU_BUILD)/Makefile:
	@echo "Creating build directory: $(QEMU_BUILD)"
	@mkdir -p $(QEMU_BUILD)
	@cd $(QEMU_BUILD) && \
		CFLAGS="-DAOT=1" $(QEMU_TOP)/configure \
			--target-list=$(QEMU_TARGET_LIST) \
			--enable-debug \
			--enable-debug-tcg \
			--enable-plugins \
			--cc=$(QEMU_CC)

# --- 4b. capture the compile command (per target) ----------------------------

BUILD_LOG_FPU       := $(QEMU_BUILD)/fpu_helper_build.log
BUILD_LOG_TCG_RT    := $(QEMU_BUILD)/tcg_runtime_build.log
BUILD_LOG_CC        := $(QEMU_BUILD)/cc_helper_build.log
BUILD_LOG_INT       := $(QEMU_BUILD)/int_helper_build.log
BUILD_LOG_USER_EXEC  := $(QEMU_BUILD)/user_exec_build.log

capture-command-fpu: $(QEMU_BUILD)/Makefile
	@echo "Building $(PREPROCESSED_OBJ_FPU) with V=1, logging to $(BUILD_LOG_FPU)"
	@cd $(QEMU_BUILD) && \
		( make V=1 ./$(PREPROCESSED_OBJ_FPU) 2>&1 || true ) | tee $(BUILD_LOG_FPU)

capture-command-tcg-runtime: $(QEMU_BUILD)/Makefile
	@echo "Building $(PREPROCESSED_OBJ_TCG_RT) with V=1, logging to $(BUILD_LOG_TCG_RT)"
	@cd $(QEMU_BUILD) && \
		( make V=1 ./$(PREPROCESSED_OBJ_TCG_RT) 2>&1 || true ) | tee $(BUILD_LOG_TCG_RT)

capture-command-cc-helper: $(QEMU_BUILD)/Makefile
	@echo "Building $(PREPROCESSED_OBJ_CC_HELPER) with V=1, logging to $(BUILD_LOG_CC)"
	@cd $(QEMU_BUILD) && \
		( make V=1 ./$(PREPROCESSED_OBJ_CC_HELPER) 2>&1 || true ) | tee $(BUILD_LOG_CC)

capture-command-int-helper: $(QEMU_BUILD)/Makefile
	@echo "Building $(PREPROCESSED_OBJ_INT_HELPER) with V=1, logging to $(BUILD_LOG_INT)"
	@cd $(QEMU_BUILD) && \
		( make V=1 ./$(PREPROCESSED_OBJ_INT_HELPER) 2>&1 || true ) | tee $(BUILD_LOG_INT)

capture-command-user-exec: $(QEMU_BUILD)/Makefile
	@echo "Building $(PREPROCESSED_OBJ_USER_EXEC) with V=1, logging to $(BUILD_LOG_USER_EXEC)"
	@cd $(QEMU_BUILD) && \
		( make V=1 ./$(PREPROCESSED_OBJ_USER_EXEC) 2>&1 || true ) | tee $(BUILD_LOG_USER_EXEC)

# --- 5. transform the captured command into a clean -E preprocessing command
#
# The original build line ends with something like:
#     -o PATH/foo.c.o -c PATH/foo.c
# (possibly with a leading "[NN/NN]" ninja progress prefix).
#
# We want a *pure* preprocessor invocation:
#     -o PATH/foo.c.o.E -E PATH/foo.c
#
# IMPORTANT: -E and -c are mutually exclusive. clang errors out with
#   "argument unused during compilation: '-c'"
# when both are present. So we must end up with exactly one "-E" and
# NO "-c". The rewrite is intentionally idempotent, so it also handles
# a log line that was already partially rewritten (e.g. "-o ...o.E -E -c").
#
# Three sed expressions, applied in order:
#   1.  -c           -> -E           (pristine case)
#   2.  -E -E        -> -E           (collapse the broken case)
#   3.  -o PATH/.c.o[.E] -> -o PATH/.c.o.E  (rename the output; the leading
#       space before "-o" ensures we only touch the real compile output, not
#       unrelated flags like -MQ / -MF whose values also end in .c.o)
#
# Then run the resulting command from the build directory.

# Base (private) script template. Instantiated per target by setting
# _PP_OBJ and _PP_LOG before calling eval.
define _PREPROCESS_SCRIPT
set -e; \
echo "Extracting clang command from $(_PP_LOG)"; \
raw=$$(grep -E '\bclang\b' "$(_PP_LOG)" | grep -E -- '-c[[:space:]]+\S+\.c(\s|$$)' | tail -n 1); \
if [ -z "$$raw" ]; then \
	echo "ERROR: no clang compile command found in $(_PP_LOG)"; \
	echo "----- last 40 lines of build log -----"; \
	tail -n 40 "$(_PP_LOG)"; \
	exit 1; \
fi; \
echo "Raw line from log:"; \
echo "$$raw"; \
cmd=$$(echo "$$raw" | sed -E 's#^[[:space:]]*\[[0-9]+/[0-9]+\][[:space:]]*##'); \
echo "Command (prefix stripped):"; \
echo "$$cmd"; \
echo "$$cmd" > /tmp/cmd_before.txt; \
modified=$$(echo "$$cmd" | sed -E \
	-e 's#(^| )-c( |$$)#\1-E\2#g' \
	-e 's#(^| )-E -E( |$$)#\1-E\2#g' \
	-e 's#( -o[[:space:]]+[^[:space:]]*)\.c\.o(\.E)?([[:space:]])#\1.c.o.E\3#g'); \
echo "Modified command:"; \
echo "$$modified"; \
if [ "$$cmd" = "$$modified" ]; then \
	echo "ERROR: -c -> -E rewrite did not match; command left unchanged."; \
	exit 1; \
fi; \
eval "$$modified"; \
if [ -f "$(_PP_OBJ).E" ]; then \
	echo "SUCCESS: preprocessed file -> $(QEMU_BUILD)/$(_PP_OBJ).E"; \
else \
	echo "ERROR: expected output $(_PP_OBJ).E was not produced."; \
	exit 1; \
fi
endef

# fpu_helper.c
preprocess-extract-fpu: capture-command-fpu prepare-fpu-helper
	@cd $(QEMU_BUILD) && \
		_PP_LOG='$(BUILD_LOG_FPU)' _PP_OBJ='$(PREPROCESSED_OBJ_FPU)' \
		QEMU_TOP='$(QEMU_TOP)' QEMU_BUILD='$(QEMU_BUILD)' \
		sh -c 'set -e; \
echo "Extracting clang command from $$_PP_LOG"; \
raw=$$(grep -E "\bclang\b" "$$_PP_LOG" | grep -E -- "-c[[:space:]]+\S+\.c(\s|$$)" | tail -n 1); \
[ -z "$$raw" ] && { echo "ERROR: no clang command found"; tail -n 40 "$$_PP_LOG"; exit 1; }; \
cmd=$$(echo "$$raw" | sed -E "s#^[[:space:]]*\[[0-9]+/[0-9]+\][[:space:]]*##"); \
echo "$$cmd" > /tmp/cmd_before.txt; \
modified=$$(echo "$$cmd" | sed -E \
  -e "s#(^| )-c( |$$)#\1-E\2#g" \
  -e "s#(^| )-E -E( |$$)#\1-E\2#g" \
  -e "s#( -o[[:space:]]+[^[:space:]]*)\.c\.o(\.E)?([[:space:]])#\1.c.o.E\3#g" \
  -e "s#(-Ilib(qemu-[^[:space:]]+|user)\.a\.p)([[:space:]])#\1\2 -I$$QEMU_TOP/accel/tcg #g"); \
echo "$$modified" > /tmp/cmd_after.txt; \
[ "$$cmd" = "$$modified" ] && { echo "ERROR: rewrite did not match"; exit 1; }; \
eval "$$modified"; \
[ -f "$$_PP_OBJ.E" ] && echo "SUCCESS: $$QEMU_BUILD/$$_PP_OBJ.E" || { echo "ERROR: .E not produced"; exit 1; }'

# tcg-runtime.c
preprocess-extract-tcg-runtime: capture-command-tcg-runtime
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_TCG_RT))
	$(eval _PP_LOG := $(BUILD_LOG_TCG_RT))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

# cc_helper.c
preprocess-extract-cc-helper: capture-command-cc-helper
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_CC_HELPER))
	$(eval _PP_LOG := $(BUILD_LOG_CC))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

# int_helper.c
preprocess-extract-int-helper: capture-command-int-helper
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_INT_HELPER))
	$(eval _PP_LOG := $(BUILD_LOG_INT))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

# user-exec.c
preprocess-extract-user-exec: capture-command-user-exec
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_USER_EXEC))
	$(eval _PP_LOG := $(BUILD_LOG_USER_EXEC))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

# Backward-compatible generic targets (default to fpu_helper.c)
$(BUILD_LOG): capture-command-fpu
capture-command: capture-command-fpu
preprocess-extract: preprocess-extract-fpu

# ============================================================================
# helper_templates: post-process every previously generated preprocessed file
#
# Pipeline (run in order, after one or more `qemu-preprocess*` runs):
#   1. ensure ANTLR jar is present (download if missing)
#   2. build the small Java extractor if its class is missing
#   3. for each preprocessed file already in collect_helper_templates/:
#        java Parse <file> > <file>.out 2> <file>.err
#        extract_helper.pl <file> <file>.out
#      (this creates a <file>.helper_templates/ folder per input)
#   4. copy everything out of every *.helper_templates/ folder into helper_templates/
#
# ANTLR is only needed to turn the preprocessed source into parseable form;
# the helper-template extraction itself is driven by extract_helper.pl.
# ============================================================================

HELPER_TMPL_PARSER := $(HELPER_TMPL_DIR)/parser
ANTLR_JAR        := $(HELPER_TMPL_PARSER)/antlr-4.9.3-complete.jar
ANTLR_PARSE_CLASS := $(HELPER_TMPL_PARSER)/LoadCPP.class
HACKER_RETADDR   := $(HELPER_TMPL_DIR)/hack_helper_retaddr.pl
HACKER_ATOMIC    := $(HELPER_TMPL_DIR)/hack_helper_atomic_exception_return.pl
EXTRACTOR        := $(HELPER_TMPL_DIR)/extract_helper.pl
HELPER_DEF       := tcg_ast.h
HELPER_TMPL_OUT  := helper_templates
PP_GLOB          := $(wildcard $(HELPER_TMPL_DIR)/*.o.E)
HT_DIRS          := $(patsubst %.o.E,%.o.E.helper_templates,$(PP_GLOB))

# Step 1: download ANTLR jar (idempotent)
$(ANTLR_JAR):
	@mkdir -p "$(HELPER_TMPL_PARSER)"
	@if [ -f "$(ANTLR_JAR)" ]; then \
		echo "ANTLR jar already present: $(ANTLR_JAR)"; \
	else \
		echo "Downloading ANTLR complete jar ..."; \
		curl -fSL -o "$(ANTLR_JAR)" \
			https://www.antlr.org/download/antlr-4.9.3-complete.jar \
			&& echo "Downloaded $(ANTLR_JAR) ($$(wc -c < $(ANTLR_JAR)) bytes)"; \
	fi

# Step 2: build the Java extractor (LoadCPP.class) if missing
$(ANTLR_PARSE_CLASS): $(ANTLR_JAR)
	@echo "Building Java extractor ($(ANTLR_PARSE_CLASS)) from *.g4 ..."
	@cd "$(HELPER_TMPL_PARSER)" && \
		java -jar "../../$(ANTLR_JAR)" *.g4 && \
		javac -cp ".:../../$(ANTLR_JAR)" *.java && \
		echo "Java extractor built."

# Step 3 + 4: process every preprocessed file, then merge folders into helper_templates/
# Driven by the shell: per-file java parse + extract_helper.pl, then copy-up.
templates: $(ANTLR_PARSE_CLASS) $(HELPER_TMPL_OUT)
	@if [ -z "$(PP_GLOB)" ]; then \
		echo "WARNING: no preprocessed files found under $(HELPER_TMPL_DIR)/"; \
		echo "Run a qemu-preprocess* target first to generate .E files."; \
	else \
		echo "Processing $(words $(PP_GLOB)) preprocessed file(s):"; \
		for pp in $(PP_GLOB); do \
			out="$${pp}.out"; \
			err="$${pp}.err"; \
			echo "  - pre-parse: $$pp"; \
			perl "$(HACKER_RETADDR)" "$$pp"; \
			java -cp "$(HELPER_TMPL_PARSER):$(ANTLR_JAR)" LoadCPP "$$pp" > "$$out" 2> "$$err"; \
			echo "  - parse: $$pp"; \
			perl "$(HACKER_ATOMIC)" "$$pp" "$$out" 2>> "$$err"; \
			java -cp "$(HELPER_TMPL_PARSER):$(ANTLR_JAR)" LoadCPP "$$pp" > "$$out" 2>> "$$err"; \
			echo "  - extract: $$pp"; \
			perl "$(EXTRACTOR)" "$(HELPER_DEF)" "$$pp" "$$out" >> extract.log 2>&1; \
		done; \
		echo "Copying all *.helper_templates/ folders into $(HELPER_TMPL_OUT)/ ..."; \
		rm -rf "$(HELPER_TMPL_OUT)"; mkdir -p "$(HELPER_TMPL_OUT)"; \
		for d in $(HT_DIRS); do \
			[ -d "$$d" ] || continue; \
			for f in "$$d"/* "$$d"/.[!.]* "$$d"/..?*; do \
				[ -e "$$f" ] || continue; \
				cp -f "$$f" "$(HELPER_TMPL_OUT)/" 2>/dev/null || true; \
			done; \
		done; \
		cp -f jmp_ind_callback.c $(HELPER_TMPL_OUT)/; \
		cp -f qemu_cpu_sizes.h $(HELPER_TMPL_OUT)/; \
		echo "Done. helper_templates ready in $(HELPER_TMPL_OUT)/."; \
	fi

$(HELPER_TMPL_OUT):
	@mkdir -p "$(HELPER_TMPL_OUT)"

# ============================================================================
# Clean: undo ALL previous changes to QEMU source + remove intermediate files
# ============================================================================
clean: clean-qemu-source clean-local

# Remove everything we added to the QEMU source tree.
# IMPORTANT: only remove the .inc files that *we* copied (COPIED_INCS), never
# QEMU's own .inc files that happen to live in the same directory.
# Restores fpu_helper.c.orig (dropping the prepend and ALL appended blocks:
# crypto/aes.c and crypto/clmul.c) and removes the marker.
clean-qemu-source:
	@if [ -n "$(QEMU_TOP)" ] && [ -d "$(QEMU_TOP)" ]; then \
		echo "Undoing QEMU source modifications in $(QEMU_TOP) ..."; \
		rm -f $(call COPIED_INCS); \
		rm -f $(SOFTFLOAT_MARKER); \
		if [ -f "$(QEMU_FPU_HELPER).orig" ]; then \
			echo "Restoring original $(QEMU_FPU_HELPER)"; \
			mv -f $(QEMU_FPU_HELPER).orig $(QEMU_FPU_HELPER); \
		fi; \
		rm -rf $(QEMU_BUILD); \
		echo "QEMU source restored and build directory removed."; \
	else \
		echo "QEMU_TOP not set or not a directory; skipping QEMU cleanup."; \
	fi

# Remove local build artifacts (original Makefile clean).
# *.d are the auto-generated header dependency files; the ones under .san/
# and .cov/ disappear with those directories on the previous line.
clean-local:
	rm -f *.o parser.tab.* lexer.yy.* tcg_mapper tcg_printer helper_lookup.c tests/expand_tcg_ir/*.out collect_helper_templates/*.E collect_helper_templates/*.E.out collect_helper_templates/*.E.err
	rm -rf collect_helper_templates/*.o.E.helper_templates
	rm -rf tests/translate_to_llvm_ir/out
	rm -rf tests/translate_then_gen_asm_snippet/out
	rm -rf tests/helper/out
	rm -rf tests/misc/out
	rm -rf .san .cov coverage
	rm -f *.gcda *.gcno *.gcov *.d
	rm -f tests/expand_tcg_ir/*.err tests/expand_tcg_ir/*.exp.tmp
	rm -f tests/translate_to_llvm_ir/*.ll.tmp
	rm -f qemu_cpu_sizes.h
	# Leftovers from the old separate compile-and-run probe (harmless if absent).
	rm -f qemu_cpu_sizes.distance* qemu_cpu_sizes.h.distance.tmp

clean-template:
	rm -f helper_templates/*

# Alias preserved from original Makefile
clean-all: clean clean-template

# ============================================================================
# Testing infrastructure
#
# Five suites:
#   1. tests/expand_tcg_ir        -> tcg_printer, compared against .exp
#   2. tests/translate_to_llvm_ir -> tcg_mapper + llvm_annotate.py, compared
#      against a *host-arch specific* golden .ll file
#   3. tests/translate_then_gen_asm_snippet
#                                 -> tcg_mapper + opt + llc, compared against a
#                                    *host-arch specific* golden .s file
#   4. tests/helper               -> full AOT pipeline + qemu-x86_64, final
#                                    register dump compared against .exp
#   5. tests/misc                 -> same AOT pipeline with counters enabled,
#                                    qemu-x86_64 stdout compared against .exp
#
# The suites normally run the plain binaries.  The *-san targets re-run them
# against sanitizer-instrumented copies (see the "sanitizers" section below);
# that is the supported way to hunt memory bugs on this tree.
# ============================================================================

# ----------------------------------------------------------------------------
# Suite 1: tests/expand_tcg_ir (tcg_printer vs .exp)
# ----------------------------------------------------------------------------
TEST_DIR := tests/expand_tcg_ir
TIR_FILES := $(wildcard $(TEST_DIR)/*.tir)

ifeq ($(TCG_PRINTER),)
	TCG_PRINTER := ./tcg_printer
endif

# stderr routing for suite 1.
#   native    -> merged into stdout (historic behaviour; some .exp files may
#                legitimately contain diagnostics)
#   sanitized -> kept apart, otherwise an ASan/MSan report would end up inside
#                the very file that gets diffed against the golden .exp
ifeq ($(EXPAND_STDERR),separate)
EXPAND_ERRDEV = 2>"$$errlog"
else
EXPAND_ERRDEV = 2>&1
endif

# Optional subset filter, same idea as suite 2: make test-expand-tcg-ir ONLY=call
ifeq ($(ONLY),)
EXPAND_TIR_CASES := $(TIR_FILES)
else
EXPAND_TIR_CASES := $(foreach f,$(TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

# Run tcg_printer over every .tir file and diff against .exp.
# With REPEAT=N each case runs N times and runs 2..N are cross-checked against
# run 1 - that is what catches a memory bug whose effect only shows up
# "sometimes".
test-expand-tcg-ir: $(TCG_PRINTER)
	@rc=0; pass=0; fail=0; skip=0; unstable=0; \
	runs=$(REPEAT); \
	case "$$runs" in ''|*[!0-9]*) runs=1 ;; esac; \
	[ "$$runs" -ge 1 ] || runs=1; \
	for tir in $(EXPAND_TIR_CASES); do \
	dir=$${tir%/*}; \
	base=$${tir##*/}; \
	[ "$$dir" = "$$tir" ] && dir=""; \
	exp="$${tir%.tir}.exp"; \
	out="$${tir%.tir}.out"; \
	out1="$${tir%.tir}.run1.out"; \
	errlog="$${tir%.tir}.err"; \
	extra=""; \
	fline=$$(head -n 1 "$$tir"); \
	case "$$fline" in \
	';'*) extra=$${fline#';'} ;; \
	esac; \
	i=1; \
	while [ $$i -le $$runs ]; do \
	echo "==> $$tir $$extra (run $$i/$$runs)"; \
	st=0; $(TCG_PRINTER) $$extra "$$tir" > "$$out" $(EXPAND_ERRDEV) || st=$$?; \
	if [ "$$st" -eq $(SAN_ERROR_EXIT) ]; then \
	echo "SANITIZER FAIL: $$tir - see $$errlog"; \
	tail -n 25 "$$errlog" 2>/dev/null; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if [ "$$st" -ne 0 ]; then \
	echo "NOTE: $$tir - tcg_printer exited $$st"; \
	fi; \
	[ $$i -eq 1 ] && cp -f "$$out" "$$out1"; \
	if [ ! -f "$$exp" ]; then \
	echo "WARNING: no .exp for $$tir (wrote .out only)"; \
	skip=$$((skip+1)); break; \
	fi; \
	if diff -u "$$exp" "$$out"; then \
	[ $$i -eq 1 ] && pass=$$((pass+1)); \
	echo "PASS: $$tir"; \
	else \
	echo "FAIL: $$tir (see diff above)"; \
	if [ "$(EXPAND_STDERR)" = separate ]; then \
	echo "       NB: this run split stderr into $$errlog."; \
	echo "       If the .exp was recorded with stderr merged, regenerate it"; \
	echo "       or re-run with EXPAND_STDERR=merge."; \
	fi; \
	fail=$$((fail+1)); rc=1; \
	fi; \
	if [ $$i -gt 1 ] && ! diff -q "$$out1" "$$out" > /dev/null; then \
	echo "UNSTABLE: $$tir - run $$i differs from run 1 ($$out1 vs $$out)"; \
	diff -u "$$out1" "$$out" | head -n 40; \
	unstable=$$((unstable+1)); rc=1; \
	fi; \
	i=$$((i+1)); \
	done; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "expand_tcg_ir: $$pass passed, $$fail failed, $$unstable unstable, $$skip without .exp (REPEAT=$$runs; fail/unstable counted per run)"; \
	exit $$rc

# (Re)generate the .exp goldens for suite 1.  Counterpart of
# test-llvm-ir-update:
#
#   make test-expand-tcg-ir-update                 # all cases
#   make test-expand-tcg-ir-update ONLY=call       # only names containing "call"
#
# Notes:
#   * The per-case extra flags are read from the first line of the .tir when it
#     starts with ';' - exactly like the run does - so the golden is produced
#     from the very same command line that will later be diffed against it.
#   * stderr is ALWAYS merged here (2>&1).  That matches the native run, which
#     is what the committed .exp files are recorded from.  (The sanitizer run
#     deliberately splits stderr and therefore cannot share these goldens; see
#     the note in the sanitizers section.)
#   * Output goes to a temp file and is only moved into place on success: a
#     plain "> $$exp" would truncate the existing golden the moment the shell
#     sets up the redirect, so a failing printer would destroy it.  A case that
#     fails leaves its .exp byte-for-byte intact and makes the target exit
#     non-zero, so a broken build can never silently re-record garbage.
test-expand-tcg-ir-update: $(TCG_PRINTER)
	@rc=0; updated=0; failed=0; \
	for tir in $(EXPAND_TIR_CASES); do \
	exp="$${tir%.tir}.exp"; \
	tmp="$${tir%.tir}.exp.tmp"; \
	extra=""; \
	fline=$$(head -n 1 "$$tir"); \
	case "$$fline" in \
	';'*) extra=$${fline#';'} ;; \
	esac; \
	echo "==> $$tir $$extra"; \
	if $(TCG_PRINTER) $$extra "$$tir" > "$$tmp" 2>&1; then \
		mv -f "$$tmp" "$$exp"; \
		echo "UPDATE: $$exp"; \
		updated=$$((updated+1)); \
	else \
		rm -f "$$tmp"; \
		echo "ERROR: tcg_printer failed for $$tir (golden left untouched)"; \
		failed=$$((failed+1)); rc=1; \
	fi; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "expand_tcg_ir update: $$updated updated, $$failed failed"; \
	exit $$rc

# ----------------------------------------------------------------------------
# Suite 2: tests/translate_to_llvm_ir
#
# Every case is a <name>.tir file.  The pipeline is:
#
#     ./tcg_mapper -d tests/translate_to_llvm_ir/<name>.tir   >  <name>.ll
#     ./llvm_annotate.py -o <name>.annotate.ll  <name>.ll
#
# and the annotated IR is diffed against the golden file
#
#     tests/translate_to_llvm_ir/<name>.tir.$(TEST_ARCH).ll
#     e.g.  load_store_stack.tir.aarch64.ll   on an aarch64 host
#           load_store_stack.tir.riscv64.ll   on a riscv64  host
#
# The generated IR is host dependent (pointer size, host triplet, host
# registers, ...), so each native machine keeps its own golden copy.  The arch
# suffix defaults to the native architecture reported by `uname -m` and can be
# overridden on the command line, e.g. to re-check a golden set belonging to
# another machine.
#
# Handy invocations:
#   make test                              # all four suites
#   make test-llvm-ir                      # only the LLVM-IR suite
#   make test-llvm-ir ONLY=load_store      # subset (substring of case name)
#   make test-llvm-ir TEST_ARCH=riscv64    # compare against another arch's copy
#   make test-llvm-ir-update               # (re)create goldens for THIS host
#   make test-llvm-ir-update ONLY=load_store
#   make test-llvm-ir LL_FILTER=           # compare byte-for-byte, no filtering
#   (suite 3 has the same shape: make test-asm / test-asm-update)
#   make test-expand-tcg-ir-update         # (re)create the .exp goldens
#   make test-expand-tcg-ir-update ONLY=call
#   make test REPEAT=5                     # each case 5x, catch flaky output
#
#   make test-san                          # same, under the sanitizer
#   make test-san SAN=msan REPEAT=3
#
# Compiler provenance (the !llvm.ident / "clang version ..." string) is
# neutralised before comparing, so rebuilding LLVM from a new commit does not
# turn every case red.  See LL_FILTER below.  Set LL_FILTER= to compare raw.

# Artifacts (kept for inspection, cleaned by `make clean`):
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.ll
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.annotate.ll       <- raw
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.annotate.norm.ll  <- compared
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.golden.norm.ll    <- golden, filtered
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.run1.norm.ll
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.diff
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.mapper.err        <- sanitizer report
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.annotate.err
# ----------------------------------------------------------------------------

# Host architecture used to pick the golden file.  Normalise the usual
# aliases so that `arm64` (macOS) and `amd64` also land on a sensible suffix.
# Override with:  make test-llvm-ir TEST_ARCH=riscv64
ifeq ($(TEST_ARCH),)
TEST_ARCH := $(ARCH_HOST)
ifeq ($(TEST_ARCH),arm64)
TEST_ARCH := aarch64
endif
ifeq ($(TEST_ARCH),amd64)
TEST_ARCH := x86_64
endif
endif

LLVM_TIR_DIR    := tests/translate_to_llvm_ir
LLVM_TIR_FILES  := $(sort $(wildcard $(LLVM_TIR_DIR)/*.tir))
LLVM_TIR_OUTDIR := $(LLVM_TIR_DIR)/out/$(TEST_ARCH)

LLVM_ANNOTATE ?= ./scripts/llvm_annotate.py
PYTHON        ?= python3
MAPPER_FLAGS  ?= -d

# --- compiler-version normalisation -------------------------------------------
# The generated IR carries the compiler provenance that produced it:
#
#     !llvm.ident = !{!0}
#     !0 = !{!"clang version 21.0.0git (git@github.com:orcguru/llvm-project.git 11cd5d69de21c1a9991d6bdbc023e178d24ac98f)"}
#
# Rebuilding the same LLVM from a different commit changes that string (the
# trailing git hash) even though nothing about the translation changed, so
# every golden in this folder would "fail" for a reason that has nothing to do
# with the test.  LL_FILTER rewrites those strings to a fixed placeholder
# before the comparison happens.
#
# It is applied to BOTH sides of the diff, so:
#   * goldens recorded before this existed (with a real version string) still
#     compare fine, and
#   * goldens recorded after it exist (already neutralised) also compare fine.
#
# The default only touches metadata strings that look like a compiler version.
# Override to widen/narrow it, or set it empty to compare byte-for-byte:
#   make test-llvm-ir LL_FILTER=
#   make test-llvm-ir LL_FILTER='sed -E "s/!\"[^\"]*[Vv]ersion [^\"]*\"/!\"<COMPILER_VERSION>\"/g"'
# The command takes one argument (the file) and writes to stdout.
LL_FILTER ?= sed -E 's/!"[^"]*[Vv]ersion [^"]*"/!"<COMPILER_VERSION>"/g'

# `cat` when no filter is requested, so the recipes below stay branch-free.
ifeq ($(strip $(LL_FILTER)),)
LL_NORMALIZE := cat
else
LL_NORMALIZE := $(LL_FILTER)
endif

ifeq ($(TCG_MAPPER),)
	TCG_MAPPER := ./tcg_mapper
endif

# Optional subset filter: make test-llvm-ir ONLY=load_store_stack
ifeq ($(ONLY),)
LLVM_TIR_CASES := $(LLVM_TIR_FILES)
else
LLVM_TIR_CASES := $(foreach f,$(LLVM_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

# How many times each case is executed (run 2..N are diffed against run 1).
REPEAT ?= 1

# Run every translate_to_llvm_ir case and diff against the per-arch golden.
test-llvm-ir: $(TCG_MAPPER)
	@mkdir -p "$(LLVM_TIR_OUTDIR)"
	@if [ -z "$(LLVM_TIR_CASES)" ]; then \
	echo "No .tir case found under $(LLVM_TIR_DIR)/"; \
	exit 0; \
	fi
	@echo "==================================================================="
	@echo "translate_to_llvm_ir: $(words $(LLVM_TIR_CASES)) case(s), TEST_ARCH=$(TEST_ARCH)"
	@echo "golden file pattern : <name>.tir.$(TEST_ARCH).ll"
	@echo "normalisation       : $(if $(strip $(LL_FILTER)),compiler version strings neutralised,off - byte-for-byte compare)"
	@echo "==================================================================="
	@rc=0; pass=0; fail=0; skip=0; unstable=0; \
	runs=$(REPEAT); \
	case "$$runs" in ''|*[!0-9]*) runs=1 ;; esac; \
	[ "$$runs" -ge 1 ] || runs=1; \
	for tir in $(LLVM_TIR_CASES); do \
	name=$$(basename "$$tir" .tir); \
	ll="$(LLVM_TIR_OUTDIR)/$$name.ll"; \
	ann="$(LLVM_TIR_OUTDIR)/$$name.annotate.ll"; \
	annn="$(LLVM_TIR_OUTDIR)/$$name.annotate.norm.ll"; \
	ann1="$(LLVM_TIR_OUTDIR)/$$name.run1.norm.ll"; \
	expn="$(LLVM_TIR_OUTDIR)/$$name.golden.norm.ll"; \
	diffout="$(LLVM_TIR_OUTDIR)/$$name.diff"; \
	errlog="$(LLVM_TIR_OUTDIR)/$$name.mapper.err"; \
	exp="$${tir}.$(TEST_ARCH).ll"; \
	if [ ! -f "$$exp" ] && [ -f "$${tir}.ll" ]; then \
	exp="$${tir}.ll"; \
	fi; \
	i=1; \
	while [ $$i -le $$runs ]; do \
	echo "==> $$tir (run $$i/$$runs)"; \
	st=0; $(TCG_MAPPER) $(MAPPER_FLAGS) "$$tir" > "$$ll" 2> "$$errlog" || st=$$?; \
	if [ "$$st" -eq $(SAN_ERROR_EXIT) ]; then \
	echo "SANITIZER FAIL: $$tir - see $$errlog"; \
	tail -n 25 "$$errlog"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if [ "$$st" -ne 0 ]; then \
	echo "FAIL: $$tir (tcg_mapper exit $$st - see $$errlog)"; \
	tail -n 20 "$$errlog"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if ! $(PYTHON) $(LLVM_ANNOTATE) -o "$$ann" "$$ll" 2> "$(LLVM_TIR_OUTDIR)/$$name.annotate.err"; then \
	echo "FAIL: $$tir (llvm_annotate.py failed - see $(LLVM_TIR_OUTDIR)/$$name.annotate.err)"; \
	tail -n 20 "$(LLVM_TIR_OUTDIR)/$$name.annotate.err"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if [ ! -s "$$ann" ]; then \
	echo "FAIL: $$tir ($$ann was not produced by llvm_annotate.py)"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if ! $(LL_NORMALIZE) "$$ann" > "$$annn"; then \
	echo "FAIL: $$tir (LL_FILTER failed - check the LL_FILTER definition)"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	[ $$i -eq 1 ] && cp -f "$$annn" "$$ann1"; \
	if [ ! -f "$$exp" ]; then \
	echo "SKIP: $$tir (no golden $${tir}.$(TEST_ARCH).ll - wrote $$ann)"; \
	skip=$$((skip+1)); break; \
	fi; \
	if ! $(LL_NORMALIZE) "$$exp" > "$$expn"; then \
	echo "FAIL: $$tir (LL_FILTER failed on the golden - check LL_FILTER)"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if diff -u "$$expn" "$$annn" > "$$diffout"; then \
	[ $$i -eq 1 ] && pass=$$((pass+1)); \
	echo "PASS: $$tir"; \
	else \
	echo "FAIL: $$tir (diff vs $$exp)"; \
	echo "       (compiler version strings neutralised on both sides; see $$expn)"; \
	cat "$$diffout"; \
	fail=$$((fail+1)); rc=1; \
	fi; \
	if [ $$i -gt 1 ] && ! diff -q "$$ann1" "$$annn" > /dev/null; then \
	echo "UNSTABLE: $$tir - run $$i differs from run 1 ($$ann1 vs $$annn)"; \
	diff -u "$$ann1" "$$annn" | head -n 40; \
	unstable=$$((unstable+1)); rc=1; \
	fi; \
	i=$$((i+1)); \
	done; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "translate_to_llvm_ir [$(TEST_ARCH)]: $$pass passed, $$fail failed, $$unstable unstable, $$skip skipped (REPEAT=$$runs; fail/unstable counted per run)"; \
	if [ "$$skip" -gt 0 ]; then \
	echo "hint: run 'make test-llvm-ir-update' to create the missing goldens"; \
	fi; \
	exit $$rc

# (Re)generate the golden files for the *current* host architecture.
# Run this on each native machine once, then commit
# <name>.tir.<arch>.ll next to the .tir file.
#
# The golden is stored AFTER $(LL_NORMALIZE) has run, i.e. with the compiler
# version string already neutralised.  That is what stops the whole folder from
# churning on every compiler rebuild.  The comparison applies the same filter to
# the golden again, which is a no-op on an already-neutralised file - so goldens
# recorded before this filter existed keep working unchanged.
#
# Written via a temp file so a failing pipeline can never truncate a golden.
test-llvm-ir-update: $(TCG_MAPPER)
	@mkdir -p "$(LLVM_TIR_OUTDIR)"
	@rc=0; updated=0; failed=0; \
	for tir in $(LLVM_TIR_CASES); do \
	name=$$(basename "$$tir" .tir); \
	ll="$(LLVM_TIR_OUTDIR)/$$name.ll"; \
	ann="$(LLVM_TIR_OUTDIR)/$$name.annotate.ll"; \
	annn="$(LLVM_TIR_OUTDIR)/$$name.annotate.norm.ll"; \
	gold="$${tir}.$(TEST_ARCH).ll"; \
	tmp="$${gold}.tmp"; \
	echo "==> $$tir"; \
	if $(TCG_MAPPER) $(MAPPER_FLAGS) "$$tir" > "$$ll" && \
	   $(PYTHON) $(LLVM_ANNOTATE) -o "$$ann" "$$ll" && \
	   $(LL_NORMALIZE) "$$ann" > "$$tmp"; then \
	mv -f "$$tmp" "$$gold"; \
	echo "UPDATE: $$gold"; \
	updated=$$((updated+1)); \
	else \
	rm -f "$$tmp"; \
	echo "ERROR: pipeline failed for $$tir (golden left untouched)"; \
	failed=$$((failed+1)); rc=1; \
	fi; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "translate_to_llvm_ir update: $$updated updated, $$failed failed"; \
	exit $$rc

# ----------------------------------------------------------------------------
# Suite 3: tests/translate_then_gen_asm_snippet
#
# Every case is a <name>.tir file.  The pipeline is the full "translate then
# let LLVM emit machine code" path:
#
#     ./tcg_mapper -d <name>.tir                       >  <name>.ll
#     $(OPT)  -O2 <name>.ll                            -o <name>.ll.bc
#     $(LLC)  -O2 <name>.ll.bc -filetype=asm           -o <name>.s
#
# and the resulting assembly is diffed against the golden file
#
#     tests/translate_then_gen_asm_snippet/<name>.tir.$(TEST_ARCH).s
#     e.g.  example.tir.aarch64.s   on an aarch64 host
#           example.tir.riscv64.s   on a riscv64  host
#
# Per-arch goldens are mandatory here (not just convenient): llc defaults to
# the *host* target triple, so aarch64 and riscv64 produce genuinely different
# instructions, and the object/register names also differ.  Same fallback as
# suite 2: if <name>.tir.$(TEST_ARCH).s is missing, <name>.tir.s is used.
#
# Handy invocations:
#   make test-asm                          # this suite only
#   make test-asm ONLY=example             # subset (substring of case name)
#   make test-asm TEST_ARCH=riscv64        # compare against another arch's copy
#   make test-asm-update                   # (re)create goldens for THIS host
#   make test-asm-update ONLY=example
#   make test-asm REPEAT=3                 # catch non-deterministic output
#   make test-asm-san                      # same, with an instrumented mapper
#
# Per-case llc flags (see "Things worth knowing" below):
#   divs2_i64, divu2_i64, divs2_i64_sext run llc with --qemu-aot-env-reg=aot;
#   override with e.g.  make test-asm LLC_EXTRA_divs2_i64=
#
# Things worth knowing before you commit goldens:
#   * Assembly output is tied to the exact LLVM build in $(LLVM_PATH).  Bump
#     LLVM and every .tir.<arch>.s needs regenerating - that is expected, not a
#     regression.
#   * llc defaults to the host triple and to that target's default CPU.  If you
#     want a fixed target regardless of the machine, add it to LLC_FLAGS,
#     e.g.  make test-asm LLC_FLAGS="-O2 -filetype=asm -mtriple=aarch64-linux-gnu"
#   * Some cases need extra llc flags.  They are declared as
#     LLC_EXTRA_<case> = <flags> (see below) and are applied by BOTH test-asm
#     and test-asm-update, so a recorded golden always matches the command that
#     will later be compared against it.  Changing a case's flags means
#     re-recording that case's golden.
#   * llc may emit a `.file "<path>"` directive naming the intermediate .bc.
#     That path contains out/$(TEST_ARCH)/, i.e. it is already arch-scoped, so
#     per-arch goldens compare cleanly.  If you would rather not have build
#     paths in the goldens at all, set ASM_FILTER to a command that strips them;
#     it is applied to both the update and the compare path.  Default: off.
#
# Artifacts (kept for inspection, cleaned by `make clean`):
#   tests/translate_then_gen_asm_snippet/out/$(TEST_ARCH)/<name>.ll
#   tests/translate_then_gen_asm_snippet/out/$(TEST_ARCH)/<name>.ll.bc
#   tests/translate_then_gen_asm_snippet/out/$(TEST_ARCH)/<name>.s   <- compared
#   tests/translate_then_gen_asm_snippet/out/$(TEST_ARCH)/<name>.run1.s
#   tests/translate_then_gen_asm_snippet/out/$(TEST_ARCH)/<name>.diff
#   tests/translate_then_gen_asm_snippet/out/$(TEST_ARCH)/<name>.{mapper,opt,llc}.err
# ----------------------------------------------------------------------------

ASM_TIR_DIR    := tests/translate_then_gen_asm_snippet
ASM_TIR_FILES  := $(sort $(wildcard $(ASM_TIR_DIR)/*.tir))
ASM_TIR_OUTDIR := $(ASM_TIR_DIR)/out/$(TEST_ARCH)

# LLVM tools.  They live next to llvm-config, so they follow LLVM_PATH (which
# already switches between the aarch64 and riscv64 LLVM installs).
OPT ?= $(LLVM_PATH)/bin/opt
LLC ?= $(LLVM_PATH)/bin/llc

OPT_FLAGS  ?= -O2
LLC_FLAGS  ?= -O2 -filetype=asm --verify-machineinstrs -riscv-v-vector-bits-min=128 -riscv-v-vector-bits-max=256

# Optional normalisation applied to the .s before comparing / recording.
# Empty by default.  Example:
#   make test-asm ASM_FILTER='sed -E "/^\s*\.file\s+\"/d"'
ASM_FILTER ?=

# --- per-case extra llc flags -------------------------------------------------
# A few cases need llc invoked with extra flags.  Declare one variable per case
# name (the .tir basename WITHOUT the .tir extension):
#
#     LLC_EXTRA_<case> = <flags>
#
# These three need the QEMU AOT environment register: without it llc does not
# know which register holds the AOT runtime environment, so the generated
# snippet is wrong for them.
LLC_EXTRA_divs2_i64      ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divu2_i64      ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divs2_i64_sext ?= --qemu-aot-env-reg=aot
LLC_EXTRA_call_default_wo_output ?= --qemu-aot-env-reg=aot
LLC_EXTRA_call_default_wi_output ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divs2_i32 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divs2_i32_sext ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divs2_i64 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divs2_i64_sext ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divs_i32 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divs_i64 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divu2_i32 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divu2_i32_zext ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divu2_i64 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divu2_i64_zext ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divu_i32 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_divu_i64 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_rems_i32 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_rems_i64 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_remu_i32 ?= --qemu-aot-env-reg=aot
LLC_EXTRA_remu_i64 ?= --qemu-aot-env-reg=aot

# Flags added to EVERY case.  Empty by default.
LLC_EXTRA_ALL ?=

# To add another case, just declare its variable above - no other edit is
# needed.  Override from the command line to experiment:
#   make test-asm LLC_EXTRA_divs2_i64=
#   make test-asm LLC_EXTRA_divs2_i64='--qemu-aot-env-reg=other'

# Case names (basename without .tir) of every discovered case.
ASM_CASE_NAMES := $(basename $(notdir $(ASM_TIR_FILES)))
# ...and of those, only the ones that actually declared extra flags.  This list
# is turned into the shell if-chain below that maps a name to its flags at run
# time (the name is only known then, so it cannot be a plain $(...) lookup).
ASM_LLC_EXTRA_CASES := $(foreach n,$(ASM_CASE_NAMES),$(if $(LLC_EXTRA_$(n)),$(n)))

# Shell snippet: sets extra_llc for the case named by $name.  Expanded into
# BOTH test-asm and test-asm-update, so recording and comparing can never drift
# apart.
#
# It is built as a chain of `if [ "$name" = ... ]` rather than a shell `case`
# on purpose: a `case` arm needs a literal `)` after the pattern, and inside
# $(foreach ...) make would treat that paren as the one closing the foreach
# (leaving the body as just $(n) and the flags empty).  The if-chain has no
# bare parens, so nothing is ambiguous.
define ASM_LLC_EXTRA_SH
extra_llc="$(LLC_EXTRA_ALL)"; \
$(foreach n,$(ASM_LLC_EXTRA_CASES),if [ "$$name" = "$(n)" ]; then extra_llc="$$extra_llc $(LLC_EXTRA_$(n))"; fi;)
endef

# Optional subset filter: make test-asm ONLY=example
ifeq ($(ONLY),)
ASM_TIR_CASES := $(ASM_TIR_FILES)
else
ASM_TIR_CASES := $(foreach f,$(ASM_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

# Run the mapper -> opt -> llc pipeline and diff the .s against the golden.
test-asm: $(TCG_MAPPER)
	@mkdir -p "$(ASM_TIR_OUTDIR)"
	@if [ -z "$(ASM_TIR_CASES)" ]; then \
	echo "No .tir case found under $(ASM_TIR_DIR)/"; \
	exit 0; \
	fi
	@echo "==================================================================="
	@echo "translate_then_gen_asm_snippet: $(words $(ASM_TIR_CASES)) case(s), TEST_ARCH=$(TEST_ARCH)"
	@echo "golden file pattern : <name>.tir.$(TEST_ARCH).s"
	@echo "tools               : $(OPT) | $(LLC)"
	@echo "==================================================================="
	@rc=0; pass=0; fail=0; skip=0; unstable=0; \
	runs=$(REPEAT); \
	case "$$runs" in ''|*[!0-9]*) runs=1 ;; esac; \
	[ "$$runs" -ge 1 ] || runs=1; \
	for tir in $(ASM_TIR_CASES); do \
	name=$$(basename "$$tir" .tir); \
	$(ASM_LLC_EXTRA_SH) \
	ll="$(ASM_TIR_OUTDIR)/$$name.ll"; \
	bc="$(ASM_TIR_OUTDIR)/$$name.ll.bc"; \
	asm="$(ASM_TIR_OUTDIR)/$$name.s"; \
	asm1="$(ASM_TIR_OUTDIR)/$$name.run1.s"; \
	asmn="$(ASM_TIR_OUTDIR)/$$name.norm.s"; \
	diffout="$(ASM_TIR_OUTDIR)/$$name.diff"; \
	errlog="$(ASM_TIR_OUTDIR)/$$name.mapper.err"; \
	exp="$${tir}.$(TEST_ARCH).s"; \
	if [ ! -f "$$exp" ] && [ -f "$${tir}.s" ]; then \
	exp="$${tir}.s"; \
	fi; \
	i=1; \
	while [ $$i -le $$runs ]; do \
	echo "==> $$tir (run $$i/$$runs)"; \
	if [ -n "$$extra_llc" ]; then \
	echo "    llc extra flags: $$extra_llc"; \
	fi; \
	st=0; $(TCG_MAPPER) $(MAPPER_FLAGS) "$$tir" > "$$ll" 2> "$$errlog" || st=$$?; \
	if [ "$$st" -eq $(SAN_ERROR_EXIT) ]; then \
	echo "SANITIZER FAIL: $$tir - see $$errlog"; \
	tail -n 25 "$$errlog"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if [ "$$st" -ne 0 ]; then \
	echo "FAIL: $$tir (tcg_mapper exit $$st - see $$errlog)"; \
	tail -n 20 "$$errlog"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if ! $(OPT) $(OPT_FLAGS) "$$ll" -o "$$bc" 2> "$(ASM_TIR_OUTDIR)/$$name.opt.err"; then \
	echo "FAIL: $$tir (opt failed - see $(ASM_TIR_OUTDIR)/$$name.opt.err)"; \
	tail -n 20 "$(ASM_TIR_OUTDIR)/$$name.opt.err"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if ! $(LLC) $(LLC_FLAGS) $$extra_llc "$$bc" -o "$$asm" 2> "$(ASM_TIR_OUTDIR)/$$name.llc.err"; then \
	echo "FAIL: $$tir (llc failed - see $(ASM_TIR_OUTDIR)/$$name.llc.err)"; \
	tail -n 20 "$(ASM_TIR_OUTDIR)/$$name.llc.err"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	if [ ! -s "$$asm" ]; then \
	echo "FAIL: $$tir ($$asm was not produced by llc)"; \
	fail=$$((fail+1)); rc=1; break; \
	fi; \
	cmp="$$asm"; \
	if [ -n "$(strip $(ASM_FILTER))" ]; then \
	$(ASM_FILTER) "$$asm" > "$$asmn" || { \
	echo "FAIL: $$tir (ASM_FILTER failed)"; \
	fail=$$((fail+1)); rc=1; break; }; \
	cmp="$$asmn"; \
	fi; \
	[ $$i -eq 1 ] && cp -f "$$cmp" "$$asm1"; \
	if [ ! -f "$$exp" ]; then \
	echo "SKIP: $$tir (no golden $${tir}.$(TEST_ARCH).s - wrote $$asm)"; \
	skip=$$((skip+1)); break; \
	fi; \
	if diff -u "$$exp" "$$cmp" > "$$diffout"; then \
	[ $$i -eq 1 ] && pass=$$((pass+1)); \
	echo "PASS: $$tir"; \
	else \
	echo "FAIL: $$tir (diff vs $$exp)"; \
	cat "$$diffout"; \
	fail=$$((fail+1)); rc=1; \
	fi; \
	if [ $$i -gt 1 ] && ! diff -q "$$asm1" "$$cmp" > /dev/null; then \
	echo "UNSTABLE: $$tir - run $$i differs from run 1 ($$asm1 vs $$cmp)"; \
	diff -u "$$asm1" "$$cmp" | head -n 40; \
	unstable=$$((unstable+1)); rc=1; \
	fi; \
	i=$$((i+1)); \
	done; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "translate_then_gen_asm_snippet [$(TEST_ARCH)]: $$pass passed, $$fail failed, $$unstable unstable, $$skip skipped (REPEAT=$$runs; fail/unstable counted per run)"; \
	if [ "$$skip" -gt 0 ]; then \
	echo "hint: run 'make test-asm-update' to create the missing goldens"; \
	fi; \
	exit $$rc

# (Re)generate the .s goldens for the *current* host architecture.  Counterpart
# of test-llvm-ir-update / test-expand-tcg-ir-update.
#
#   make test-asm-update                   # all cases
#   make test-asm-update ONLY=example      # only names containing "example"
#
# Writes to a temp file and only moves it into place once the whole pipeline
# succeeded, so a failing case can never truncate the golden it was about to
# replace.  Failures are reported and make the target exit non-zero.
test-asm-update: $(TCG_MAPPER)
	@mkdir -p "$(ASM_TIR_OUTDIR)"
	@rc=0; updated=0; failed=0; \
	for tir in $(ASM_TIR_CASES); do \
	name=$$(basename "$$tir" .tir); \
	$(ASM_LLC_EXTRA_SH) \
	ll="$(ASM_TIR_OUTDIR)/$$name.ll"; \
	bc="$(ASM_TIR_OUTDIR)/$$name.ll.bc"; \
	asm="$(ASM_TIR_OUTDIR)/$$name.s"; \
	asmn="$(ASM_TIR_OUTDIR)/$$name.norm.s"; \
	gold="$${tir}.$(TEST_ARCH).s"; \
	tmp="$${gold}.tmp"; \
	echo "==> $$tir"; \
	if [ -n "$$extra_llc" ]; then \
	echo "    llc extra flags: $$extra_llc"; \
	fi; \
	if $(TCG_MAPPER) $(MAPPER_FLAGS) "$$tir" > "$$ll" 2> "$(ASM_TIR_OUTDIR)/$$name.mapper.err" && \
	   $(OPT) $(OPT_FLAGS) "$$ll" -o "$$bc" 2> "$(ASM_TIR_OUTDIR)/$$name.opt.err" && \
	   $(LLC) $(LLC_FLAGS) $$extra_llc "$$bc" -o "$$asm" 2> "$(ASM_TIR_OUTDIR)/$$name.llc.err"; then \
	if [ -n "$(strip $(ASM_FILTER))" ]; then \
	$(ASM_FILTER) "$$asm" > "$$tmp"; \
	else \
	cp -f "$$asm" "$$tmp"; \
	fi; \
	mv -f "$$tmp" "$$gold"; \
	echo "UPDATE: $$gold"; \
	updated=$$((updated+1)); \
	else \
	rm -f "$$tmp"; \
	echo "ERROR: pipeline failed for $$tir (golden left untouched)"; \
	failed=$$((failed+1)); rc=1; \
	fi; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "translate_then_gen_asm_snippet update: $$updated updated, $$failed failed"; \
	exit $$rc
# ----------------------------------------------------------------------------
# Suite 4: tests/helper  (end-to-end helper execution under qemu-x86_64)
#
# Every case is a <helper_name>.tir file plus a <helper_name>.exp file holding
# either the expected final CPU state, or (for exception scenarios) one or more
# expected QEMU stderr messages - or both.  The .exp results are stable over
# time, so unlike the other suites there is deliberately NO *-update target
# here.  See "stderr scenarios" below for the new .exp syntax.
#
# Per case, ITS OWN scratch directory is rebuilt from scratch and the full AOT
# pipeline is run (exactly the manual sequence, with <name> substituted):
#
#     rm -rf tests/helper/out/scratch/<name>
#     mkdir  tests/helper/out/scratch/<name>
#     cp     tests/helper/<name>.tir tests/helper/out/scratch/<name>/
#     ./tcg_mapper [--stress-exception=on] tests/helper/out/scratch/<name>/<name>.tir
#     ./scripts/native_link_obj.pl tests/helper/out/scratch/<name>
#     cp     tests/helper/example tests/helper/out/scratch/<name>
#     ./tools/elf_add_maps tests/helper/out/scratch/<name>/example.aot.pre \
#         -o tests/helper/out/scratch/<name>/example.aot
#     stdbuf -o 0 -e 0 \
#         qemu-x86_64 -d aot -D tests/helper/out/scratch/<name>/aot.log \
#         -plugin <qemu-x86_64 folder>/contrib/plugins/libdump_cpustate.so \
#         tests/helper/out/scratch/<name>/example
#
# The scratch directory is PER CASE, not one shared scratch/.  That is exactly
# what makes concurrency safe: each case owns its .tir, example, example.aot
# and aot.log.  The old single scratch/ directory was rm -rf'd by every case
# and was the only thing that prevented running them in parallel.
#
# The AOT image is built in two stages: native_link_obj.pl leaves
# example.aot.pre in scratch, then elf_add_maps reads that .pre file and writes
# example.aot (the -o argument).  Both architectures now use the SAME command;
# there is no longer any aarch64/riscv64-specific script in this suite.
#
# NOTES:
#   * tcg_mapper is invoked WITHOUT -d here (unlike suites 2 and 3); the
#     $(MAPPER_FLAGS) variable is deliberately NOT used by this suite.
#   * tcg_mapper is invoked with -c BY DEFAULT (HELPER_MAPPER_FLAGS ?= -c).
#     Override with HELPER_MAPPER_FLAGS= to drop it, or set any other flags.
#     There are NO per-case flags: the env-reg pattern set and the per-case
#     override machinery were removed as no longer needed.
#   * STRESS_EXCEPTION=1 (or =on/yes/true) appends --stress-exception=on to
#     EVERY case's tcg_mapper command, after HELPER_MAPPER_FLAGS.  It is off by
#     default.  See the variable block below.
#   * qemu-x86_64 now loads its own CPU-state dump plugin: -plugin
#     <qemu-x86_64 folder>/contrib/plugins/libdump_cpustate.so.  The folder is
#     derived from $(HELPER_QEMU), so overriding HELPER_QEMU=... picks the
#     plugin from that same QEMU tree.  Override HELPER_QEMU_PLUGIN= to point
#     elsewhere, or set it empty to disable -plugin entirely.  The .so is also
#     checked by the prerequisite scan.  See the variable block below.
#   * qemu-x86_64 is launched through `stdbuf -o 0 -e 0` so its stdout and
#     stderr are unbuffered.  When redirected to files glibc buffers stdio, and
#     a guest that dies abruptly (e.g. the SIGFPE exception scenarios) can take
#     unflushed messages with it - the STDERR:/qemu: expectations and the
#     <name>.qemu.err / .qemu.out captures would then miss them.  Set
#     HELPER_QEMU_STDBUF= to disable, or replace it with another wrapper.  If
#     stdbuf is not on PATH the case runs without it (with a note) instead of
#     failing.  See the variable block below.
#   * Cases EXPECTED TO FAIL (i.e. their .exp file has STDERR:/qemu: lines,
#     such as "qemu: uncaught target signal 8 ... - core dumped") can have the
#     OS send qemu-x86_64 a signal, which would otherwise drop a core file in
#     the working tree.  For exactly those cases the qemu command runs inside a
#     subshell with `ulimit -c 0`; the subshell is what makes this TEMPORARY -
#     the case recipe's own limit (and every other process) is left untouched.
#     The case list comes from the .exp files themselves (nerr from the .exp
#     parser for the recipe, and the stderr_cases scan for the banner).  Set
#     HELPER_DISABLE_CORE=0 to keep the system's core-dump setting everywhere.
#     See the variable block below.
#   * Cases run IN PARALLEL.  `test-helper` fans them out through a recursive
#     `make -j$(HELPER_JOBS)`, with one phony goal per .tir.  HELPER_JOBS
#     defaults to min(nproc, 8) because each case launches a full qemu-user
#     process; use HELPER_JOBS=1 for a serial debugging run.  An outer
#     `make -jN test-helper` is honoured too: its jobserver is reused instead
#     of forcing a second -j.  Each case captures its output in <name>.log and
#     writes a one-word verdict to <name>.status; the parent then prints the
#     logs in the usual sorted order, so parallel output never interleaves.
#   * qemu-x86_64 is a user-mode emulator: it returns the GUEST's exit status,
#     which is routinely non-zero for these harnesses.  The authoritative
#     success signal is whatever <name>.exp asks for - a register dump in
#     aot.log, a stderr message, or both - NOT the process status.  The exit
#     code is saved to <name>.qemu.exitcode for debugging; set
#     HELPER_QEMU_STRICT=1 if you want a non-zero status to fail the case.
#     (Exception scenarios need the default HELPER_QEMU_STRICT=0, since the
#     whole point is that qemu-user reports a guest signal / non-zero exit.)
#
# The register dump is the LAST line containing "FUNC=" (QEMU writes helper
# lookup tables and AOT load messages before it, and may append trailing
# diagnostics after it - so searching for the dump line is safer than an
# unconditional `tail -n 1`).  Each .exp line has the form
#
#     <REG>:$0x<hexvalue>          e.g. XMM3:$0xc787c686c585c484c383c282c181c080
#
# and the dump has
#
#     <REG>=<hexvalue>             e.g. XMM3=c383c282c181c080-c787c686c585c484
#
# IMPORTANT - vector width: the dump prints 128-bit registers as
# "<low 8 bytes>-<high 8 bytes>".  The .exp holds the value in the usual
# high-then-low order, so the checker REVERSES the two halves before comparing:
#
#     c383c282c181c080-c787c686c585c484
#         -> c787c686c585c484 c383c282c181c080
#         -> 0xc787c686c585c484c383c282c181c080   == the .exp value
#
# Comparison is done on normalised tokens: the optional "$"/"0x" prefix is
# stripped, hex is lowercased, leading zeros are dropped (so RAX=000...0
# matches an .exp of 0x0), and vector halves are swapped.  Both sides are
# written out as <REG>=<value> files and diff -u'd, so a mismatch shows a
# readable register-by-register diff rather than a wall of QEMU output.
#
# ----- stderr scenarios ------------------------------------------------------
# Some helpers deliberately trigger a guest exception.  For those there is no
# meaningful final register dump: the expected behaviour is a QEMU diagnostic
# printed on stderr, e.g.
#
#     qemu: uncaught target signal 8 (Floating point exception) - core dumped
#
# Put that message into <name>.exp using any of these directives (names are
# case-insensitive, leading/trailing whitespace around <text> is trimmed):
#
#     STDERR:<text>              literal substring; must appear in qemu output
#     STDERR_LITERAL:<text>      alias of STDERR
#     STDERR_CONTAINS:<text>     alias of STDERR
#     STDERR_REGEX:<ere>         POSIX extended regex; must match a line
#     STDERR_RE:<ere>            alias of STDERR_REGEX
#     qemu:<text>                bare QEMU message; shorthand for
#                                STDERR:qemu:<text> (the "qemu:" is KEPT)
#
# <text> is used verbatim: colons, parentheses, hyphens, spaces and case are
# preserved, and it is NOT passed through the hex/vector normaliser.  Matching
# is done against <name>.qemu.all, the concatenation of <name>.qemu.err and
# <name>.qemu.out (stderr is the primary source; stdout is included so a QEMU
# build that routes the diagnostic there still matches).  Literal matching uses
# grep -F, regex matching uses grep -E.  Several directives may be present and
# ALL must match; use STDERR_REGEX with '|' when a host emits one of several
# variants.
#
# A .exp may MIX register lines and STDERR lines - both halves are checked and
# both must pass.  When there are NO register lines, aot.log and its FUNC=
# dump line are NOT required (a crashing guest often never writes one) and the
# case passes as soon as every STDERR expectation matched.  A .exp containing
# neither kind of expectation is a FAIL rather than a vacuous pass.
#
# Example tests/helper/helper_div_by_zero.exp (either form works):
#
#     # divide-by-zero helper: expect SIGFPE from qemu-user
#     STDERR:qemu: uncaught target signal 8 (Floating point exception) - core dumped
#
#     qemu: uncaught target signal 8 (Floating point exception) - core dumped
#
# Mixed example: a register value AND a diagnostic must both be observed:
#
#     XMM3:$0xc787c686c585c484c383c282c181c080
#     STDERR:qemu: uncaught target signal 8 (Floating point exception) - core dumped

#
# This suite is architecture INDEPENDENT: aarch64 and riscv64 run the exact
# same commands.  TEST_ARCH is only printed for information (the other suites
# still use it to pick their goldens).
# Override any of the paths on the command line if your layout differs.
#
# Handy invocations:
#   make test-helper                       # this suite only
#   make test-helper ONLY=punpckhbw        # subset (substring of case name)
#   make test-helper TEST_ARCH=riscv64     # same steps, just for the record
#   make test-helper HELPER_QEMU=/path/to/qemu-x86_64
#                                                 # plugin taken from that folder
#   make test-helper HELPER_QEMU_PLUGIN=/path/to/libdump_cpustate.so
#   make test-helper HELPER_QEMU_PLUGIN=           # disable -plugin
#   make test-helper HELPER_QEMU_STDBUF=           # disable unbuffered stdio
#   make test-helper HELPER_DISABLE_CORE=0         # keep system core-dump limit
#   make test-helper HELPER_ELF_ADD_MAPS=/path/to/elf_add_maps
#   make test-helper HELPER_QEMU_STRICT=1  # fail on non-zero qemu exit code
#   make test-helper ONLY=helper_vpgather            # just one family
#   make test-helper HELPER_JOBS=4                  # cap concurrency
#   make test-helper HELPER_JOBS=1                  # serial (debugging)
#   make -j8 test-helper                           # outer jobserver also works
#   make test-helper STRESS_EXCEPTION=1            # add --stress-exception=on
#   make test-helper HELPER_MAPPER_FLAGS=           # drop the default -c
#   make test-helper HELPER_MAPPER_FLAGS='-c -v'    # add more mapper flags
#   make test STRESS_EXCEPTION=on                  # propagates through test-san
#                                                 # and coverage too
#   make test-helper ONLY=helper_div_by_zero       # a STDERR:-only scenario
#
# STRESS_EXCEPTION is an ordinary make variable, so it also applies when the
# suite is run through `make test-san` (sanitized mapper) or `make coverage` /
# `make cov-run` (coverage mapper) - no extra targets to keep in sync.
#
# Artifacts (kept for inspection, cleaned by `make clean`):
#   tests/helper/out/scratch/<name>/               <- that case's working dir
#   tests/helper/out/<name>.log                   <- captured output of the case
#   tests/helper/out/<name>.status                <- PASS / FAIL / SKIP verdict
#   tests/helper/out/<name>.aot.log              <- copy of that case's dump
#   tests/helper/out/<name>.{exp,act}.norm       <- normalised registers, diffed
#   tests/helper/out/<name>.diff
#   tests/helper/out/<name>.reg.exp              <- register lines extracted
#   tests/helper/out/<name>.stderr.{lit,re}      <- stderr expectations extracted
#   tests/helper/out/<name>.stderr.{exp,act}.norm
#   tests/helper/out/<name>.stderr.diff          <- stderr expectation diff
#   tests/helper/out/<name>.{mapper,link,maps,qemu}.{out,err}
#   tests/helper/out/<name>.qemu.all             <- qemu.err + qemu.out
#   tests/helper/out/<name>.qemu.exitcode     <- qemu's (guest) exit status
# ----------------------------------------------------------------------------

HELPER_DIR       := tests/helper
HELPER_TIR_FILES := $(sort $(wildcard $(HELPER_DIR)/*.tir))
HELPER_OUT       := $(HELPER_DIR)/out
HELPER_SCRATCH   := $(HELPER_OUT)/scratch

HELPER_EXAMPLE       ?= $(HELPER_DIR)/example
HELPER_LINK_OBJ      ?= ./scripts/native_link_obj.pl
HELPER_ELF_ADD_MAPS  ?= ./tools/elf_add_maps
HELPER_QEMU          ?= /home/felix/Build/qemu/qemu-x86_64

# --- qemu -plugin argument ---------------------------------------------------
# QEMU's libdump_cpustate.so lives under the QEMU binary's own folder:
#   <qemu-x86_64 folder>/contrib/plugins/libdump_cpustate.so
# Derive that folder from HELPER_QEMU so overriding the binary automatically
# selects the plugin from the same QEMU build.  `$(dir ...)` keeps a trailing
# slash, and `$(patsubst %/,%,...)` strips it; a bare `qemu-x86_64` (PATH
# lookup) resolves to `.` rather than an empty string.
HELPER_QEMU_DIR      := $(patsubst %/,%,$(dir $(HELPER_QEMU)))
HELPER_QEMU_PLUGIN   ?= $(HELPER_QEMU_DIR)/contrib/plugins/libdump_cpustate.so
#
# HELPER_QEMU_PLUGIN is an ordinary make variable, so a command-line assignment
# is inherited by the recursive per-case make (and test-san / coverage).
# Set it to a different .so to override, or to empty to run without -plugin:
#   make test-helper HELPER_QEMU_PLUGIN=
#   make test-helper HELPER_QEMU_PLUGIN=/some/where/libdump_cpustate.so

# --- core dumps for expected-failure cases -----------------------------------
# An exception scenario ends with the OS signalling qemu-user; with the default
# core-dump limit that produces a core file.  Only cases whose .exp contains
# STDERR:/qemu: expectations are "expected to fail", so only they get
# `ulimit -c 0`, applied in a subshell around the qemu invocation.  Default ON.
#   make test-helper HELPER_DISABLE_CORE=0      # leave system setting intact
# This is an ordinary make variable, inherited by the recursive per-case make
# (and test-san / coverage) like the other switches above.
HELPER_DISABLE_CORE      ?= 1
HELPER_DISABLE_CORE_OFF  := 0 off no false OFF NO FALSE Off No False
HELPER_DISABLE_CORE_FLAG := $(if $(filter-out $(HELPER_DISABLE_CORE_OFF),$(strip $(HELPER_DISABLE_CORE))),1,0)

# --- unbuffered stdio wrapper for qemu ---------------------------------------
# The QEMU process (and its -plugin) may vanish abruptly on an exception, so
# any message still sitting in a stdio buffer would never reach
# <name>.qemu.err / <name>.qemu.out - and therefore never reach <name>.qemu.all,
# which is what STDERR:/qemu: expectations are matched against.  stdbuf execs
# the command, so the guest exit status is still propagated to qrc unchanged.
#
# This is an ordinary make variable, so a command-line assignment is inherited
# by the recursive per-case make (and test-san / coverage):
#   make test-helper HELPER_QEMU_STDBUF=                    # disable
#   make test-helper 'HELPER_QEMU_STDBUF=stdbuf -o L -e L'  # line buffered
HELPER_QEMU_STDBUF   ?= stdbuf -o 0 -e 0

# Input/output of the AOT image step, relative to the scratch directory.
HELPER_AOT_PRE       ?= example.aot.pre
HELPER_AOT_IMAGE     ?= example.aot

# qemu-user propagates the GUEST's exit status, and these AOT harness guests
# routinely exit non-zero on purpose (the AOT block ends the run).  An empty
# .qemu.err plus a complete register dump in aot.log means execution succeeded,
# so by default the exit status is recorded but NOT treated as a failure.
# Set HELPER_QEMU_STRICT=1 to restore strict exit-code checking (useful when
# debugging a QEMU build that crashes before writing the dump).
HELPER_QEMU_STRICT ?= 0

# --- tcg_mapper invocation ----------------------------------------------------
# -c is passed to tcg_mapper on EVERY case in this suite by default.  It is a
# normal make variable, so it can be overridden from the command line or the
# environment (and is inherited by the recursive per-case make / test-san /
# coverage without extra plumbing):
#
#   make test-helper                              # -c
#   make test-helper HELPER_MAPPER_FLAGS=          # no flags at all
#   make test-helper HELPER_MAPPER_FLAGS='-c -v'   # -c plus your own flags
#
# There are NO per-case flags: the env-register pattern set, the per-case
# override machinery and their old aliases were removed as no longer needed.
# The global STRESS_EXCEPTION switch below can append one more flag.
# NOTE: this suite never uses $(MAPPER_FLAGS) (-d); that belongs to suites 2/3.
HELPER_MAPPER_FLAGS ?= -c

# --- global --stress-exception switch -----------------------------------------
# When enabled, EVERY case in this suite gets --stress-exception=on appended
# after HELPER_MAPPER_FLAGS on its tcg_mapper command line.  OFF by default,
# so the command stays exactly as HELPER_MAPPER_FLAGS specifies it.
#
#   make test-helper STRESS_EXCEPTION=1      # recommended
#   make test-helper STRESS_EXCEPTION=on     # also accepted (yes/true too)
#   make test-helper STRESS_EXCEPTION=0      # explicit off (off/no/false too)
#
# Any non-empty value other than the explicit off-values enables it.  Because
# STRESS_EXCEPTION is an ordinary make variable, a command-line assignment is
# inherited by the recursive per-case make (and by test-san / coverage), so the
# flag reaches the actual mapper invocation without any extra plumbing.
# STRESS_EXCEPTION_FLAG can also be overridden directly if you need a different
# value (e.g. --stress-exception=off).
STRESS_EXCEPTION       ?= 0
STRESS_EXCEPTION_OFF   := 0 off no false OFF NO FALSE Off No False
STRESS_EXCEPTION_FLAG  := $(if $(filter-out $(STRESS_EXCEPTION_OFF),$(strip $(STRESS_EXCEPTION))),--stress-exception=on,)

# Optional subset filter: make test-helper ONLY=punpckhbw
ifeq ($(ONLY),)
HELPER_CASES := $(HELPER_TIR_FILES)
else
HELPER_CASES := $(foreach f,$(HELPER_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

# ----------------------------------------------------------------------------
# Parallel execution
#
# HELPER_JOBS = how many cases may run at once.  Default: number of online CPUs
# capped at 8 (every case launches a full qemu-user process, so using raw nproc
# on a large machine would oversubscribe).  HELPER_JOBS=1 serialises the suite.
# ----------------------------------------------------------------------------
HELPER_JOBS ?= $(shell n=$$(nproc 2>/dev/null || echo 4); if [ "$$n" -gt 8 ]; then echo 8; elif [ "$$n" -lt 1 ]; then echo 1; else echo "$$n"; fi)

# One phony goal per .tir.  The static pattern rule supplies each goal a recipe
# with $* = case basename and $< = the .tir path; GNU make schedules them
# independently under -j.  (Case names therefore must not contain '%'.)
HELPER_CASE_NAMES := $(basename $(notdir $(HELPER_CASES)))
HELPER_CASE_GOALS := $(addprefix helper-case-,$(HELPER_CASE_NAMES))

# Run ONE case.  All of its output goes to <name>.log (the parent prints the
# logs afterwards), and a one-word PASS/FAIL/SKIP verdict goes to <name>.status.
# The recipe ALWAYS exits 0 on purpose: a failing case must not stop the other
# parallel goals.  The verdict file is what makes the run fail in the end.
#
# case_status starts as FAIL and is only promoted at the very end, so an
# interrupted/killed case can never be recorded as a false PASS.  The parent
# deletes stale .status/.log files before launching, so a missing verdict is
# also treated as FAIL.
ifneq ($(strip $(HELPER_CASE_GOALS)),)
$(HELPER_CASE_GOALS): helper-case-%: $(HELPER_DIR)/%.tir
	@mkdir -p "$(HELPER_OUT)" "$(HELPER_SCRATCH)/$*"; \
	exec > "$(HELPER_OUT)/$*.log" 2>&1; \
	case_status=FAIL; \
	trap 'printf "%s\n" "$$case_status" > "$(HELPER_OUT)/$*.status"' EXIT; \
	name="$*"; tir="$<"; exp="$${tir%.tir}.exp"; \
	scratch="$(HELPER_SCRATCH)/$$name"; \
	expnorm="$(HELPER_OUT)/$$name.exp.norm"; \
	actnorm="$(HELPER_OUT)/$$name.act.norm"; \
	diffout="$(HELPER_OUT)/$$name.diff"; \
	echo "==> $$tir"; \
	if [ ! -f "$$exp" ]; then \
		case_status=SKIP; \
		echo "SKIP: $$tir (no $$exp)"; \
		exit 0; \
	fi; \
	regexp="$(HELPER_OUT)/$$name.reg.exp"; \
	stderrlit="$(HELPER_OUT)/$$name.stderr.lit"; \
	stderrre="$(HELPER_OUT)/$$name.stderr.re"; \
	stdexp="$(HELPER_OUT)/$$name.stderr.exp.norm"; \
	sdact="$(HELPER_OUT)/$$name.stderr.act.norm"; \
	stddiff="$(HELPER_OUT)/$$name.stderr.diff"; \
	qemu_all="$(HELPER_OUT)/$$name.qemu.all"; \
	: > "$$regexp"; : > "$$stderrlit"; : > "$$stderrre"; \
	nreg=0; nerr=0; \
	while IFS= read -r line || [ -n "$$line" ]; do \
		line=$$(printf '%s' "$$line" | sed 's/^[[:space:]]*//'); \
		case "$$line" in ''|\#*) continue ;; esac; \
		key=$${line%%:*}; \
		key_up=$$(printf '%s' "$$key" | sed 's/[[:space:]]//g' | tr 'a-z' 'A-Z'); \
		case "$$key_up" in \
			STDERR|STDERR_LITERAL|STDERR_CONTAINS|STDERR_REGEX|STDERR_RE) \
				want=$${line#*:}; \
				want=$$(printf '%s' "$$want" | sed 's/^[[:space:]]*//; s/[[:space:]]*$$//'); \
				[ -n "$$want" ] || continue; \
				case "$$key_up" in \
					STDERR_REGEX|STDERR_RE) printf '%s\n' "$$want" >> "$$stderrre" ;; \
					*) printf '%s\n' "$$want" >> "$$stderrlit" ;; \
				esac; \
				nerr=$$((nerr+1)); continue ;; \
			QEMU) \
				want=$$(printf '%s' "$$line" | sed 's/^[[:space:]]*//; s/[[:space:]]*$$//'); \
				printf '%s\n' "$$want" >> "$$stderrlit"; \
				nerr=$$((nerr+1)); continue ;; \
		esac; \
		case "$$line" in \
			*:*|*=*) printf '%s\n' "$$line" >> "$$regexp"; nreg=$$((nreg+1)) ;; \
			*) echo "       note: ignoring unrecognised .exp line: $$line" ;; \
		esac; \
	done < "$$exp"; \
	if [ "$$nreg" -eq 0 ] && [ "$$nerr" -eq 0 ]; then \
		echo "FAIL: $$tir (no expectations in $$exp; need <REG>:<value> or STDERR:<text>)"; \
		exit 0; \
	fi; \
	echo "    .exp: $$nreg register expectation(s), $$nerr stderr expectation(s)"; \
	no_core=0; \
	if [ "$(HELPER_DISABLE_CORE_FLAG)" = 1 ] && [ "$$nerr" -gt 0 ]; then \
		no_core=1; \
		echo "       core dumps disabled for this qemu run (expected-failure case)"; \
	fi; \
	rm -rf "$$scratch"; mkdir -p "$$scratch"; \
	if ! cp -f "$$tir" "$$scratch/" 2> "$(HELPER_OUT)/$$name.cp.err"; then \
		echo "FAIL: $$tir (could not stage .tir into scratch)"; \
		exit 0; \
	fi; \
	extra_mapper="$(strip $(HELPER_MAPPER_FLAGS) $(STRESS_EXCEPTION_FLAG))"; \
	if [ -n "$$extra_mapper" ]; then \
		echo "    tcg_mapper extra flags: $$extra_mapper"; \
	fi; \
	if ! $(TCG_MAPPER) $$extra_mapper "$$scratch/$$name.tir" > "$(HELPER_OUT)/$$name.mapper.out" 2> "$(HELPER_OUT)/$$name.mapper.err"; then \
		echo "FAIL: $$tir (tcg_mapper - see $(HELPER_OUT)/$$name.mapper.err)"; \
		tail -n 20 "$(HELPER_OUT)/$$name.mapper.err"; \
		exit 0; \
	fi; \
	if ! $(HELPER_LINK_OBJ) "$$scratch" > "$(HELPER_OUT)/$$name.link.out" 2> "$(HELPER_OUT)/$$name.link.err"; then \
		echo "FAIL: $$tir (native_link_obj.pl - see $(HELPER_OUT)/$$name.link.err)"; \
		tail -n 20 "$(HELPER_OUT)/$$name.link.err"; \
		exit 0; \
	fi; \
	if ! cp -f "$(HELPER_EXAMPLE)" "$$scratch/" 2> "$(HELPER_OUT)/$$name.example.err"; then \
		echo "FAIL: $$tir (could not stage example)"; \
		exit 0; \
	fi; \
	pre="$$scratch/$(HELPER_AOT_PRE)"; \
	if [ ! -f "$$pre" ]; then \
		echo "FAIL: $$tir (native_link_obj.pl did not produce $$pre)"; \
		echo "       files in scratch:"; ls -l "$$scratch"; \
		tail -n 20 "$(HELPER_OUT)/$$name.link.err"; \
		exit 0; \
	fi; \
	if ! $(HELPER_ELF_ADD_MAPS) "$$pre" -o "$$scratch/$(HELPER_AOT_IMAGE)" > "$(HELPER_OUT)/$$name.maps.out" 2> "$(HELPER_OUT)/$$name.maps.err"; then \
		echo "FAIL: $$tir (elf_add_maps - see $(HELPER_OUT)/$$name.maps.err)"; \
		tail -n 20 "$(HELPER_OUT)/$$name.maps.err"; \
		exit 0; \
	fi; \
	if [ ! -f "$$scratch/$(HELPER_AOT_IMAGE)" ]; then \
		echo "FAIL: $$tir (elf_add_maps did not produce $(HELPER_AOT_IMAGE))"; \
		tail -n 20 "$(HELPER_OUT)/$$name.maps.err"; \
		exit 0; \
	fi; \
	log="$$scratch/aot.log"; \
	qemu_plugin="$(HELPER_QEMU_PLUGIN)"; \
	if [ -n "$$qemu_plugin" ]; then qemu_plugin_args="-plugin $$qemu_plugin"; else qemu_plugin_args=""; fi; \
	qemu_prefix="$(HELPER_QEMU_STDBUF)"; \
	if [ -n "$$qemu_prefix" ] && ! command -v stdbuf >/dev/null 2>&1; then \
		echo "       note: stdbuf not found; running qemu with default buffering"; \
		qemu_prefix=""; \
	fi; \
	qrc=0; \
	( \
		if [ "$$no_core" = 1 ]; then ulimit -c 0; fi; \
		exec $$qemu_prefix $(HELPER_QEMU) -d aot -D "$$log" $$qemu_plugin_args "$$scratch/example" \
	) > "$(HELPER_OUT)/$$name.qemu.out" 2> "$(HELPER_OUT)/$$name.qemu.err" || qrc=$$?; \
	echo "$$qrc" > "$(HELPER_OUT)/$$name.qemu.exitcode"; \
	if [ "$$qrc" -ne 0 ] && [ "$(HELPER_QEMU_STRICT)" = 1 ]; then \
		echo "FAIL: $$tir (qemu-x86_64 exited $$qrc - see $(HELPER_OUT)/$$name.qemu.err)"; \
		tail -n 20 "$(HELPER_OUT)/$$name.qemu.err"; \
		exit 0; \
	fi; \
	if [ "$$qrc" -ne 0 ]; then \
		echo "       note: qemu-x86_64 exited $$qrc (guest status); judging by $$exp, not by process status"; \
	fi; \
	cat "$(HELPER_OUT)/$$name.qemu.err" "$(HELPER_OUT)/$$name.qemu.out" > "$$qemu_all" 2>/dev/null || :; \
	err_fail=0; err_reason="stderr expectation not found"; \
	if [ "$$nerr" -gt 0 ]; then \
		: > "$$stdexp"; : > "$$sdact"; \
		while IFS= read -r want || [ -n "$$want" ]; do \
			[ -n "$$want" ] || continue; \
			printf 'literal: %s\n' "$$want" >> "$$stdexp"; \
			if grep -F -q -- "$$want" "$$qemu_all"; then \
				printf 'literal: %s\n' "$$want" >> "$$sdact"; \
			else \
				printf 'literal: <MISSING>  %s\n' "$$want" >> "$$sdact"; \
			fi; \
		done < "$$stderrlit"; \
		while IFS= read -r want || [ -n "$$want" ]; do \
			[ -n "$$want" ] || continue; \
			printf 'regex:   %s\n' "$$want" >> "$$stdexp"; \
			if grep -E -q -- "$$want" "$$qemu_all"; then \
				printf 'regex:   %s\n' "$$want" >> "$$sdact"; \
			else \
				printf 'regex:   <MISSING>  %s\n' "$$want" >> "$$sdact"; \
			fi; \
		done < "$$stderrre"; \
		if diff -u "$$stdexp" "$$sdact" > "$$stddiff"; then \
			echo "       stderr: $$nerr expectation(s) matched"; \
		else \
			err_fail=1; \
			echo "       stderr expectation mismatch (expected vs observed):"; \
			cat "$$stddiff"; \
			echo "       --- qemu stderr (tail):"; \
			tail -n 20 "$(HELPER_OUT)/$$name.qemu.err"; \
			echo "       --- qemu stdout (tail):"; \
			tail -n 20 "$(HELPER_OUT)/$$name.qemu.out"; \
		fi; \
	fi; \
	reg_fail=0; reg_reason="register mismatch"; \
	if [ "$$nreg" -gt 0 ]; then \
		if [ ! -s "$$log" ]; then \
			reg_fail=1; reg_reason="no aot.log"; \
			echo "       register expectations present but no aot.log produced (qemu exited $$qrc)"; \
			tail -n 20 "$(HELPER_OUT)/$$name.qemu.err"; \
		else \
			cp -f "$$log" "$(HELPER_OUT)/$$name.aot.log"; \
			dumpline=$$(grep -E 'FUNC=' "$$log" | tail -n 1); \
			if [ -z "$$dumpline" ]; then \
				reg_fail=1; reg_reason="no register dump"; \
				echo "       register expectations present but no FUNC= dump line in aot.log (qemu exited $$qrc)"; \
				echo "       tail of aot.log:"; tail -n 5 "$$log"; \
				tail -n 20 "$(HELPER_OUT)/$$name.qemu.err"; \
			else \
				last="$$dumpline"; \
				: > "$$expnorm"; : > "$$actnorm"; \
				while IFS= read -r line || [ -n "$$line" ]; do \
					case "$$line" in \
						*:*) key=$${line%%:*}; val=$${line#*:} ;; \
						*=*) key=$${line%%=*}; val=$${line#*=} ;; \
						*) continue ;; \
					esac; \
					key=$$(printf '%s' "$$key" | sed 's/[[:space:]]//g'); \
					val=$$(printf '%s' "$$val" | sed 's/[[:space:]]//g' | sed 's/^[$$]//'); \
					case "$$val" in 0[xX]*) val=$${val#??} ;; esac; \
					case "$$val" in *-*) lo=$${val%%-*}; hi=$${val#*-}; val="$$hi$$lo" ;; esac; \
					val=$$(printf '%s' "$$val" | tr 'A-Z' 'a-z' | sed 's/^0*//'); \
					[ -n "$$val" ] || val=0; \
					av=""; \
					for tok in $$last; do \
						case "$$tok" in "$$key"=*) av=$${tok#*=}; break ;; esac; \
					done; \
					if [ -n "$$av" ]; then \
						case "$$av" in *-*) lo=$${av%%-*}; hi=$${av#*-}; av="$$hi$$lo" ;; esac; \
						av=$$(printf '%s' "$$av" | tr 'A-Z' 'a-z' | sed 's/^0*//'); \
						[ -n "$$av" ] || av=0; \
					else \
						av="<MISSING>"; \
					fi; \
					printf '%s=%s\n' "$$key" "$$val" >> "$$expnorm"; \
					printf '%s=%s\n' "$$key" "$$av" >> "$$actnorm"; \
				done < "$$regexp"; \
				if diff -u "$$expnorm" "$$actnorm" > "$$diffout"; then \
					echo "       registers: $$nreg expectation(s) matched"; \
				else \
					reg_fail=1; reg_reason="register values differ"; \
					echo "       register mismatch (expected vs observed):"; \
					cat "$$diffout"; \
				fi; \
			fi; \
		fi; \
	else \
		if [ -s "$$log" ]; then cp -f "$$log" "$(HELPER_OUT)/$$name.aot.log"; fi; \
		echo "       note: no register expectations; aot.log / FUNC= dump not required"; \
	fi; \
	failmsg=""; \
	if [ "$$err_fail" -ne 0 ]; then failmsg="$$err_reason"; fi; \
	if [ "$$reg_fail" -ne 0 ]; then failmsg="$${failmsg:+$$failmsg, }$$reg_reason"; fi; \
	if [ "$$err_fail" -eq 0 ] && [ "$$reg_fail" -eq 0 ]; then \
		case_status=PASS; \
		echo "PASS: $$tir"; \
	else \
		echo "FAIL: $$tir ($$failmsg)"; \
	fi; \
	exit 0
endif

# Drive the suite.  Prechecks, fan-out and aggregation live in ONE shell: each
# tab-prefixed recipe line is its own shell, so an `exit 0` in a separate line
# would only end that shell while make ran the following lines anyway.
#
# `make -n` would normally STILL execute a line containing $(MAKE) (in dry-run
# mode), which would make aggregation report every case as FAIL.  The -n guard
# below keeps dry runs useful for syntax checking.
test-helper: $(TCG_MAPPER)
	@if [ -n "$(findstring n,$(filter-out --%,$(firstword $(MAKEFLAGS))))" ]; then \
		echo "tests/helper: dry run (-n); skipping $(words $(HELPER_CASES)) case(s)"; \
		exit 0; \
	fi; \
	if [ -z "$(strip $(HELPER_CASES))" ]; then \
		echo "No .tir case found under $(HELPER_DIR)/"; \
		exit 0; \
	fi; \
	missing=""; \
	for p in "$(HELPER_EXAMPLE)" "$(HELPER_LINK_OBJ)" "$(HELPER_ELF_ADD_MAPS)" "$(HELPER_QEMU)"; do \
		[ -e "$$p" ] || missing="$$missing $$p"; \
	done; \
	if [ -n "$(HELPER_QEMU_PLUGIN)" ] && [ ! -e "$(HELPER_QEMU_PLUGIN)" ]; then \
		missing="$$missing $(HELPER_QEMU_PLUGIN)"; \
	fi; \
	if [ -n "$$missing" ]; then \
		echo "SKIP: tests/helper - missing prerequisite(s):$$missing"; \
		echo "      override with HELPER_EXAMPLE= HELPER_LINK_OBJ= HELPER_ELF_ADD_MAPS= HELPER_QEMU= HELPER_QEMU_PLUGIN="; \
		exit 0; \
	fi; \
	rm -rf "$(HELPER_SCRATCH)"; \
	mkdir -p "$(HELPER_OUT)"; \
	rm -f "$(HELPER_OUT)"/*.status "$(HELPER_OUT)"/*.log; \
	jobs="$(HELPER_JOBS)"; \
	case "$$jobs" in ''|*[!0-9]*) jobs=4 ;; esac; \
	[ "$$jobs" -ge 1 ] || jobs=1; \
	jarg="-j$$jobs"; jobs_disp="$$jobs"; \
	if [ "$$jobs" -gt 1 ] && [ -n "$(findstring jobserver,$(MAKEFLAGS))" ]; then \
		jarg=""; jobs_disp="outer jobserver"; \
	fi; \
	goals="$(strip $(HELPER_CASE_GOALS))"; \
	stderr_cases=0; \
	for f in $(HELPER_CASES); do \
		e=$${f%.tir}.exp; \
		[ -f "$$e" ] || continue; \
		if grep -Eiq '^[[:space:]]*(stderr(_[a-z]+)?:|qemu:)' "$$e"; then \
			stderr_cases=$$((stderr_cases+1)); \
		fi; \
	done; \
	echo "==================================================================="; \
	echo "tests/helper: $(words $(HELPER_CASES)) case(s), TEST_ARCH=$(TEST_ARCH)"; \
	echo "stderr-scenario cases : $$stderr_cases (STDERR:/qemu: in .exp)"; \
	echo "elf_add_maps          : $(HELPER_ELF_ADD_MAPS)"; \
	echo "aot image             : $(HELPER_AOT_PRE) -> $(HELPER_AOT_IMAGE)"; \
	echo "qemu                  : $(HELPER_QEMU)"; \
	echo "qemu plugin           : $(if $(strip $(HELPER_QEMU_PLUGIN)),$(HELPER_QEMU_PLUGIN),(none))"; \
	echo "stdio wrapper         : $(if $(strip $(HELPER_QEMU_STDBUF)),$(HELPER_QEMU_STDBUF),(none))"; \
	echo "core dumps            : $(if $(filter 1,$(HELPER_DISABLE_CORE_FLAG)),disabled for $$stderr_cases expected-failure case(s),(system default))"; \
	echo "mapper flags         : $(if $(strip $(HELPER_MAPPER_FLAGS)),$(strip $(HELPER_MAPPER_FLAGS)),(none))"; \
	echo "stress exception     : $(if $(STRESS_EXCEPTION_FLAG),$(STRESS_EXCEPTION_FLAG),off)"; \
	echo "parallel jobs         : $$jobs_disp (HELPER_JOBS=1 to serialise)"; \
	echo "==================================================================="; \
	if [ -n "$$goals" ]; then \
		$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) -k $$jarg $$goals || true; \
	fi; \
	rc=0; pass=0; fail=0; skip=0; \
	for tir in $(HELPER_CASES); do \
		name=$$(basename "$$tir" .tir); \
		log="$(HELPER_OUT)/$$name.log"; \
		st="$(HELPER_OUT)/$$name.status"; \
		if [ -f "$$log" ]; then cat "$$log"; fi; \
		status=FAIL; \
		if [ -f "$$st" ]; then status=$$(cat "$$st"); fi; \
		case "$$status" in \
			PASS) pass=$$((pass+1)) ;; \
			SKIP) skip=$$((skip+1)) ;; \
			*) fail=$$((fail+1)); rc=1; \
			   if [ ! -f "$$st" ]; then echo "FAIL: $$tir (case did not produce a result)"; fi ;; \
		esac; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "tests/helper [$(TEST_ARCH)]: $$pass passed, $$fail failed, $$skip skipped (jobs=$$jobs)"; \
	exit $$rc

# ============================================================================
# Suite 5: tests/misc  (end-to-end counter check via qemu-x86_64 stdout)
# ============================================================================
#
# One case today: tests/misc/counter.tir + tests/misc/counter.exp.  The .exp
# file has TWO supported forms, chosen automatically:
#
#   (a) EXACT OUTPUT (default when there are no STDOUT: directives): every
#       non-blank, non-comment line of .exp IS the expected qemu-x86_64 stdout,
#       in order.  The captured stdout is diff -u'd against it, so extra lines,
#       missing lines, changed counters and changed ordering all fail.  This is
#       the form counter.exp uses - it is the plugin's plain verbatim output.
#       Trailing CR / trailing blanks are normalised, and BLANK LINES anywhere
#       are ignored on both sides (the plugin emits a bare separator newline
#       that is not part of the expected output).  Leading indentation is
#       preserved, so a changed counter or a changed column still fails.
#       Set MISC_STDOUT_IGNORE_BLANK=0 to keep blank lines significant.
#   (b) STDOUT: directives: EVERY STDOUT: line must appear as a literal
#       substring of stdout.  STDOUT_REGEX: switches one line to a POSIX ERE
#       match (aliases STDOUT_LITERAL/STDOUT_CONTAINS and STDOUT_RE are
#       accepted too).  Multiple lines are ANDed; blank lines and # comments
#       are ignored.  Non-directive lines are ignored in this mode.
#
# MISC_STDOUT_EXACT=1 forces form (a), =0 forces form (b); default auto picks
# (a) unless the .exp contains STDOUT: directives.  There is deliberately NO
# *-update sub-target: the expectation is stable, just like suite 4's .exp.
#
# The pipeline is built exactly like suite 4, with <name> substituted:
#
#     rm -rf tests/misc/out/scratch/<name>
#     mkdir  tests/misc/out/scratch/<name>
#     cp     tests/misc/<name>.tir tests/misc/out/scratch/<name>/
#     ./tcg_mapper -c tests/misc/out/scratch/<name>/<name>.tir
#     ./scripts/native_link_obj.pl tests/misc/out/scratch/<name>
#     cp     tests/helper/example tests/misc/out/scratch/<name>
#     ./tools/elf_add_maps .../example.aot.pre -o .../example.aot
#     stdbuf -e 0 -o 0 qemu-x86_64 -d aot -D .../aot.log \
#         -plugin <qemu-x86_64 folder>/contrib/plugins/libdump_cpustate.so \
#         .../example   > tests/misc/out/<name>.qemu.out
#                       2> tests/misc/out/<name>.qemu.err
#
# -c on tcg_mapper enables the AOT counters (MISC_MAPPER_FLAGS ?= -c,
# overridable); the -plugin prints their values, and stdbuf makes sure those
# messages really reach the REDIRECTED stdout file before qemu disappears.
# stdout is authoritative here: <name>.qemu.out is what the STDOUT: lines
# are matched against.  qemu-user's non-zero exit status is only recorded
# (<name>.qemu.exitcode), not treated as a failure - same reasoning as suite 4.
# Set MISC_QEMU_STRICT=1 to restore strict exit-code checking.
#
# Every path is an overridable make variable.  MISC_QEMU defaults to
# $(HELPER_QEMU), and the plugin folder is derived from MISC_QEMU itself, so
# overriding either binary picks the plugin from that same QEMU tree.  The
# example binary is REUSED from tests/helper (MISC_EXAMPLE).  Like suite 4,
# missing external prerequisites make the suite SKIP gracefully (rc=0) so
# `make test` still works on a machine without the QEMU/AOT tools.
#
# Handy invocations:
#   make test-misc
#   make test-misc ONLY=counter
#   make test-misc MISC_MAPPER_FLAGS=-c            # default
#   make test-misc MISC_QEMU=/path/to/qemu-x86_64  # plugin from that folder
#   make test-misc MISC_QEMU_PLUGIN=               # disable -plugin
#   make test-misc MISC_QEMU_STDBUF=               # keep default buffering
#   make test-misc MISC_QEMU_STRICT=1
#   make test-misc MISC_STDOUT_EXACT=1          # force exact-output diff
#   make test-misc MISC_STDOUT_EXACT=0          # force STDOUT: directives
#   make test-misc MISC_STDOUT_IGNORE_BLANK=0    # blank lines are significant
#
# Artifacts (cleaned by `make clean`):
#   tests/misc/out/scratch/<name>/              <- that case's working dir
#   tests/misc/out/<name>.qemu.{out,err}        <- stdout IS the check source
#   tests/misc/out/<name>.qemu.exitcode
#   tests/misc/out/<name>.{mapper,link,maps,cp,example}.{out,err}
#   tests/misc/out/<name>.stdout.{lit,re,exact,exp.norm,act.norm,diff}
# ----------------------------------------------------------------------------

MISC_DIR        := tests/misc
MISC_TIR_FILES  := $(sort $(wildcard $(MISC_DIR)/*.tir))
MISC_OUT        := $(MISC_DIR)/out
MISC_SCRATCH    := $(MISC_OUT)/scratch

# The example binary is shared with suite 4.
MISC_EXAMPLE        ?= $(HELPER_DIR)/example
MISC_LINK_OBJ       ?= ./scripts/native_link_obj.pl
MISC_ELF_ADD_MAPS   ?= ./tools/elf_add_maps
MISC_QEMU           ?= $(HELPER_QEMU)
MISC_QEMU_STRICT    ?= 0

# -c enables tcg_mapper's AOT counters for this suite.
MISC_MAPPER_FLAGS   ?= -c

# .exp comparison mode: auto = exact-output diff unless STDOUT: lines exist.
MISC_STDOUT_EXACT   ?= auto

# In exact-output mode, ignore blank lines on BOTH sides (the QEMU plugin
# writes an empty separator line that the golden .exp does not carry).
# Set to 0/off/no/false to make blank lines part of the diff.
MISC_STDOUT_IGNORE_BLANK ?= 1
MISC_IGNORE_BLANK_OFF    := 0 off no false OFF NO FALSE Off No False
MISC_DROP_BLANK_FLAG     := $(if $(filter-out $(MISC_IGNORE_BLANK_OFF),$(strip $(MISC_STDOUT_IGNORE_BLANK))),1,0)

# qemu-x86_64's own folder holds the plugin.
MISC_QEMU_DIR       := $(patsubst %/,%,$(dir $(MISC_QEMU)))
MISC_QEMU_PLUGIN    ?= $(MISC_QEMU_DIR)/contrib/plugins/libdump_cpustate.so

# Unbuffered stdout/stderr so the counter messages reach the redirected file.
MISC_QEMU_STDBUF    ?= stdbuf -e 0 -o 0

# Optional subset filter: make test-misc ONLY=counter
ifeq ($(ONLY),)
MISC_CASES := $(MISC_TIR_FILES)
else
MISC_CASES := $(foreach f,$(MISC_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

# Run every case in a subshell: it prints its own diagnostics and returns
# 0=PASS / 1=FAIL / 2=SKIP.  That keeps a bad case from aborting the loop and
# lets us aggregate deterministically.  These are ordinary make variables, so
# command-line overrides are inherited by test-san / coverage through `test`.
test-misc: $(TCG_MAPPER)
	@if [ -z "$(strip $(MISC_CASES))" ]; then \
		echo "No .tir case found under $(MISC_DIR)/"; \
		exit 0; \
	fi; \
	missing=""; \
	for p in "$(MISC_EXAMPLE)" "$(MISC_LINK_OBJ)" "$(MISC_ELF_ADD_MAPS)" "$(MISC_QEMU)"; do \
		[ -e "$$p" ] || missing="$$missing $$p"; \
	done; \
	if [ -n "$(MISC_QEMU_PLUGIN)" ] && [ ! -e "$(MISC_QEMU_PLUGIN)" ]; then \
		missing="$$missing $(MISC_QEMU_PLUGIN)"; \
	fi; \
	if [ -n "$$missing" ]; then \
		echo "SKIP: tests/misc - missing prerequisite(s):$$missing"; \
		echo "      override with MISC_EXAMPLE= MISC_LINK_OBJ= MISC_ELF_ADD_MAPS= MISC_QEMU= MISC_QEMU_PLUGIN="; \
		exit 0; \
	fi; \
	mkdir -p "$(MISC_OUT)"; \
	echo "==================================================================="; \
	echo "tests/misc: $(words $(MISC_CASES)) case(s), TEST_ARCH=$(TEST_ARCH)"; \
	echo "example               : $(MISC_EXAMPLE)"; \
	echo "mapper flags         : $(if $(strip $(MISC_MAPPER_FLAGS)),$(strip $(MISC_MAPPER_FLAGS)),(none))"; \
	echo "qemu                  : $(MISC_QEMU)"; \
	echo "qemu plugin           : $(if $(strip $(MISC_QEMU_PLUGIN)),$(MISC_QEMU_PLUGIN),(none))"; \
	echo "stdio wrapper         : $(if $(strip $(MISC_QEMU_STDBUF)),$(MISC_QEMU_STDBUF),(none))"; \
	echo "exact blank lines     : $(if $(filter 1,$(MISC_DROP_BLANK_FLAG)),ignored in diff,significant)"; \
	echo "==================================================================="; \
	qemu_prefix="$(MISC_QEMU_STDBUF)"; \
	if [ -n "$$qemu_prefix" ] && ! command -v stdbuf >/dev/null 2>&1; then \
		echo "       note: stdbuf not found; running qemu with default buffering"; \
		qemu_prefix=""; \
	fi; \
	qemu_plugin="$(MISC_QEMU_PLUGIN)"; \
	if [ -n "$$qemu_plugin" ]; then qemu_plugin_args="-plugin $$qemu_plugin"; else qemu_plugin_args=""; fi; \
	pass=0; fail=0; skip=0; \
	for tir in $(MISC_CASES); do \
		name=$$(basename "$$tir" .tir); \
		exp="$${tir%.tir}.exp"; \
		scratch="$(MISC_SCRATCH)/$$name"; \
		stdout="$(MISC_OUT)/$$name.qemu.out"; \
		stderr="$(MISC_OUT)/$$name.qemu.err"; \
		( \
			echo "==> $$tir"; \
			if [ ! -f "$$exp" ]; then \
				echo "SKIP: $$tir (no $$exp)"; exit 2; \
			fi; \
			stdlit="$(MISC_OUT)/$$name.stdout.lit"; \
			stdre="$(MISC_OUT)/$$name.stdout.re"; \
			exact="$(MISC_OUT)/$$name.stdout.exact"; \
			stdexp="$(MISC_OUT)/$$name.stdout.exp.norm"; \
			sdact="$(MISC_OUT)/$$name.stdout.act.norm"; \
			stddiff="$(MISC_OUT)/$$name.stdout.diff"; \
			: > "$$stdlit"; : > "$$stdre"; : > "$$exact"; \
			n=0; nb=0; \
			while IFS= read -r raw || [ -n "$$raw" ]; do \
				raw=$$(printf '%s' "$$raw" | sed 's/\r$$//'); \
				line=$$(printf '%s' "$$raw" | sed 's/^[[:space:]]*//; s/[[:space:]]*$$//'); \
				case "$$line" in ''|\#*) continue ;; esac; \
				key=$${line%%:*}; \
				key_up=$$(printf '%s' "$$key" | sed 's/[[:space:]]//g' | tr 'a-z' 'A-Z'); \
				case "$$key_up" in \
					STDOUT|STDOUT_LITERAL|STDOUT_CONTAINS|STDOUT_REGEX|STDOUT_RE) \
						want=$${line#*:}; \
						want=$$(printf '%s' "$$want" | sed 's/^[[:space:]]*//; s/[[:space:]]*$$//'); \
						[ -n "$$want" ] || continue; \
						case "$$key_up" in \
							STDOUT_REGEX|STDOUT_RE) printf '%s\n' "$$want" >> "$$stdre" ;; \
							*) printf '%s\n' "$$want" >> "$$stdlit" ;; \
						esac; \
						n=$$((n+1)); continue ;; \
				esac; \
				printf '%s\n' "$$raw" >> "$$exact"; nb=$$((nb+1)); \
			done < "$$exp"; \
			exact_mode=0; \
			if [ "$(MISC_STDOUT_EXACT)" = 1 ] || \
			   { [ "$(MISC_STDOUT_EXACT)" != 0 ] && [ "$$n" -eq 0 ]; }; then \
				exact_mode=1; \
			fi; \
			if [ "$$exact_mode" = 1 ]; then \
				if [ "$$nb" -eq 0 ]; then \
					echo "FAIL: $$tir (no expected stdout lines in $$exp)"; exit 1; \
				fi; \
				echo "    .exp: exact-output mode ($$nb line(s))"; \
			else \
				if [ "$$n" -eq 0 ]; then \
					echo "FAIL: $$tir (no STDOUT: expectations in $$exp; use MISC_STDOUT_EXACT=1 for exact output)"; exit 1; \
				fi; \
				echo "    .exp: $$n stdout expectation(s)"; \
				[ "$$nb" -eq 0 ] || echo "       note: $$nb non-directive line(s) ignored (STDOUT: mode)"; \
			fi; \
			rm -rf "$$scratch"; mkdir -p "$$scratch"; \
			if ! cp -f "$$tir" "$$scratch/" 2> "$(MISC_OUT)/$$name.cp.err"; then \
				echo "FAIL: $$tir (could not stage .tir into scratch)"; exit 1; \
			fi; \
			if ! $(TCG_MAPPER) $(MISC_MAPPER_FLAGS) "$$scratch/$$name.tir" > "$(MISC_OUT)/$$name.mapper.out" 2> "$(MISC_OUT)/$$name.mapper.err"; then \
				echo "FAIL: $$tir (tcg_mapper - see $(MISC_OUT)/$$name.mapper.err)"; \
				tail -n 20 "$(MISC_OUT)/$$name.mapper.err"; exit 1; \
			fi; \
			if ! $(MISC_LINK_OBJ) "$$scratch" > "$(MISC_OUT)/$$name.link.out" 2> "$(MISC_OUT)/$$name.link.err"; then \
				echo "FAIL: $$tir (native_link_obj.pl - see $(MISC_OUT)/$$name.link.err)"; \
				tail -n 20 "$(MISC_OUT)/$$name.link.err"; exit 1; \
			fi; \
			if ! cp -f "$(MISC_EXAMPLE)" "$$scratch/" 2> "$(MISC_OUT)/$$name.example.err"; then \
				echo "FAIL: $$tir (could not stage example)"; exit 1; \
			fi; \
			pre="$$scratch/$(HELPER_AOT_PRE)"; \
			if [ ! -f "$$pre" ]; then \
				echo "FAIL: $$tir (native_link_obj.pl did not produce $$pre)"; \
				echo "       files in scratch:"; ls -l "$$scratch"; \
				tail -n 20 "$(MISC_OUT)/$$name.link.err"; exit 1; \
			fi; \
			if ! $(MISC_ELF_ADD_MAPS) "$$pre" -o "$$scratch/$(HELPER_AOT_IMAGE)" > "$(MISC_OUT)/$$name.maps.out" 2> "$(MISC_OUT)/$$name.maps.err"; then \
				echo "FAIL: $$tir (elf_add_maps - see $(MISC_OUT)/$$name.maps.err)"; \
				tail -n 20 "$(MISC_OUT)/$$name.maps.err"; exit 1; \
			fi; \
			if [ ! -f "$$scratch/$(HELPER_AOT_IMAGE)" ]; then \
				echo "FAIL: $$tir (elf_add_maps did not produce $(HELPER_AOT_IMAGE))"; \
				tail -n 20 "$(MISC_OUT)/$$name.maps.err"; exit 1; \
			fi; \
			log="$$scratch/aot.log"; \
			qrc=0; \
			$$qemu_prefix $(MISC_QEMU) -d aot -D "$$log" $$qemu_plugin_args "$$scratch/example" > "$$stdout" 2> "$$stderr" || qrc=$$?; \
			echo "$$qrc" > "$(MISC_OUT)/$$name.qemu.exitcode"; \
			if [ "$$qrc" -ne 0 ] && [ "$(MISC_QEMU_STRICT)" = 1 ]; then \
				echo "FAIL: $$tir (qemu-x86_64 exited $$qrc - see $$stderr)"; \
				tail -n 20 "$$stderr"; exit 1; \
			fi; \
			if [ "$$qrc" -ne 0 ]; then \
				echo "       note: qemu-x86_64 exited $$qrc (guest status); judging by $$exp, not by process status"; \
			fi; \
			if [ "$$exact_mode" = 1 ]; then \
				awk -v dropblank='$(MISC_DROP_BLANK_FLAG)' '{sub(/\r$$/,""); sub(/[ \t]+$$/,""); lines[NR]=$$0} END{last=NR; while(last>0 && lines[last]=="") last--; for(i=1;i<=last;i++){if(dropblank!="1" || lines[i]!="") print lines[i]}}' "$$exact" > "$$stdexp"; \
				awk -v dropblank='$(MISC_DROP_BLANK_FLAG)' '{sub(/\r$$/,""); sub(/[ \t]+$$/,""); lines[NR]=$$0} END{last=NR; while(last>0 && lines[last]=="") last--; for(i=1;i<=last;i++){if(dropblank!="1" || lines[i]!="") print lines[i]}}' "$$stdout" > "$$sdact"; \
				if ! diff -u "$$stdexp" "$$sdact" > "$$stddiff"; then \
					echo "FAIL: $$tir (qemu stdout differs from $$exp)"; \
					cat "$$stddiff"; \
					echo "       qemu stderr tail:"; tail -n 20 "$$stderr"; \
					exit 1; \
				fi; \
				echo "PASS: $$tir"; \
				exit 0; \
			fi; \
			: > "$$stdexp"; : > "$$sdact"; \
			while IFS= read -r want || [ -n "$$want" ]; do \
				[ -n "$$want" ] || continue; \
				printf 'literal: %s\n' "$$want" >> "$$stdexp"; \
				if grep -F -q -- "$$want" "$$stdout"; then \
					printf 'literal: %s\n' "$$want" >> "$$sdact"; \
				else \
					printf 'literal: <MISSING> %s\n' "$$want" >> "$$sdact"; \
				fi; \
			done < "$$stdlit"; \
			while IFS= read -r want || [ -n "$$want" ]; do \
				[ -n "$$want" ] || continue; \
				printf 'regex: %s\n' "$$want" >> "$$stdexp"; \
				if grep -E -q -- "$$want" "$$stdout"; then \
					printf 'regex: %s\n' "$$want" >> "$$sdact"; \
				else \
					printf 'regex: <MISSING> %s\n' "$$want" >> "$$sdact"; \
				fi; \
			done < "$$stdre"; \
			if ! diff -u "$$stdexp" "$$sdact" > "$$stddiff"; then \
				echo "FAIL: $$tir (stdout expectation not found)"; \
				cat "$$stddiff"; \
				echo "       qemu stdout tail:"; tail -n 20 "$$stdout"; \
				echo "       qemu stderr tail:"; tail -n 20 "$$stderr"; \
				exit 1; \
			fi; \
			echo "PASS: $$tir"; \
			exit 0 \
		); \
		crc=$$?; \
		case "$$crc" in \
			0) pass=$$((pass+1)) ;; \
			2) skip=$$((skip+1)) ;; \
			*) fail=$$((fail+1)) ;; \
		esac; \
	done; \
	echo "-------------------------------------------------------------------"; \
	echo "tests/misc [$(TEST_ARCH)]: $$pass passed, $$fail failed, $$skip skipped"; \
	[ "$$fail" -eq 0 ]

# ============================================================================
# Sanitizers
#
#   make test-san                    # all suites, AddressSanitizer + UBSan
#   make test-llvm-ir-san            # only the LLVM-IR suite
#   make test-expand-tcg-ir-san      # only the expand_tcg_ir suite
#   make test-asm-san                # only the asm-snippet suite
#   make test-san SAN=msan           # MemorySanitizer (uninitialised reads)
#   make test-san SAN=ubsan          # undefined behaviour only (fastest)
#   make test-san ONLY=load_store    # filters work as usual
#   make test-san REPEAT=5           # 5 runs per case
#
# The sanitized binaries are built from the same sources into their own
# directory (.san/<san>/) with -O1, so the -O0 objects used by the normal
# build are left untouched.  Sanitizer reports go to stderr, which the test
# recipes already keep out of the file that is diffed against the golden, so
# a report never corrupts a comparison.
#
# Which sanitizer finds what:
#   asan  - out-of-bounds (heap/stack/global), use-after-free, double free,
#           invalid free.  Plus LSan for leaks when SAN_LEAKS=1.
#   ubsan - misaligned/invalid casts, signed overflow, null deref, ...
#   msan  - reads of uninitialised memory.  This is the one that matches
#           "the same input sometimes produces different output": an
#           uninitialised value feeding a branch or an address is the classic
#           cause.  Caveat below.
#
# MSan caveat: MemorySanitizer can only track uninitialised bits through code
# that was itself instrumented.  glibc is intercepted, but libstdc++/libc++
# (this tree links -lstdc++) and any pre-built LLVM libraries are not, so
# expect false positives originating inside them.  Either build those with
# -fsanitize=memory, or filter them with MSAN_OPTIONS / a suppression list.
# ============================================================================

SAN ?= asan
SAN_ERROR_EXIT ?= 99
SAN_OBJDIR := .san/$(SAN)

SAN_MAPPER  := $(SAN_OBJDIR)/tcg_mapper
SAN_PRINTER := $(SAN_OBJDIR)/tcg_printer

SAN_MAPPER_OBJS  := $(addprefix $(SAN_OBJDIR)/,$(MAPPER_OBJS))
SAN_PRINTER_OBJS := $(addprefix $(SAN_OBJDIR)/,$(PRINTER_OBJS))

# MSan is clang-only; ASan/UBSan work with either compiler.
ifeq ($(SAN),msan)
SAN_CC ?= clang
else
SAN_CC ?= gcc
endif

# Per-sanitizer flag sets.  These must be defined *before* SAN_CFLAGS /
# SAN_LDFLAGS below, which expand immediately (":=").
# -fsanitize=undefined is folded into the asan build: it is cheap and catches
# a different bug class.  Override SAN_FLAGS to tune.
SAN_FLAGS_asan    := -fsanitize=address,undefined -fno-omit-frame-pointer -fno-optimize-sibling-calls -fno-common
SAN_FLAGS_ubsan   := -fsanitize=undefined -fno-omit-frame-pointer
SAN_FLAGS_msan    := -fsanitize=memory -fsanitize-memory-track-origins=2 -fno-omit-frame-pointer -fPIE
# MSan additionally needs a PIE link; the others follow the toolchain default.
ifeq ($(SAN),msan)
SAN_LDFLAGS_EXTRA := -pie
else
SAN_LDFLAGS_EXTRA :=
endif
SAN_FLAGS         := $(SAN_FLAGS_$(SAN))

# Sanitized builds want at least -O1 (the manuals recommend -O1 as the
# practical trade-off); everything else from CFLAGS (include paths etc.) is
# kept as-is.
SAN_OPT     ?= -O1
SAN_CFLAGS  := $(subst -O0,$(SAN_OPT),$(CFLAGS)) $(SAN_FLAGS)
SAN_LDFLAGS := $(SAN_FLAGS)

# Leak detection is OFF by default: this tree links all of LLVM and glib, and
# LSan would drown the real findings in third-party "leaks".  Turn it on with
# SAN_LEAKS=1 once the noise is under control (and/or drop an lsan.supp next
# to the Makefile - it is picked up automatically when present).
ASAN_DETECT_LEAKS ?= $(if $(filter 1,$(SAN_LEAKS)),1,0)
LSAN_SUPP         ?= lsan.supp

# Runtime options.  Exported, so they reach the test recipes; harmless when
# running non-instrumented binaries.  Kept on single lines on purpose: a
# backslash-continuation inside a make variable becomes a space, which would
# corrupt the option string.
export ASAN_OPTIONS := detect_leaks=$(ASAN_DETECT_LEAKS):abort_on_error=0:exitcode=$(SAN_ERROR_EXIT):detect_stack_use_after_return=1:check_initialization_order=1:strict_string_checks=1:print_stacktrace=1
export UBSAN_OPTIONS := print_stacktrace=1:report_error_type=1
export MSAN_OPTIONS := exit_code=$(SAN_ERROR_EXIT):halt_on_error=0:print_stacktrace=1:keep_going=1
ifneq ($(wildcard $(LSAN_SUPP)),)
export LSAN_OPTIONS := suppressions=$(LSAN_SUPP):print_suppressions=0
endif

# --- sanitized binaries -----------------------------------------------------
$(SAN_OBJDIR):
	@mkdir -p "$(SAN_OBJDIR)"

$(SAN_OBJDIR)/%.o: %.c | $(SAN_OBJDIR) $(QEMU_CPU_SIZE_HDR) qemu-cpu-sizes-distance
	$(SAN_CC) $(SAN_CFLAGS) $(DEPFLAGS) -c $< -o $@

$(SAN_OBJDIR)/parser.tab.o: parser.tab.c lexer.yy.h
$(SAN_OBJDIR)/lexer.yy.o: lexer.yy.c lexer.yy.h

$(SAN_MAPPER): $(SAN_MAPPER_OBJS)
	$(SAN_CC) -o $@ $^ $(SAN_LDFLAGS) $(SAN_LDFLAGS_EXTRA) $(LDFLAGS) -lfl

$(SAN_PRINTER): $(SAN_PRINTER_OBJS)
	$(SAN_CC) -o $@ $^ $(SAN_LDFLAGS) $(SAN_LDFLAGS_EXTRA) $(LDFLAGS) -lfl

san-build: $(SAN_MAPPER) $(SAN_PRINTER)

# Sanity-check the chosen sanitizer before spending time on a build.
check-san:
	@case "$(SAN)" in \
	asan|ubsan|msan) ;; \
	*) echo "ERROR: SAN='$(SAN)' is not one of asan|ubsan|msan."; exit 1 ;; \
	esac
	@command -v $(SAN_CC) > /dev/null 2>&1 || { \
	echo "ERROR: compiler '$(SAN_CC)' not found (set SAN_CC=...)."; exit 1; \
	}
	@echo "sanitizer       : $(SAN)"
	@echo "compiler        : $(SAN_CC)"
	@echo "compile flags   : $(SAN_FLAGS)"
	@echo "link flags      : $(SAN_LDFLAGS) $(SAN_LDFLAGS_EXTRA)"
	@echo "binaries        : $(SAN_MAPPER) $(SAN_PRINTER)"
	@echo "error exit code : $(SAN_ERROR_EXIT)"
	@if [ "$(SAN)" = msan ]; then \
	echo ""; \
	echo "NOTE: MemorySanitizer needs every linked library instrumented too."; \
	echo "      glibc is intercepted, but libstdc++ and pre-built LLVM are not,"; \
	echo "      so expect false positives from inside them."; \
	fi

# --- sanitizer test entry points -------------------------------------------
# These just re-run the normal targets with the instrumented binaries, so
# ONLY=, TEST_ARCH= and REPEAT= keep working.
test-expand-tcg-ir-san: check-san $(SAN_PRINTER)
	@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) \
	TCG_PRINTER='$(SAN_PRINTER)' EXPAND_STDERR=separate \
	ONLY='$(ONLY)' REPEAT='$(REPEAT)' \
	test-expand-tcg-ir

test-llvm-ir-san: check-san $(SAN_MAPPER)
	@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) \
	TCG_MAPPER='$(SAN_MAPPER)' \
	ONLY='$(ONLY)' TEST_ARCH='$(TEST_ARCH)' REPEAT='$(REPEAT)' \
	test-llvm-ir

test-asm-san: check-san $(SAN_MAPPER)
	@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) \
	TCG_MAPPER='$(SAN_MAPPER)' \
	ONLY='$(ONLY)' TEST_ARCH='$(TEST_ARCH)' REPEAT='$(REPEAT)' \
	test-asm

# All three suites under the sanitizer; -k keeps the remaining suites running
# if one of them fails.
test-san: check-san $(SAN_MAPPER) $(SAN_PRINTER)
	@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) -k \
	TCG_MAPPER='$(SAN_MAPPER)' TCG_PRINTER='$(SAN_PRINTER)' \
	EXPAND_STDERR=separate \
	ONLY='$(ONLY)' TEST_ARCH='$(TEST_ARCH)' REPEAT='$(REPEAT)' \
	test

# Default: run all five suites against the plain binaries.
# Suites 4 and 5 skip themselves (rc=0) when their external QEMU/AOT tools
# are absent.
test: test-expand-tcg-ir test-llvm-ir test-asm test-helper test-misc

# ============================================================================
# Source coverage
#
#   make coverage                 # build + run all suites + write report
#   make cov-build                # only build the instrumented binaries
#   make cov-run                  # only run the suites (counts accumulate)
#   make coverage-report          # only (re)generate the report
#   make cov-reset                # drop accumulated counts, keep binaries
#   make coverage COV_RUN=0       # report from existing data, do not re-run
#
# gcc/gcov based.  --coverage makes every object emit a .gcno at compile time
# and a .gcda when the binary exits.  Crucially, counts ACCUMULATE across runs,
# so pushing the whole corpus through the binaries gives one merged picture
# with no extra merge step.  That is why cov-run can simply invoke the normal
# `test` target with the instrumented binaries, and why failures are tolerated
# (-k): a case that crashes or mismatches still contributed its counts.
#
# Reports go to ./coverage/.  Backend is picked in this order:
#   1. gcovr      -> HTML + text summary        (pip install gcovr)
#   2. lcov/genhtml -> HTML                     (dnf install lcov)
#   3. plain gcov -> per-file *.gcov text dumps (always available with gcc)
#
# Generated sources are excluded by default (they are machine written, so their
# coverage is noise): adjust with COV_EXCLUDE.
# ============================================================================

CC ?= gcc

COV_DIR   := .cov
COV_OUT   ?= coverage
COV_TITLE ?= tcg_mapper / tcg_printer coverage

COV_MAPPER       := $(COV_DIR)/tcg_mapper
COV_PRINTER      := $(COV_DIR)/tcg_printer
COV_MAPPER_OBJS  := $(addprefix $(COV_DIR)/,$(MAPPER_OBJS))
COV_PRINTER_OBJS := $(addprefix $(COV_DIR)/,$(PRINTER_OBJS))

# Coverage is most trustworthy at -O0 (with optimisation, lines get merged and
# the mapping back to source becomes fuzzy).  Everything else from CFLAGS -
# include paths in particular - is kept.
COV_CFLAGS  := $(filter-out -O%,$(CFLAGS)) -O0 -g --coverage
COV_LDFLAGS := --coverage

COV_RUN     ?= 1
COV_EXCLUDE ?= tests/ lexer.yy.c parser.tab.c helper_lookup.c

# Sources handed to plain gcov in the fallback path (one per object).
COV_SRC := $(sort $(patsubst $(COV_DIR)/%.o,%.c,$(COV_MAPPER_OBJS) $(COV_PRINTER_OBJS)))

# Which report generators exist on this machine.
GCOVR  := $(shell command -v gcovr 2>/dev/null)
LCOV   := $(shell command -v lcov 2>/dev/null)
GENHTML := $(shell command -v genhtml 2>/dev/null)

# --- instrumented binaries --------------------------------------------------
$(COV_DIR):
	@mkdir -p "$(COV_DIR)"

$(COV_DIR)/%.o: %.c | $(COV_DIR) $(QEMU_CPU_SIZE_HDR) qemu-cpu-sizes-distance
	$(CC) $(COV_CFLAGS) $(DEPFLAGS) -c $< -o $@

$(COV_DIR)/parser.tab.o: parser.tab.c lexer.yy.h
$(COV_DIR)/lexer.yy.o: lexer.yy.c lexer.yy.h

$(COV_MAPPER): $(COV_MAPPER_OBJS)
	$(CC) -o $@ $^ $(COV_LDFLAGS) $(LDFLAGS) -lfl

$(COV_PRINTER): $(COV_PRINTER_OBJS)
	$(CC) -o $@ $^ $(COV_LDFLAGS) $(LDFLAGS) -lfl

cov-build: $(COV_MAPPER) $(COV_PRINTER)

# --- run the suites with the instrumented binaries --------------------------
# -k so one failing suite does not stop the other; failures are expected and
# tolerated here, we want the counts either way.
cov-run: $(COV_MAPPER) $(COV_PRINTER)
	-@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) -k \
	TCG_MAPPER='$(COV_MAPPER)' TCG_PRINTER='$(COV_PRINTER)' \
	TEST_ARCH='$(TEST_ARCH)' ONLY='$(ONLY)' \
	test

# --- drop accumulated counts (binaries stay) --------------------------------
cov-reset:
	@rm -f $(COV_DIR)/*.gcda
	@echo "coverage counters reset ($(COV_DIR)/*.gcda removed)"

# --- report -----------------------------------------------------------------
coverage-report:
	@mkdir -p "$(COV_OUT)"
	@if [ -n "$(GCOVR)" ]; then \
	echo "generating report with gcovr -> $(COV_OUT)/index.html"; \
	$(GCOVR) --root . --object-directory "$(COV_DIR)" \
	$(foreach p,$(COV_EXCLUDE),--exclude '$(p)') \
	--html-details "$(COV_OUT)/index.html" \
	--html-title "$(COV_TITLE)" \
	--print-summary; \
	elif [ -n "$(LCOV)" ] && [ -n "$(GENHTML)" ]; then \
	echo "generating report with lcov/genhtml -> $(COV_OUT)/"; \
	info="$(COV_OUT)/coverage.info"; \
	$(LCOV) --directory "$(COV_DIR)" --capture --output-file "$$info"; \
	for p in $(COV_EXCLUDE); do \
	$(LCOV) --remove "$$info" "*$$p*" --output-file "$$info"; \
	done; \
	$(GENHTML) "$$info" --output-directory "$(COV_OUT)" --title "$(COV_TITLE)"; \
	else \
	echo "neither gcovr nor lcov/genhtml found - falling back to plain gcov."; \
	echo "  rich HTML:  pip install gcovr   (or)   dnf install lcov"; \
	echo "  text dumps: see $(CURDIR)/*.gcov"; \
	gcov -o "$(COV_DIR)" $(COV_SRC) 2>&1 | grep -E '^(File |Lines executed)' || true; \
	fi
	@echo "-------------------------------------------------------------------"
	@echo "coverage report : $(CURDIR)/$(COV_OUT)"

# --- one-shot ---------------------------------------------------------------
coverage:
	@if [ "$(COV_RUN)" = 1 ]; then \
	$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) cov-run; \
	else \
	echo "COV_RUN=0: reusing existing counters in $(COV_DIR)/"; \
	fi
	@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) coverage-report

# Convenience: try to open the HTML report in a browser.
coverage-open: coverage-report
	@url="$(CURDIR)/$(COV_OUT)/index.html"; \
	if [ -f "$$url" ]; then \
	echo "$$url"; \
	command -v xdg-open > /dev/null 2>&1 && xdg-open "$$url" || true; \
	else \
	echo "no HTML report at $$url (see *.gcov text dumps)"; \
	fi

.PHONY: all test test-expand-tcg-ir test-llvm-ir test-llvm-ir-update \
	test-san test-expand-tcg-ir-san test-llvm-ir-san san-build check-san \
	test-expand-tcg-ir-update \
	test-asm test-asm-update test-asm-san \
	test-helper $(HELPER_CASE_GOALS) \
	test-misc \
	coverage cov-build cov-run cov-reset coverage-report coverage-open \
	clean clean-all clean-local clean-qemu-source clean-template \
	qemu-cpu-sizes qemu-cpu-sizes-distance check-qemu-cpu-size-build \
	qemu-preprocess qemu-preprocess-tcg-runtime \
	qemu-preprocess-cc-helper qemu-preprocess-int-helper \
	qemu-preprocess-user-exec \
	templates \
	check-qemu-top copy-fpu-files prepare-fpu-helper prepend-softfloat \
	capture-command capture-command-fpu capture-command-tcg-runtime \
	capture-command-cc-helper capture-command-int-helper \
	capture-command-user-exec \
	preprocess-extract preprocess-extract-fpu preprocess-extract-tcg-runtime \
	preprocess-extract-cc-helper preprocess-extract-int-helper \
	preprocess-extract-user-exec

# ----------------------------------------------------------------------------
# Pull in the compiler-generated header dependency files (see DEPFLAGS above).
# -include rather than include: on a fresh checkout no .d exists yet, which is
# fine - the first build creates them and this make reads them next time.
# Targets in a .d file are the exact object paths, so prerequisites merge with
# the pattern rules above regardless of where in the file they are included.
# ----------------------------------------------------------------------------
ALL_DEPS := $(sort \
	$(COMMON_OBJS:.o=.d) $(MAPPER_OBJS:.o=.d) $(PRINTER_OBJS:.o=.d) \
	$(SAN_MAPPER_OBJS:.o=.d) $(SAN_PRINTER_OBJS:.o=.d) \
	$(COV_MAPPER_OBJS:.o=.d) $(COV_PRINTER_OBJS:.o=.d))
-include $(ALL_DEPS)
