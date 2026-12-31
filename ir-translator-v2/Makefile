LEX = flex
BISON = bison
ARCH_HOST := $(shell uname -m)
ARCH_TARGET := $(shell uname -m)
ifeq ($(ARCH_TARGET), aarch64)
	LLVM_PATH = /home/felix/Install/llvm
else ifeq ($(ARCH_TARGET), riscv64)
	LLVM_PATH = /home/felix/Install/llvm_riscv
endif
CFLAGS = -O2 -g -Wall -I/usr/include/glib-2.0 -I$(LLVM_PATH)/include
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
#   QEMU_BUILD - build directory (default: $(QEMU_TOP)/build)
#                        (default: $(QEMU_TOP)/crypto/aes.c)
#                        (default: $(QEMU_TOP)/crypto/clmul.c)
#   make qemu-preprocess QEMU_TOP=/home/felix/Github/qemu          # fpu_helper.c
#   make qemu-preprocess-tcg-runtime QEMU_TOP=/home/felix/Github/qemu
# ============================================================================

QEMU_BUILD ?= $(QEMU_TOP)/build
QEMU_CC ?= clang
QEMU_TARGET_LIST ?= x86_64-linux-user

QEMU_FPU_DIR := $(QEMU_TOP)/fpu
QEMU_TCG_DIR := $(QEMU_TOP)/target/i386/tcg
QEMU_FPU_HELPER := $(QEMU_TCG_DIR)/fpu_helper.c

define COPIED_INCS
$(foreach f,$(notdir $(wildcard $(QEMU_FPU_DIR)/*.inc)),$(QEMU_TCG_DIR)/$f)
endef

SOFTFLOAT_MARKER := $(QEMU_TCG_DIR)/.softfloat_prepended

QEMU_FPU_AES_SRC   ?= $(QEMU_TOP)/crypto/aes.c
QEMU_FPU_CLMUL_SRC ?= $(QEMU_TOP)/crypto/clmul.c

FPU_AES_SENTINEL   := IR-TRANSLATOR-V2-AES-APPENDED
FPU_CLMUL_SENTINEL := IR-TRANSLATOR-V2-CLMUL-APPENDED

# another source: add a ?= variable above and one quoted entry here - no recipe
FPU_APPEND_LIST := \
	'$(FPU_AES_SENTINEL)|$(QEMU_FPU_AES_SRC)' \
	'$(FPU_CLMUL_SENTINEL)|$(QEMU_FPU_CLMUL_SRC)'

PREPROCESSED_OBJ_FPU       := libqemu-$(QEMU_TARGET_LIST).a.p/target_i386_tcg_fpu_helper.c.o
PREPROCESSED_OBJ_TCG_RT    := libuser.a.p/accel_tcg_tcg-runtime.c.o
PREPROCESSED_OBJ_CC_HELPER := libqemu-$(QEMU_TARGET_LIST).a.p/target_i386_tcg_cc_helper.c.o
PREPROCESSED_OBJ_INT_HELPER := libqemu-$(QEMU_TARGET_LIST).a.p/target_i386_tcg_int_helper.c.o
PREPROCESSED_OBJ_USER_EXEC  := libuser.a.p/accel_tcg_user-exec.c.o

PREPROCESSED_OBJ := $(PREPROCESSED_OBJ_FPU)
PREPROCESSED_OUT := $(QEMU_BUILD)/$(PREPROCESSED_OBJ).E

BUILD_LOG := $(QEMU_BUILD)/fpu_helper_build.log

# ----------------------------------------------------------------------------
# Makefile name to pass to recursive $(MAKE) calls (test-san, cov-run, ...).
# MAKEFILE_LIST also contains every -include'd .d file, so $(lastword ...) is
# ----------------------------------------------------------------------------
TOP_MAKEFILE := $(firstword $(MAKEFILE_LIST))

# ----------------------------------------------------------------------------
# ----------------------------------------------------------------------------
DEPFLAGS ?= -MMD -MP -MF $(@:.o=.d) -MT $@
QEMU_CPU_SIZE_HDR := qemu_cpu_sizes.h

# Wall-clock limit on the FINAL qemu-x86_64 -plugin ... run of each end-to-end
# suite (helper / misc / x86_64-linux-user, incl. bisect trials). A guest/plugin
# dead loop would otherwise hang `make test` or a whole bisect search.
# GNU coreutils `timeout`: TERM at QEMU_TIMEOUT, KILL QEMU_TIMEOUT_KILL later.
# Set QEMU_TIMEOUT= (empty) to disable; `timeout` missing on PATH also disables
# with a note. Exit 124 is reported explicitly as FAIL instead of being treated
# as an ordinary guest exit status.
QEMU_TIMEOUT      ?= 10m
QEMU_TIMEOUT_KILL ?= 10s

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

# make needs an explicit rule for the header too.  The test keeps this cheap:
parser.tab.h: parser.tab.c
	@test -f "$@" || $(BISON) -d parser.y

helper_lookup.c: helpers.gperf
	gperf -t -L ANSI-C -N lookup_helper $^ > helper_lookup.c

# ----------------------------------------------------------------------------
#   make qemu-cpu-sizes QEMU_CPU_SIZE_BUILD=/path/to/qemu-build
# ----------------------------------------------------------------------------

GEN_SIZES_FLAGS ?=

qemu-cpu-sizes-distance:
	@if [ -f "$(QEMU_CPU_SIZE_HDR)" ] && \
	   ! grep -Eq '^[[:space:]]*#[[:space:]]*define[[:space:]]+DISTANCE_FROM_SSP_TO_ENV[[:space:]]+[0-9]+' \
	        "$(QEMU_CPU_SIZE_HDR)"; then \
		echo "NOTE: $(QEMU_CPU_SIZE_HDR) has no numeric DISTANCE_FROM_*_TO_ENV constants."; \
		echo "      Regenerate once with: make qemu-cpu-sizes QEMU_CPU_SIZE_BUILD=/path/to/qemu-build"; \
	fi

ifeq ($(wildcard qemu_cpu_sizes.h),)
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
# ============================================================================
HELPER_TMPL_DIR  := collect_helper_templates

qemu-preprocess: check-qemu-top $(QEMU_BUILD)/Makefile copy-fpu-files prepare-fpu-helper capture-command-fpu preprocess-extract-fpu
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_FPU).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_FPU).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

qemu-preprocess-tcg-runtime: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-tcg-runtime preprocess-extract-tcg-runtime
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_TCG_RT).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_TCG_RT).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

qemu-preprocess-cc-helper: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-cc-helper preprocess-extract-cc-helper
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_CC_HELPER).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_CC_HELPER).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

qemu-preprocess-int-helper: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-int-helper preprocess-extract-int-helper
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_INT_HELPER).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_INT_HELPER).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

qemu-preprocess-user-exec: check-qemu-top $(QEMU_BUILD)/Makefile capture-command-user-exec preprocess-extract-user-exec
	@echo "==================================================================="
	@echo "Preprocessed file ready: $(QEMU_BUILD)/$(PREPROCESSED_OBJ_USER_EXEC).E"
	cp $(QEMU_BUILD)/$(PREPROCESSED_OBJ_USER_EXEC).E $(HELPER_TMPL_DIR)/
	@echo "==================================================================="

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

copy-fpu-files:
	@mkdir -p $(QEMU_TCG_DIR)
	@for inc in $(call COPIED_INCS); do \
		base=$${inc##*/}; \
		cp -f "$(QEMU_FPU_DIR)/$$base" "$$inc"; \
		echo "copied: $(QEMU_FPU_DIR)/$$base -> $$inc"; \
	done

#   2. APPEND $(QEMU_TOP)/crypto/aes.c
#   3. APPEND $(QEMU_TOP)/crypto/clmul.c
#   * the prepend is guarded by $(SOFTFLOAT_MARKER),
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

prepend-softfloat: prepare-fpu-helper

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

preprocess-extract-tcg-runtime: capture-command-tcg-runtime
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_TCG_RT))
	$(eval _PP_LOG := $(BUILD_LOG_TCG_RT))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

preprocess-extract-cc-helper: capture-command-cc-helper
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_CC_HELPER))
	$(eval _PP_LOG := $(BUILD_LOG_CC))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

preprocess-extract-int-helper: capture-command-int-helper
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_INT_HELPER))
	$(eval _PP_LOG := $(BUILD_LOG_INT))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

preprocess-extract-user-exec: capture-command-user-exec
	$(eval _PP_OBJ := $(PREPROCESSED_OBJ_USER_EXEC))
	$(eval _PP_LOG := $(BUILD_LOG_USER_EXEC))
	cd $(QEMU_BUILD) && $(_PREPROCESS_SCRIPT)

$(BUILD_LOG): capture-command-fpu
capture-command: capture-command-fpu
preprocess-extract: preprocess-extract-fpu

# ============================================================================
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

$(ANTLR_PARSE_CLASS): $(ANTLR_JAR)
	@echo "Building Java extractor ($(ANTLR_PARSE_CLASS)) from *.g4 ..."
	@cd "$(HELPER_TMPL_PARSER)" && \
		java -jar "../../$(ANTLR_JAR)" *.g4 && \
		javac -cp ".:../../$(ANTLR_JAR)" *.java && \
		echo "Java extractor built."

# Every extract_helper.pl invocation (one per .o.E) must exit 0.  On failure
# abort BEFORE `rm -rf $(HELPER_TMPL_OUT)` so a good helper_templates/ is not
# replaced by a partial copy-up; extract.log keeps the script's own output.
templates: $(ANTLR_PARSE_CLASS) $(HELPER_TMPL_OUT)
	@if [ -z "$(PP_GLOB)" ]; then \
		echo "WARNING: no preprocessed files found under $(HELPER_TMPL_DIR)/"; \
		echo "Run a qemu-preprocess* target first to generate .E files."; \
	else \
		echo "Processing $(words $(PP_GLOB)) preprocessed file(s):"; \
		nex=0; \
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
			echo "=== extract_helper.pl $$pp ===" >> extract.log; \
			if ! perl "$(EXTRACTOR)" "$(HELPER_DEF)" "$$pp" "$$out" >> extract.log 2>&1; then \
				echo "ERROR: extract_helper.pl failed for $$pp (see extract.log)"; \
				tail -n 40 extract.log; \
				exit 1; \
			fi; \
			nex=$$((nex+1)); \
		done; \
		echo "extract_helper.pl: $$nex/$(words $(PP_GLOB)) extraction(s) exited normally"; \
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
		cp -f helper_jmp_ind.c $(HELPER_TMPL_OUT)/; \
		cp -f qemu_cpu_sizes.h $(HELPER_TMPL_OUT)/; \
		echo "Done. helper_templates ready in $(HELPER_TMPL_OUT)/."; \
	fi

$(HELPER_TMPL_OUT):
	@mkdir -p "$(HELPER_TMPL_OUT)"

# ============================================================================
# ============================================================================
clean: clean-qemu-source clean-local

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

clean-local:
	rm -f *.o parser.tab.* lexer.yy.* tcg_mapper tcg_printer helper_lookup.c tests/expand_tcg_ir/*.out collect_helper_templates/*.E collect_helper_templates/*.E.out collect_helper_templates/*.E.err
	rm -rf collect_helper_templates/*.o.E.helper_templates
	rm -rf tests/translate_to_llvm_ir/out
	rm -rf tests/translate_then_gen_asm_snippet/out
	rm -rf tests/helper/out
	rm -rf tests/misc/out
	rm -rf tests/x86_64-linux-user/out
	rm -rf .san .cov coverage
	rm -f *.gcda *.gcno *.gcov *.d
	rm -f tests/expand_tcg_ir/*.err tests/expand_tcg_ir/*.exp.tmp
	rm -f tests/translate_to_llvm_ir/*.ll.tmp
	rm -f qemu_cpu_sizes.h
	rm -f qemu_cpu_sizes.distance* qemu_cpu_sizes.h.distance.tmp

clean-template:
	rm -f helper_templates/*

clean-all: clean clean-template

# ============================================================================
# ============================================================================

# ----------------------------------------------------------------------------
# ----------------------------------------------------------------------------
TEST_DIR := tests/expand_tcg_ir
TIR_FILES := $(wildcard $(TEST_DIR)/*.tir)

ifeq ($(TCG_PRINTER),)
	TCG_PRINTER := ./tcg_printer
endif

ifeq ($(EXPAND_STDERR),separate)
EXPAND_ERRDEV = 2>"$$errlog"
else
EXPAND_ERRDEV = 2>&1
endif

ifeq ($(ONLY),)
EXPAND_TIR_CASES := $(TIR_FILES)
else
EXPAND_TIR_CASES := $(foreach f,$(TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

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

#   make test-expand-tcg-ir-update                 # all cases
#   make test-expand-tcg-ir-update ONLY=call       # only names containing "call"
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
#     tests/translate_to_llvm_ir/<name>.tir.$(TEST_ARCH).ll
#   make test                              # all four suites
#   make test-llvm-ir                      # only the LLVM-IR suite
#   make test-llvm-ir ONLY=load_store      # subset (substring of case name)
#   make test-llvm-ir TEST_ARCH=riscv64    # compare against another arch's copy
#   make test-llvm-ir-update               # (re)create goldens for THIS host
#   make test-llvm-ir-update ONLY=load_store
#   make test-llvm-ir LL_FILTER=           # compare byte-for-byte, no filtering
#   make test-expand-tcg-ir-update         # (re)create the .exp goldens
#   make test-expand-tcg-ir-update ONLY=call
#   make test REPEAT=5                     # each case 5x, catch flaky output
#   make test-san                          # same, under the sanitizer
#   make test-san SAN=msan REPEAT=3

# A .tir whose FIRST line is a directive comment, e.g.
#     ; -cf-parallel off
# makes this suite run that case's tcg_mapper with `-cf-parallel off`.
# Recognised prefix: LLVM_TIR_DIRECTIVE_PREFIX (default -cf-parallel). The
# directive is applied in BOTH test-llvm-ir and test-llvm-ir-update, so a
# golden is always recorded with the exact flags it is compared against.
#
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.ll
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.annotate.ll       <- raw
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.annotate.norm.ll  <- compared
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.golden.norm.ll    <- golden, filtered
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.run1.norm.ll
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.diff
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.mapper.err        <- sanitizer report
#   tests/translate_to_llvm_ir/out/$(TEST_ARCH)/<name>.annotate.err
# ----------------------------------------------------------------------------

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

# Leading-directive comment in a .tir -> extra tcg_mapper arguments for THAT
# case. Only line 1 is inspected; the captured text is restricted to a safe
# flag charset (no shell metacharacters) and appended verbatim to the mapper
# command. Set LLVM_TIR_DIRECTIVE_PREFIX= (empty) to disable the mechanism.
LLVM_TIR_DIRECTIVE_PREFIX ?= -cf-parallel

define LLVM_MAPPER_DIRECTIVE_SH
extra_mapper=""; \
	if [ -n "$(LLVM_TIR_DIRECTIVE_PREFIX)" ]; then \
		head_line=$$(head -n 1 "$$tir" 2>/dev/null); \
		directive=$$(printf '%s\n' "$$head_line" | sed -n 's/^[[:space:]]*;[[:space:]]*\($(LLVM_TIR_DIRECTIVE_PREFIX)[A-Za-z0-9_.=,/+[:space:]-]*\)[[:space:]]*$$/\1/p'); \
		if [ -n "$$directive" ]; then \
			extra_mapper="$$directive"; \
			echo "    tcg_mapper extra flags for $$name: $$extra_mapper (.tir head directive)"; \
		fi; \
	fi;
endef

#   make test-llvm-ir LL_FILTER=
#   make test-llvm-ir LL_FILTER='sed -E "s/!\"[^\"]*[Vv]ersion [^\"]*\"/!\"<COMPILER_VERSION>\"/g"'
LL_FILTER ?= sed -E 's/!"[^"]*[Vv]ersion [^"]*"/!"<COMPILER_VERSION>"/g'

ifeq ($(strip $(LL_FILTER)),)
LL_NORMALIZE := cat
else
LL_NORMALIZE := $(LL_FILTER)
endif

ifeq ($(TCG_MAPPER),)
	TCG_MAPPER := ./tcg_mapper
endif

ifeq ($(ONLY),)
LLVM_TIR_CASES := $(LLVM_TIR_FILES)
else
LLVM_TIR_CASES := $(foreach f,$(LLVM_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

REPEAT ?= 1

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
	@echo "head directives     : $(if $(strip $(LLVM_TIR_DIRECTIVE_PREFIX)),$(LLVM_TIR_DIRECTIVE_PREFIX) (per-.tir extra mapper flags),(disabled))"
	@echo "==================================================================="
	@rc=0; pass=0; fail=0; skip=0; unstable=0; \
	runs=$(REPEAT); \
	case "$$runs" in ''|*[!0-9]*) runs=1 ;; esac; \
	[ "$$runs" -ge 1 ] || runs=1; \
	for tir in $(LLVM_TIR_CASES); do \
	name=$$(basename "$$tir" .tir); \
	$(LLVM_MAPPER_DIRECTIVE_SH) \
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
	st=0; $(TCG_MAPPER) $(MAPPER_FLAGS) $$extra_mapper "$$tir" > "$$ll" 2> "$$errlog" || st=$$?; \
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

# The golden is stored AFTER $(LL_NORMALIZE) has run, i.e. with the compiler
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
	$(LLVM_MAPPER_DIRECTIVE_SH) \
	if $(TCG_MAPPER) $(MAPPER_FLAGS) $$extra_mapper "$$tir" > "$$ll" && \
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
# For each <name>.tir: tcg_mapper -d -> <name>.ll, opt -O2 -> <name>.ll.bc,
# llc -O2 -filetype=asm -> <name>.s, compared against
# <name>.tir.$(TEST_ARCH).s (fallback <name>.tir.s). llc emits by HOST triple,
# so goldens are arch-specific; `make test-asm-update` regenerates them.
# Missing golden -> SKIP. Middle products/diffs/errs live in out/$(TEST_ARCH)/.
# opt/llc default to $(LLVM_PATH)/bin/{opt,llc}; override OPT= LLC= and
# OPT_FLAGS= LLC_FLAGS=. ASM_FILTER= (applied on BOTH sides) can strip
# non-deterministic lines such as .file / .ident before the diff.
# Extra llc flags are per-case: LLC_EXTRA_<casename> ?= ... (or LLC_EXTRA_ALL).
# Changing a case's flag requires re-recording its golden.
# ONLY=, TEST_ARCH=, REPEAT=, test-asm-san all work as in suite 2.
# Arch-specific case exclusions: ASM_DISABLE_GLOBS_<arch> is a list of
# shell-style name globs (e.g. qemu_ld2_i128*); matching .tir files are
# removed from the case list BEFORE ONLY= filtering, so they are neither run
# nor recorded by test-asm-update. Set ASM_DISABLE_GLOBS_riscv64= (or
# ASM_DISABLE_GLOBS=) on the command line to re-enable them for debugging.
# ----------------------------------------------------------------------------

ASM_TIR_DIR    := tests/translate_then_gen_asm_snippet
ASM_ALL_TIR_FILES := $(sort $(wildcard $(ASM_TIR_DIR)/*.tir))
ASM_TIR_OUTDIR := $(ASM_TIR_DIR)/out/$(TEST_ARCH)

# These i128 load/store snippets are not supported by the riscv64 llc, so on
# that arch they must not be run (nor get a .riscv64.s golden recorded).
# `*` -> `%` because make's $(filter) uses % wildcards.
ASM_DISABLE_GLOBS_riscv64 ?= qemu_ld2_i128* qemu_st2_i128*
ASM_DISABLE_GLOBS ?= $(ASM_DISABLE_GLOBS_$(TEST_ARCH))
ASM_DISABLED_TIR_FILES := $(sort $(foreach f,$(ASM_ALL_TIR_FILES),\
	$(foreach p,$(ASM_DISABLE_GLOBS),\
		$(if $(filter $(subst *,%,$(p)),$(basename $(notdir $f))),$f))))
ASM_TIR_FILES := $(filter-out $(ASM_DISABLED_TIR_FILES),$(ASM_ALL_TIR_FILES))

OPT ?= $(LLVM_PATH)/bin/opt
LLC ?= $(LLVM_PATH)/bin/llc

OPT_FLAGS  ?= -O2
LLC_FLAGS  ?= -O2 -filetype=asm --verify-machineinstrs -riscv-v-vector-bits-min=128 -riscv-v-vector-bits-max=256

#   make test-asm ASM_FILTER='sed -E "/^\s*\.file\s+\"/d"'
ASM_FILTER ?=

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

LLC_EXTRA_ALL ?=

#   make test-asm LLC_EXTRA_divs2_i64=
#   make test-asm LLC_EXTRA_divs2_i64='--qemu-aot-env-reg=other'

ASM_CASE_NAMES := $(basename $(notdir $(ASM_TIR_FILES)))
# time (the name is only known then, so it cannot be a plain $(...) lookup).
ASM_LLC_EXTRA_CASES := $(foreach n,$(ASM_CASE_NAMES),$(if $(LLC_EXTRA_$(n)),$(n)))

# $(foreach ...) make would treat that paren as the one closing the foreach
# (leaving the body as just $(n) and the flags empty).  The if-chain has no
define ASM_LLC_EXTRA_SH
extra_llc="$(LLC_EXTRA_ALL)"; \
$(foreach n,$(ASM_LLC_EXTRA_CASES),if [ "$$name" = "$(n)" ]; then extra_llc="$$extra_llc $(LLC_EXTRA_$(n))"; fi;)
endef

ifeq ($(ONLY),)
ASM_TIR_CASES := $(ASM_TIR_FILES)
else
ASM_TIR_CASES := $(foreach f,$(ASM_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

test-asm: $(TCG_MAPPER)
	@mkdir -p "$(ASM_TIR_OUTDIR)"
	@if [ -z "$(ASM_TIR_CASES)" ]; then \
		echo "No .tir case found under $(ASM_TIR_DIR)/"; \
		if [ -n "$(strip $(ASM_DISABLED_TIR_FILES))" ]; then \
			echo "  ($(words $(ASM_DISABLED_TIR_FILES)) case(s) disabled for TEST_ARCH=$(TEST_ARCH): $(notdir $(ASM_DISABLED_TIR_FILES)))"; \
		fi; \
		exit 0; \
	fi
	@echo "==================================================================="
	@echo "translate_then_gen_asm_snippet: $(words $(ASM_TIR_CASES)) case(s), TEST_ARCH=$(TEST_ARCH)"
	@echo "arch-disabled cases   : $(words $(ASM_DISABLED_TIR_FILES)) (globs: $(if $(strip $(ASM_DISABLE_GLOBS)),$(strip $(ASM_DISABLE_GLOBS)),(none)))"
	@if [ -n "$(strip $(ASM_DISABLED_TIR_FILES))" ]; then \
		echo "  excluded: $(notdir $(ASM_DISABLED_TIR_FILES))"; \
	fi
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

#   make test-asm-update                   # all cases
#   make test-asm-update ONLY=example      # only names containing "example"
test-asm-update: $(TCG_MAPPER)
	@mkdir -p "$(ASM_TIR_OUTDIR)"
	@echo "translate_then_gen_asm_snippet update: $(words $(ASM_TIR_CASES)) case(s), TEST_ARCH=$(TEST_ARCH); disabled: $(words $(ASM_DISABLED_TIR_FILES))"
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
# Shared AOT staging for suites 4/5. Callers set these shell vars first:
#   $name $tir $scratch $outdir $fail_rc $link_obj $example $maps_tool
# $example is the SOURCE path; it is always copied to $scratch/example, the
# fixed name the qemu invocation and $(HELPER_AOT_PRE)/$(HELPER_AOT_IMAGE) use.
# This allows a per-case example source (e.g. example.helper_ld_i128) without
# changing the rest of the pipeline.
#   $mapper_args $mapper_note (non-empty note => print "tcg_mapper extra flags")
# Leaves $pre and $log set for the qemu invocation that follows.
define AOT_STAGE
rm -rf "$$scratch"; mkdir -p "$$scratch"; \
if ! cp -f "$$tir" "$$scratch/" 2> "$$outdir/$$name.cp.err"; then \
	echo "FAIL: $$tir (could not stage .tir into scratch)"; exit $$fail_rc; \
fi; \
if [ -n "$$mapper_note" ]; then echo "    tcg_mapper extra flags: $$mapper_note"; fi; \
if ! $(TCG_MAPPER) $$mapper_args "$$scratch/$$name.tir" > "$$outdir/$$name.mapper.out" 2> "$$outdir/$$name.mapper.err"; then \
	echo "FAIL: $$tir (tcg_mapper - see $$outdir/$$name.mapper.err)"; \
	tail -n 20 "$$outdir/$$name.mapper.err"; exit $$fail_rc; \
fi; \
if ! $$link_obj "$$scratch" > "$$outdir/$$name.link.out" 2> "$$outdir/$$name.link.err"; then \
	echo "FAIL: $$tir (native_link_obj.pl - see $$outdir/$$name.link.err)"; \
	tail -n 20 "$$outdir/$$name.link.err"; exit $$fail_rc; \
fi; \
if ! cp -f "$$example" "$$scratch/example" 2> "$$outdir/$$name.example.err"; then \
	echo "FAIL: $$tir (could not stage example)"; exit $$fail_rc; \
fi; \
pre="$$scratch/$(HELPER_AOT_PRE)"; \
if [ ! -f "$$pre" ]; then \
	echo "FAIL: $$tir (native_link_obj.pl did not produce $$pre)"; \
	echo "       files in scratch:"; ls -l "$$scratch"; \
	tail -n 20 "$$outdir/$$name.link.err"; exit $$fail_rc; \
fi; \
if ! $$maps_tool "$$pre" -o "$$scratch/$(HELPER_AOT_IMAGE)" > "$$outdir/$$name.maps.out" 2> "$$outdir/$$name.maps.err"; then \
	echo "FAIL: $$tir (elf_add_maps - see $$outdir/$$name.maps.err)"; \
	tail -n 20 "$$outdir/$$name.maps.err"; exit $$fail_rc; \
fi; \
if [ ! -f "$$scratch/$(HELPER_AOT_IMAGE)" ]; then \
	echo "FAIL: $$tir (elf_add_maps did not produce $(HELPER_AOT_IMAGE))"; \
	tail -n 20 "$$outdir/$$name.maps.err"; exit $$fail_rc; \
fi; \
log="$$scratch/aot.log";
endef

# ----------------------------------------------------------------------------
# Suite 4: tests/helper  (end-to-end helper execution under qemu-x86_64)
# Each <name>.tir has a stable <name>.exp, so there is NO *-update target here.
# Per case, in its OWN scratch dir (this is what makes -j safe):
#     cp <name>.tir scratch/<name>/ ; tcg_mapper -c scratch/<name>/<name>.tir
#     native_link_obj.pl scratch/<name>
#     cp <example source> scratch/<name>/example   (default tests/helper/example)
#     elf_add_maps .../example.aot.pre -o .../example.aot
#     stdbuf -o 0 -e 0 qemu-x86_64 -d aot -D .../aot.log \
#         -plugin <qemu folder>/contrib/plugins/libdump_cpustate.so .../example
# Cases run in PARALLEL via a recursive make -j$(HELPER_JOBS), one phony goal
# per .tir; each writes <name>.log and <name>.status, printed by the parent in
# sorted order. HELPER_JOBS=1 serialises; an outer -jN jobserver is reused.
# qemu-user returns the GUEST's exit status, which is routinely non-zero here:
# the authoritative signal is what .exp asks for, NOT the process status
# (saved to <name>.qemu.exitcode). HELPER_QEMU_STRICT=1 restores strict check.
# .exp register syntax (dump's LAST line containing FUNC= is used):
#     XMM3:$0xc787c686c585c484c383c282c181c080
#     <REG>:$0x<hex>  /  <REG>=<hex>   ; blank lines and # comments ignored
# The dump prints vectors as <low 8 bytes>-<high 8 bytes>; the checker swaps
# the halves before comparing. Tokens are normalised: $/0x prefix stripped, hex
# lowercased, leading zeros dropped. Both sides become <REG>=<value> files and
# are diff -u'd.
# .exp stderr directives (case-insensitive; <text> is verbatim, NOT hex-normalised):
#     STDERR:<text> | STDERR_LITERAL:<text> | STDERR_CONTAINS:<text>
#                            literal substring (grep -F)
#     STDERR_REGEX:<ere> | STDERR_RE:<ere>   POSIX ERE line match (grep -E)
#     qemu:<text>       bare message, shorthand for STDERR:qemu:<text>
# Matching source is <name>.qemu.all (= qemu.err + qemu.out). All directives
# must match (AND). A .exp MAY MIX register and STDERR lines (both checked).
# With no register lines, aot.log / FUNC= dump is NOT required. A .exp with
# neither kind is a FAIL, not a vacuous pass.
#     e.g. STDERR:qemu: uncaught target signal 8 (Floating point exception) - core dumped
# Defaults/overrides (ordinary make variables, inherited by test-san/coverage):
#   HELPER_MAPPER_FLAGS=-c   STRESS_EXCEPTION=0|1 (adds --stress-exception=on)
#   HELPER_QEMU_PLUGIN (derived from HELPER_QEMU's own folder; = to disable)
#   HELPER_QEMU_STDBUF='stdbuf -o 0 -e 0'   HELPER_DISABLE_CORE=1|0
#   HELPER_QEMU_STRICT=0|1   HELPER_JOBS=min(nproc,8)   ONLY=<substring>
#   HELPER_EXAMPLE_<case>=<path>  per-case example ELF (staged as "example"):
#       helper_ld_i128 -> tests/helper/example.helper_ld_i128
#       helper_st_i128 -> tests/helper/example.helper_st_i128
#       helper_atomic_cmpxchgo_{be,le}[_fail] -> example.helper_atomic_cmpxchgo_{be,le}[_fail]
#       helper_exit_atomic -> example.helper_exit_atomic
# Arch-specific case exclusions: HELPER_DISABLE_GLOBS_<arch> is a list of
# shell-style name globs; matching .tir files are removed from the case list
# BEFORE ONLY= filtering, so no case goal, per-case example prerequisite,
# stderr-scenario count or banner entry is produced for them on that arch.
# Set HELPER_DISABLE_GLOBS_riscv64= (or HELPER_DISABLE_GLOBS=) to re-enable.
# Cases with STDERR:/qemu: expectations run qemu in a subshell with ulimit -c 0
# (temporary; keeps the rest of the process tree's limit untouched).
# ----------------------------------------------------------------------------

HELPER_DIR       := tests/helper
HELPER_ALL_TIR_FILES := $(sort $(wildcard $(HELPER_DIR)/*.tir))
HELPER_OUT       := $(HELPER_DIR)/out

# These LE cmpxchgo helper cases are not run on riscv64. `*` -> `%` because
# make's $(filter) uses % wildcards; filtering here keeps every derived list
# (HELPER_CASES / HELPER_CASE_GOALS / HELPER_EXAMPLE_LIST / ...) consistent.
HELPER_DISABLE_GLOBS_riscv64 ?= helper_atomic_cmpxchgo_le*
HELPER_DISABLE_GLOBS ?= $(HELPER_DISABLE_GLOBS_$(TEST_ARCH))
HELPER_DISABLED_TIR_FILES := $(sort $(foreach f,$(HELPER_ALL_TIR_FILES),\
	$(foreach p,$(HELPER_DISABLE_GLOBS),\
		$(if $(filter $(subst *,%,$(p)),$(basename $(notdir $f))),$f))))
HELPER_TIR_FILES := $(filter-out $(HELPER_DISABLED_TIR_FILES),$(HELPER_ALL_TIR_FILES))
HELPER_SCRATCH   := $(HELPER_OUT)/scratch

HELPER_EXAMPLE       ?= $(HELPER_DIR)/example

# Per-case example ELF. For case <name>, define HELPER_EXAMPLE_<name>; it is
# staged into scratch as "example" (the name qemu runs), so no other part of
# the pipeline changes. Add more cases here or override on the command line:
#   make test-helper HELPER_EXAMPLE_helper_foo=tests/helper/example.foo
# Set HELPER_EXAMPLE_<name>= (empty) to fall back to $(HELPER_EXAMPLE).
HELPER_EXAMPLE_helper_ld_i128 ?= $(HELPER_DIR)/example.helper_ld_i128
HELPER_EXAMPLE_helper_st_i128 ?= $(HELPER_DIR)/example.helper_st_i128
# The cmpxchgo _fail variants each have their OWN guest executable (the
# expected-failure behaviour is built into that ELF, not just into .tir/.exp).
HELPER_EXAMPLE_helper_atomic_cmpxchgo_be      ?= $(HELPER_DIR)/example.helper_atomic_cmpxchgo_be
HELPER_EXAMPLE_helper_atomic_cmpxchgo_be_fail ?= $(HELPER_DIR)/example.helper_atomic_cmpxchgo_be_fail
HELPER_EXAMPLE_helper_atomic_cmpxchgo_le      ?= $(HELPER_DIR)/example.helper_atomic_cmpxchgo_le
HELPER_EXAMPLE_helper_atomic_cmpxchgo_le_fail ?= $(HELPER_DIR)/example.helper_atomic_cmpxchgo_le_fail
HELPER_EXAMPLE_helper_exit_atomic ?= $(HELPER_DIR)/example.helper_exit_atomic
HELPER_LINK_OBJ      ?= ./scripts/native_link_obj.pl
HELPER_ELF_ADD_MAPS  ?= ./tools/elf_add_maps
HELPER_QEMU          ?= /home/felix/Build/qemu/qemu-x86_64

# selects the plugin from the same QEMU build.  `$(dir ...)` keeps a trailing
# slash, and `$(patsubst %/,%,...)` strips it; a bare `qemu-x86_64` (PATH
HELPER_QEMU_DIR      := $(patsubst %/,%,$(dir $(HELPER_QEMU)))
HELPER_QEMU_PLUGIN   ?= $(HELPER_QEMU_DIR)/contrib/plugins/libdump_cpustate.so
#   make test-helper HELPER_QEMU_PLUGIN=
#   make test-helper HELPER_QEMU_PLUGIN=/some/where/libdump_cpustate.so

#   make test-helper HELPER_DISABLE_CORE=0      # leave system setting intact
HELPER_DISABLE_CORE      ?= 1
HELPER_DISABLE_CORE_OFF  := 0 off no false OFF NO FALSE Off No False
HELPER_DISABLE_CORE_FLAG := $(if $(filter-out $(HELPER_DISABLE_CORE_OFF),$(strip $(HELPER_DISABLE_CORE))),1,0)

#   make test-helper HELPER_QEMU_STDBUF=                    # disable
#   make test-helper 'HELPER_QEMU_STDBUF=stdbuf -o L -e L'  # line buffered
HELPER_QEMU_STDBUF   ?= stdbuf -o 0 -e 0

HELPER_AOT_PRE       ?= example.aot.pre
HELPER_AOT_IMAGE     ?= example.aot

HELPER_QEMU_STRICT ?= 0

#   make test-helper                              # -c
#   make test-helper HELPER_MAPPER_FLAGS=          # no flags at all
#   make test-helper HELPER_MAPPER_FLAGS='-c -v'   # -c plus your own flags
# NOTE: this suite never uses $(MAPPER_FLAGS) (-d); that belongs to suites 2/3.
HELPER_MAPPER_FLAGS ?= -c

#   make test-helper STRESS_EXCEPTION=1      # recommended
#   make test-helper STRESS_EXCEPTION=on     # also accepted (yes/true too)
#   make test-helper STRESS_EXCEPTION=0      # explicit off (off/no/false too)
STRESS_EXCEPTION       ?= 0
STRESS_EXCEPTION_OFF   := 0 off no false OFF NO FALSE Off No False
STRESS_EXCEPTION_FLAG  := $(if $(filter-out $(STRESS_EXCEPTION_OFF),$(strip $(STRESS_EXCEPTION))),--stress-exception=on,)

ifeq ($(ONLY),)
HELPER_CASES := $(HELPER_TIR_FILES)
else
HELPER_CASES := $(foreach f,$(HELPER_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

# ----------------------------------------------------------------------------
# ----------------------------------------------------------------------------
HELPER_JOBS ?= $(shell n=$$(nproc 2>/dev/null || echo 4); if [ "$$n" -gt 8 ]; then echo 8; elif [ "$$n" -lt 1 ]; then echo 1; else echo "$$n"; fi)

HELPER_CASE_NAMES := $(basename $(notdir $(HELPER_CASES)))
HELPER_CASE_GOALS := $(addprefix helper-case-,$(HELPER_CASE_NAMES))
# Effective example sources for the selected cases (prereq check), and the
# active overrides (banner).  Computed from HELPER_CASE_NAMES so ONLY= applies.
HELPER_EXAMPLE_LIST := $(sort $(foreach n,$(HELPER_CASE_NAMES),	$(if $(strip $(HELPER_EXAMPLE_$(n))),$(HELPER_EXAMPLE_$(n)),$(HELPER_EXAMPLE))))
HELPER_EXAMPLE_OVERRIDES := $(foreach n,$(HELPER_CASE_NAMES),	$(if $(strip $(HELPER_EXAMPLE_$(n))),$(n)=$(HELPER_EXAMPLE_$(n))))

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
	outdir="$(HELPER_OUT)"; fail_rc=0; \
	link_obj="$(HELPER_LINK_OBJ)"; \
	example="$(if $(strip $(HELPER_EXAMPLE_$*)),$(HELPER_EXAMPLE_$*),$(HELPER_EXAMPLE))"; \
	echo "    example: $$example"; \
	maps_tool="$(HELPER_ELF_ADD_MAPS)"; \
	mapper_args="$(strip $(HELPER_MAPPER_FLAGS) $(STRESS_EXCEPTION_FLAG))"; \
	mapper_note="$$mapper_args"; \
	$(AOT_STAGE) \
	qemu_plugin="$(HELPER_QEMU_PLUGIN)"; \
	if [ -n "$$qemu_plugin" ]; then qemu_plugin_args="-plugin $$qemu_plugin"; else qemu_plugin_args=""; fi; \
	qemu_prefix="$(HELPER_QEMU_STDBUF)"; \
	if [ -n "$$qemu_prefix" ] && ! command -v stdbuf >/dev/null 2>&1; then \
		echo "       note: stdbuf not found; running qemu with default buffering"; \
		qemu_prefix=""; \
	fi; \
	tmo=""; \
	if [ -n "$(QEMU_TIMEOUT)" ]; then \
		if command -v timeout >/dev/null 2>&1; then \
			tmo="timeout -k $(QEMU_TIMEOUT_KILL) $(QEMU_TIMEOUT)"; \
		else \
			echo "       note: timeout not found; running qemu without a time limit"; \
		fi; \
	fi; \
	qrc=0; \
	( \
		if [ "$$no_core" = 1 ]; then ulimit -c 0; fi; \
		exec $$tmo $$qemu_prefix $(HELPER_QEMU) -d aot -D "$$log" $$qemu_plugin_args "$$scratch/example" \
	) > "$(HELPER_OUT)/$$name.qemu.out" 2> "$(HELPER_OUT)/$$name.qemu.err" || qrc=$$?; \
	echo "$$qrc" > "$(HELPER_OUT)/$$name.qemu.exitcode"; \
	if [ "$$qrc" -eq 124 ]; then \
		echo "FAIL: $$tir (qemu-x86_64 timed out after $(QEMU_TIMEOUT) - see $(HELPER_OUT)/$$name.qemu.err)"; \
		tail -n 20 "$(HELPER_OUT)/$$name.qemu.err"; \
		exit 0; \
	fi; \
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

# `make -n` would normally STILL execute a line containing $(MAKE) (in dry-run
test-helper: $(TCG_MAPPER)
	@if [ -n "$(findstring n,$(filter-out --%,$(firstword $(MAKEFLAGS))))" ]; then \
		echo "tests/helper: dry run (-n); skipping $(words $(HELPER_CASES)) case(s)"; \
		exit 0; \
	fi; \
	if [ -z "$(strip $(HELPER_CASES))" ]; then \
		echo "No .tir case found under $(HELPER_DIR)/"; \
		if [ -n "$(strip $(HELPER_DISABLED_TIR_FILES))" ]; then \
			echo "  ($(words $(HELPER_DISABLED_TIR_FILES)) case(s) disabled for TEST_ARCH=$(TEST_ARCH): $(notdir $(HELPER_DISABLED_TIR_FILES)))"; \
		fi; \
		exit 0; \
	fi; \
	missing=""; \
	for p in $(foreach p,$(HELPER_EXAMPLE_LIST),"$(p)") "$(HELPER_LINK_OBJ)" "$(HELPER_ELF_ADD_MAPS)" "$(HELPER_QEMU)"; do \
		[ -e "$$p" ] || missing="$$missing $$p"; \
	done; \
	if [ -n "$(HELPER_QEMU_PLUGIN)" ] && [ ! -e "$(HELPER_QEMU_PLUGIN)" ]; then \
		missing="$$missing $(HELPER_QEMU_PLUGIN)"; \
	fi; \
	if [ -n "$$missing" ]; then \
		echo "SKIP: tests/helper - missing prerequisite(s):$$missing"; \
		echo "      override with HELPER_EXAMPLE= HELPER_EXAMPLE_<case>= HELPER_LINK_OBJ= HELPER_ELF_ADD_MAPS= HELPER_QEMU= HELPER_QEMU_PLUGIN="; \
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
	echo "arch-disabled cases   : $(words $(HELPER_DISABLED_TIR_FILES)) (globs: $(if $(strip $(HELPER_DISABLE_GLOBS)),$(strip $(HELPER_DISABLE_GLOBS)),(none)))"; \
	if [ -n "$(strip $(HELPER_DISABLED_TIR_FILES))" ]; then \
		echo "  excluded: $(notdir $(HELPER_DISABLED_TIR_FILES))"; \
	fi; \
	echo "stderr-scenario cases : $$stderr_cases (STDERR:/qemu: in .exp)"; \
	echo "example overrides     : $(if $(strip $(HELPER_EXAMPLE_OVERRIDES)),$(strip $(HELPER_EXAMPLE_OVERRIDES)),(none))"; \
	echo "elf_add_maps          : $(HELPER_ELF_ADD_MAPS)"; \
	echo "aot image             : $(HELPER_AOT_PRE) -> $(HELPER_AOT_IMAGE)"; \
	echo "qemu                  : $(HELPER_QEMU)"; \
	echo "qemu plugin           : $(if $(strip $(HELPER_QEMU_PLUGIN)),$(HELPER_QEMU_PLUGIN),(none))"; \
	echo "stdio wrapper         : $(if $(strip $(HELPER_QEMU_STDBUF)),$(HELPER_QEMU_STDBUF),(none))"; \
	echo "qemu timeout          : $(if $(strip $(QEMU_TIMEOUT)),$(QEMU_TIMEOUT) (-k $(QEMU_TIMEOUT_KILL)),(none))"; \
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
# Suite 5: tests/misc  (end-to-end counter check via qemu-x86_64 stderr)
# <name>.tir + <name>.exp, same AOT pipeline as suite 4 (see AOT_STAGE below),
# but tcg_mapper -c enables counters and the -plugin prints them on STDERR,
# which is therefore the authoritative result compared against the .exp.
# No *-update target; expectation is stable.
# .exp has TWO forms, auto-selected (MISC_STDOUT_EXACT=1|0 forces one):
#   (a) EXACT OUTPUT (no directives): every non-blank, non-comment line is the
#       expected stderr, in order; diff -u against <name>.qemu.err.
#       Trailing CR/blanks and BLANK LINES anywhere are ignored on both sides
#       (MISC_STDOUT_IGNORE_BLANK=0 makes blank lines significant); leading
#       indentation is preserved. This is the form counter.exp uses.
#   (b) STDERR:<text> / STDERR_LITERAL: / STDERR_CONTAINS:  literal substring
#       STDERR_REGEX:<ere> / STDERR_RE:                    POSIX ERE line match
#       Old STDOUT:/STDOUT_* names are accepted as aliases for compatibility.
#       All directives must match (AND); other lines ignored in this mode.
# qemu exits non-zero by design; only recorded in <name>.qemu.exitcode unless
# MISC_QEMU_STRICT=1. stdbuf -e 0 -o 0 guarantees the redirected stderr file
# gets the messages before qemu disappears.
# Overrides (ordinary make variables, inherited by test-san/coverage):
#   MISC_MAPPER_FLAGS=-c   MISC_QEMU=$(HELPER_QEMU)
#   MISC_QEMU_PLUGIN (derived from MISC_QEMU's folder; = disables -plugin)
#   MISC_QEMU_STDBUF='stdbuf -e 0 -o 0'   MISC_QEMU_STRICT=0|1
#   MISC_EXAMPLE=$(HELPER_DIR)/example   ONLY=<substring>
# Artifacts under tests/misc/out/: scratch/<name>/, <name>.qemu.{out,err},
# <name>.qemu.exitcode, <name>.{mapper,link,maps,cp,example}.{out,err},
# <name>.stderr.{lit,re,exact,exp.norm,act.norm,diff}.
# ----------------------------------------------------------------------------

MISC_DIR        := tests/misc
MISC_TIR_FILES  := $(sort $(wildcard $(MISC_DIR)/*.tir))
MISC_OUT        := $(MISC_DIR)/out
MISC_SCRATCH    := $(MISC_OUT)/scratch

MISC_EXAMPLE        ?= $(HELPER_DIR)/example
MISC_LINK_OBJ       ?= ./scripts/native_link_obj.pl
MISC_ELF_ADD_MAPS   ?= ./tools/elf_add_maps
MISC_QEMU           ?= $(HELPER_QEMU)
MISC_QEMU_STRICT    ?= 0

MISC_MAPPER_FLAGS   ?= -c

MISC_STDOUT_EXACT   ?= auto

MISC_STDOUT_IGNORE_BLANK ?= 1
MISC_IGNORE_BLANK_OFF    := 0 off no false OFF NO FALSE Off No False
MISC_DROP_BLANK_FLAG     := $(if $(filter-out $(MISC_IGNORE_BLANK_OFF),$(strip $(MISC_STDOUT_IGNORE_BLANK))),1,0)

MISC_QEMU_DIR       := $(patsubst %/,%,$(dir $(MISC_QEMU)))
MISC_QEMU_PLUGIN    ?= $(MISC_QEMU_DIR)/contrib/plugins/libdump_cpustate.so

MISC_QEMU_STDBUF    ?= stdbuf -e 0 -o 0

ifeq ($(ONLY),)
MISC_CASES := $(MISC_TIR_FILES)
else
MISC_CASES := $(foreach f,$(MISC_TIR_FILES),\
	$(if $(findstring $(ONLY),$(basename $(notdir $f))),$f))
endif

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
	echo "qemu timeout          : $(if $(strip $(QEMU_TIMEOUT)),$(QEMU_TIMEOUT) (-k $(QEMU_TIMEOUT_KILL)),(none))"; \
	echo "result source         : qemu stderr ($(MISC_OUT)/<name>.qemu.err)"; \
	echo "exact blank lines     : $(if $(filter 1,$(MISC_DROP_BLANK_FLAG)),ignored in diff,significant)"; \
	echo "==================================================================="; \
	qemu_prefix="$(MISC_QEMU_STDBUF)"; \
	if [ -n "$$qemu_prefix" ] && ! command -v stdbuf >/dev/null 2>&1; then \
		echo "       note: stdbuf not found; running qemu with default buffering"; \
		qemu_prefix=""; \
	fi; \
	qemu_plugin="$(MISC_QEMU_PLUGIN)"; \
	if [ -n "$$qemu_plugin" ]; then qemu_plugin_args="-plugin $$qemu_plugin"; else qemu_plugin_args=""; fi; \
	tmo=""; \
	if [ -n "$(QEMU_TIMEOUT)" ]; then \
		if command -v timeout >/dev/null 2>&1; then \
			tmo="timeout -k $(QEMU_TIMEOUT_KILL) $(QEMU_TIMEOUT)"; \
		else \
			echo "       note: timeout not found; running qemu without a time limit"; \
		fi; \
	fi; \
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
			stdlit="$(MISC_OUT)/$$name.stderr.lit"; \
			stdre="$(MISC_OUT)/$$name.stderr.re"; \
			exact="$(MISC_OUT)/$$name.stderr.exact"; \
			stdexp="$(MISC_OUT)/$$name.stderr.exp.norm"; \
			sdact="$(MISC_OUT)/$$name.stderr.act.norm"; \
			stddiff="$(MISC_OUT)/$$name.stderr.diff"; \
			: > "$$stdlit"; : > "$$stdre"; : > "$$exact"; \
			n=0; nb=0; \
			while IFS= read -r raw || [ -n "$$raw" ]; do \
				raw=$$(printf '%s' "$$raw" | sed 's/\r$$//'); \
				line=$$(printf '%s' "$$raw" | sed 's/^[[:space:]]*//; s/[[:space:]]*$$//'); \
				case "$$line" in ''|\#*) continue ;; esac; \
				key=$${line%%:*}; \
				key_up=$$(printf '%s' "$$key" | sed 's/[[:space:]]//g' | tr 'a-z' 'A-Z'); \
				case "$$key_up" in \
					STDERR|STDERR_LITERAL|STDERR_CONTAINS|STDERR_REGEX|STDERR_RE|\
					STDOUT|STDOUT_LITERAL|STDOUT_CONTAINS|STDOUT_REGEX|STDOUT_RE) \
						want=$${line#*:}; \
						want=$$(printf '%s' "$$want" | sed 's/^[[:space:]]*//; s/[[:space:]]*$$//'); \
						[ -n "$$want" ] || continue; \
						case "$$key_up" in \
							STDERR_REGEX|STDERR_RE|STDOUT_REGEX|STDOUT_RE) printf '%s\n' "$$want" >> "$$stdre" ;; \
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
					echo "FAIL: $$tir (no expected stderr lines in $$exp)"; exit 1; \
				fi; \
				echo "    .exp: exact-output mode ($$nb line(s), stderr)"; \
			else \
				if [ "$$n" -eq 0 ]; then \
					echo "FAIL: $$tir (no STDERR:/STDOUT: expectations in $$exp; use MISC_STDOUT_EXACT=1 for exact output)"; exit 1; \
				fi; \
				echo "    .exp: $$n stderr expectation(s)"; \
				[ "$$nb" -eq 0 ] || echo "       note: $$nb non-directive line(s) ignored (directive mode)"; \
			fi; \
			outdir="$(MISC_OUT)"; fail_rc=1; \
			link_obj="$(MISC_LINK_OBJ)"; example="$(MISC_EXAMPLE)"; \
			maps_tool="$(MISC_ELF_ADD_MAPS)"; \
			mapper_args="$(MISC_MAPPER_FLAGS)"; mapper_note=""; \
			$(AOT_STAGE) \
			qrc=0; \
			$$tmo $$qemu_prefix $(MISC_QEMU) -d aot -D "$$log" $$qemu_plugin_args "$$scratch/example" > "$$stdout" 2> "$$stderr" || qrc=$$?; \
			echo "$$qrc" > "$(MISC_OUT)/$$name.qemu.exitcode"; \
			if [ "$$qrc" -eq 124 ]; then \
				echo "FAIL: $$tir (qemu-x86_64 timed out after $(QEMU_TIMEOUT) - see $$stderr)"; \
				tail -n 20 "$$stderr"; exit 1; \
			fi; \
			if [ "$$qrc" -ne 0 ] && [ "$(MISC_QEMU_STRICT)" = 1 ]; then \
				echo "FAIL: $$tir (qemu-x86_64 exited $$qrc - see $$stderr)"; \
				tail -n 20 "$$stderr"; exit 1; \
			fi; \
			if [ "$$qrc" -ne 0 ]; then \
				echo "       note: qemu-x86_64 exited $$qrc (guest status); judging by $$exp, not by process status"; \
			fi; \
			if [ "$$exact_mode" = 1 ]; then \
				awk -v dropblank='$(MISC_DROP_BLANK_FLAG)' '{sub(/\r$$/,""); sub(/[ \t]+$$/,""); lines[NR]=$$0} END{last=NR; while(last>0 && lines[last]=="") last--; for(i=1;i<=last;i++){if(dropblank!="1" || lines[i]!="") print lines[i]}}' "$$exact" > "$$stdexp"; \
				awk -v dropblank='$(MISC_DROP_BLANK_FLAG)' '{sub(/\r$$/,""); sub(/[ \t]+$$/,""); lines[NR]=$$0} END{last=NR; while(last>0 && lines[last]=="") last--; for(i=1;i<=last;i++){if(dropblank!="1" || lines[i]!="") print lines[i]}}' "$$stderr" > "$$sdact"; \
				if ! diff -u "$$stdexp" "$$sdact" > "$$stddiff"; then \
					echo "FAIL: $$tir (qemu stderr differs from $$exp)"; \
					cat "$$stddiff"; \
					echo "       qemu stderr tail (compared):"; tail -n 20 "$$stderr"; \
					echo "       qemu stdout tail:"; tail -n 20 "$$stdout"; \
					exit 1; \
				fi; \
				echo "PASS: $$tir"; \
				exit 0; \
			fi; \
			: > "$$stdexp"; : > "$$sdact"; \
			while IFS= read -r want || [ -n "$$want" ]; do \
				[ -n "$$want" ] || continue; \
				printf 'literal: %s\n' "$$want" >> "$$stdexp"; \
				if grep -F -q -- "$$want" "$$stderr"; then \
					printf 'literal: %s\n' "$$want" >> "$$sdact"; \
				else \
					printf 'literal: <MISSING> %s\n' "$$want" >> "$$sdact"; \
				fi; \
			done < "$$stdlit"; \
			while IFS= read -r want || [ -n "$$want" ]; do \
				[ -n "$$want" ] || continue; \
				printf 'regex: %s\n' "$$want" >> "$$stdexp"; \
				if grep -E -q -- "$$want" "$$stderr"; then \
					printf 'regex: %s\n' "$$want" >> "$$sdact"; \
				else \
					printf 'regex: <MISSING> %s\n' "$$want" >> "$$sdact"; \
				fi; \
			done < "$$stdre"; \
			if ! diff -u "$$stdexp" "$$sdact" > "$$stddiff"; then \
				echo "FAIL: $$tir (stderr expectation not found)"; \
				cat "$$stddiff"; \
				echo "       qemu stderr tail (compared):"; tail -n 20 "$$stderr"; \
				echo "       qemu stdout tail:"; tail -n 20 "$$stdout"; \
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
# Standalone class: tests/x86_64-linux-user  (real x86-64 ELF guest programs)
#
# Deliberately NOT part of `make test` and with NO aggregate target: each case
# is a standalone phony goal, run on its own with
#
#     make x86_64-linux-user-case-hello_world_static
#     make x86_64-linux-user-list        # just print the generated goal names
#
# BISECT (mis-compilation troubleshooting) -----------------------------------
# Two TCG IR policies for the same guest:
#   $(X86_IR_QEMU)        default cflags (fewer/larger TBs)
#   $(X86_IR_QEMU_1S1B)   one-shot TB with 1 insn (many/tiny TBs)
# scripts/combine_split_tcg_ir.pl takes the first N functions of <default>.tir
# from 0x0 and fills the remaining address range from <1s1b>.tir, producing the
# SAME <name>.tir.splits/ layout that the rest of the pipeline consumes
# (native_link_obj.pl / elf_add_maps are unchanged). "Remaining IR blocks" =
# every 1s1b function whose start offset is >= the (N+1)-th default function's
# offset; default's functions partition the range from 0x0, so no address is
# covered twice. The two .tir inputs are cached in scratch/ (identical for every
# N) and only re-collected with BISECT_REFRESH=1.
#   make x86_64-linux-user-bisect-hello_world_static BISECT_N=8   # one trial
#   make x86_64-linux-user-bisect-search-hello_world_static        # auto search
# The search assumes N=0 (all 1s1b) PASSes and N=<default func count> FAILs,
# then binary-searches the smallest FAIL N. Every trial's N, result, rc and
# COMBINE_SUMMARY go to tests/x86_64-linux-user/out/bisect-<name>.history, with
# full logs in out/bisect-<name>.trials/. After EACH trial the whole scratch
# folder (cached .tir inputs, combine.out, .tir.splits with .ir/.o/build.log,
# .aot, stdout, stderr, stdout.diff, qemu.exitcode, ...) is copied to
#   out/bisect-<name>.trials/scratch-<session>-<N>/
# so every attempt's files survive for offline result checking; the history
# line and console output both name that snapshot, and each snapshot carries a
# BISECT_SNAPSHOT_INFO (session, N, result, rc, log path). BISECT_MAX= caps the upper
# bound, BISECT_REFRESH=1 regenerates the two cached .tir inputs. History, logs
# and snapshots live under out/, so `make clean` removes them - copy them out
# first if you need to keep a session.
#
# Case selection: every regular x86-64 ELF executable directly under
# tests/x86_64-linux-user/ (excluding *.exp.*) is detected at parse time with
# `file`. Each has TWO expectation files:
#   <name>.exp.out      stdout must be IDENTICAL to it (diff -u)
#   <name>.exp.counter  its "x86_inst" count vs the one in stderr may differ
#                       by AT MOST 10% (relative to the .exp.counter value)
# X86_STDOUT_FILTER= applies one command to both stdout sides first if
# normalisation is ever needed, e.g.
#   make x86_64-linux-user-case-hello_world_static 'X86_STDOUT_FILTER=sed -e /^$/d'
# By DEFAULT stdout is compared byte-for-byte (after X86_STDOUT_FILTER, if any).
# Only a few guests print per-run statistics (loop counts, throughput, elapsed
# time) that legitimately change every run; those cases OPT IN with
#   X86_STDOUT_NUMERIC_LINES_<casename> ?= <ERE>
# On matching lines every numeric token is replaced by
# X86_STDOUT_NUMERIC_TOKEN on BOTH sides before the diff. All non-numeric text
# (labels, units, PAT_A/PAT_B, PASS/FAIL, number of tokens, line order) is still
# compared exactly, so a missing/extra field or a changed verdict still FAILs.
# X86_STDOUT_NUMERIC_LINES=<ERE> on the command line applies ONE ERE to ALL
# cases (overrides the per-case settings); setting it empty restores exact
# matching even for opt-in cases.
# Only the x86_inst number is read from <name>.exp.counter; other lines there
# are informational and are not diffed.
#
# Per case, in tests/x86_64-linux-user/out/scratch/<name>/ (pwd changes below):
#   <IR_QEMU> -d op,xmmoffset_info -D <name>.tir <name>
#   $(MK_DIR)/scripts/split_tcg_ir.pl <name>.tir 0 ALL_EXTERNAL
#   cd <name>.tir.splits
#   ls *.ir | xargs -i sh -c "echo <mapper-run.sh> {}" | parallel --jl build.log
#       (per-.ir wrapper: on the LLVM ERROR env-reg hint, rerun that .ir with
#        --qemu-aot-env-reg=aot; see X86_MAPPER_RETRY_* below)
#   cd ..
#   $(MK_DIR)/scripts/native_link_obj.pl ./<name>.tir.splits <name>.aot.pre
#   $(MK_DIR)/tools/elf_add_maps ./<name>.tir.splits/<name>.aot.pre -o <name>.aot
#   timeout -k $(QEMU_TIMEOUT_KILL) $(QEMU_TIMEOUT) \   (default 10m)
#   stdbuf -o 0 -e 0 <RUN_QEMU> -plugin <plugin .so> <name> > stdout 2>stderr
#   diff -u <name>.exp.out stdout ; compare x86_inst in <name>.exp.counter / stderr
#
# If a mapper run prints "LLVM ERROR: Please set flag --qemu-aot-env-reg=aot"
# on stderr, that .ir is retried once with --qemu-aot-env-reg=aot. Per-.ir
# stdout/stderr logs go to scratch/<name>/<base>.mapper.{out,err}, NOT into
# <name>.tir.splits/, so native_link_obj.pl / the .o count are unaffected.
#
# After the parallel mapper step, the number of *.o files in
# <name>.tir.splits/ must equal the number of *.ir files (each .ir is
# expected to yield exactly one .o); a mismatch fails the case.
#
# $(MK_DIR) is the ABSOLUTE directory of this Makefile (TOP_MAKEFILE), needed
# because the recipe cd's into scratch. All tools are overridable variables.
# X86_MAPPER defaults to the built $(TCG_MAPPER), so test-san/coverage style
# overrides still work if you ever invoke a case that way.
# The shared shell body lives in $(X86_PREP) / $(X86_FINISH) below so the
# normal case, the single bisect trial and the search driver cannot drift.
# QEMU_TIMEOUT (default 10m) bounds this final qemu -plugin run, so a dead
# looping guest cannot hang a bisect search; exit 124 is a clear FAIL in the
# trial log, and the search still takes its scratch snapshot.
# ----------------------------------------------------------------------------

X86_DIR      := tests/x86_64-linux-user
X86_OUT      := $(X86_DIR)/out
X86_SCRATCH  := $(X86_OUT)/scratch
X86_EXP_DIR  := $(abspath $(X86_DIR))
MK_DIR       := $(patsubst %/,%,$(dir $(abspath $(TOP_MAKEFILE))))

X86_IR_QEMU      ?= $(HOME)/Build/qemu-ir/qemu-x86_64
X86_IR_QEMU_1S1B ?= $(HOME)/Build/qemu-ir-1s1b/qemu-x86_64
X86_RUN_QEMU     ?= $(HELPER_QEMU)
X86_PLUGIN       ?= $(HELPER_QEMU_PLUGIN)
X86_STDBUF       ?= stdbuf -o 0 -e 0
X86_MAPPER       ?= $(abspath $(TCG_MAPPER))

# tcg_mapper sometimes aborts with an LLVM ERROR telling us the AOT env
# register must be pinned. The per-.ir wrapper below detects that exact line
# (literal, via grep -F) and reruns that .ir with this flag appended.
X86_MAPPER_RETRY_FLAG ?= --qemu-aot-env-reg=aot
X86_MAPPER_RETRY_MSG  ?= LLVM ERROR: Please set flag --qemu-aot-env-reg=aot
X86_SPLITTER     ?= $(MK_DIR)/scripts/split_tcg_ir.pl
X86_COMBINE_SPLITTER ?= $(MK_DIR)/scripts/combine_split_tcg_ir.pl
X86_LINK_OBJ     ?= $(MK_DIR)/scripts/native_link_obj.pl
X86_ELF_ADD_MAPS ?= $(MK_DIR)/tools/elf_add_maps
X86_STDOUT_FILTER ?=

# Volatile statistics lines (awk ERE, matched against the whole line). Only
# decimal/hex numeric tokens on these lines are masked; everything else on the
# line stays significant. X86_STDOUT_NUMERIC_LINES is intentionally left
# UNDEFINED here: undefined => consult X86_STDOUT_NUMERIC_LINES_<case>, and a
# case without such a variable gets exact matching. Defining it (even empty,
# e.g. on the command line) overrides ALL per-case settings.
#
# Per-case opt-in; add one line per noisy guest:
X86_STDOUT_NUMERIC_LINES_i128_race ?= ^[[:space:]]*(elapsed[[:space:]]*=|atomic[[:space:]]+RMW/ops[[:space:]]*=|validated[[:space:]]+readbacks[[:space:]]*=|thread[[:space:]]+[0-9]+:)
X86_STDOUT_NUMERIC_TOKEN ?= <NUM>

BISECT_N       ?= 0
BISECT_MAX     ?=
BISECT_REFRESH ?= 0

# Detect x86-64 ELF executables in $(X86_DIR) only (not out/, not *.exp).
X86_ELF_FILES := $(shell for f in $(wildcard $(X86_DIR)/*); do \
	[ -f "$$f" ] && [ -x "$$f" ] || continue; \
	[ "$${f##*.}" = exp ] && continue; \
	file -b "$$f" 2>/dev/null | grep -q 'ELF 64-bit.*x86-64' && echo "$$f"; \
done)
X86_CASE_NAMES := $(notdir $(X86_ELF_FILES))
X86_CASE_GOALS := $(addprefix x86_64-linux-user-case-,$(X86_CASE_NAMES))
X86_BISECT_GOALS := $(addprefix x86_64-linux-user-bisect-,$(X86_CASE_NAMES))
X86_BISECT_SEARCH_GOALS := $(addprefix x86_64-linux-user-bisect-search-,$(X86_CASE_NAMES))
ifeq ($(shell command -v file 2>/dev/null),)
$(warning tests/x86_64-linux-user: 'file' not found; no standalone ELF cases detected)
endif

x86_64-linux-user-list:
	@echo "tests/x86_64-linux-user: $(words $(X86_CASE_NAMES)) case(s)"
	@for g in $(X86_CASE_GOALS); do echo "  make $$g"; done
	@echo "bisect trials:"
	@for g in $(X86_BISECT_GOALS); do echo "  make $$g BISECT_N=<n>"; done
	@echo "bisect searches:"
	@for g in $(X86_BISECT_SEARCH_GOALS); do echo "  make $$g"; done

define X86_PREP
name="$*"; bin="$<"; exp_out="$(X86_EXP_DIR)/$$name.exp.out"; \
	exp_counter="$(X86_EXP_DIR)/$$name.exp.counter"; \
	scratch="$(X86_SCRATCH)/$$name"; \
	echo "==> $$bin"; \
	if [ ! -f "$$exp_out" ]; then echo "FAIL: $$bin (no $$exp_out)"; exit 1; fi; \
	if [ ! -f "$$exp_counter" ]; then echo "FAIL: $$bin (no $$exp_counter)"; exit 1; fi; \
	missing=""; \
	for p in "$(X86_IR_QEMU)" "$(X86_RUN_QEMU)" "$(X86_SPLITTER)" "$(X86_LINK_OBJ)" "$(X86_ELF_ADD_MAPS)" "$(X86_MAPPER)"; do \
		[ -e "$$p" ] || missing="$$missing $$p"; \
	done; \
	if [ -n "$(X86_PLUGIN)" ] && [ ! -e "$(X86_PLUGIN)" ]; then missing="$$missing $(X86_PLUGIN)"; fi; \
	command -v parallel >/dev/null 2>&1 || missing="$$missing parallel(not-on-PATH)"; \
	if [ -n "$$missing" ]; then \
		echo "FAIL: $$bin - missing prerequisite(s):$$missing"; exit 1; \
	fi; \
	qemu_prefix="$(X86_STDBUF)"; \
	if [ -n "$$qemu_prefix" ] && ! command -v stdbuf >/dev/null 2>&1; then \
		echo "       note: stdbuf not found; running qemu with default buffering"; qemu_prefix=""; \
	fi; \
	plugin="$(X86_PLUGIN)"; \
	if [ -n "$$plugin" ]; then plugin_args="-plugin $$plugin"; else plugin_args=""; fi; \
	tmo=""; \
	if [ -n "$(QEMU_TIMEOUT)" ]; then \
		if command -v timeout >/dev/null 2>&1; then \
			tmo="timeout -k $(QEMU_TIMEOUT_KILL) $(QEMU_TIMEOUT)"; \
		else \
			echo "       note: timeout not found; running qemu without a time limit"; \
		fi; \
	fi; \
	if [ "$$fresh" = 1 ]; then rm -rf "$$scratch"; fi; \
	mkdir -p "$$scratch" || exit 1; \
	if ! cp -f "$$bin" "$$scratch/" 2> "$$scratch/cp.err"; then \
		echo "FAIL: $$bin (could not stage executable)"; exit 1; \
	fi; \
	cd "$$scratch" || exit 1;
endef

define X86_PREP_BISECT
name="$*"; bin="$<"; exp_out="$(X86_EXP_DIR)/$$name.exp.out"; \
	exp_counter="$(X86_EXP_DIR)/$$name.exp.counter"; \
	scratch="$(X86_SCRATCH)/$$name"; \
	echo "==> $$bin"; \
	if [ ! -f "$$exp_out" ]; then echo "FAIL: $$bin (no $$exp_out)"; exit 1; fi; \
	if [ ! -f "$$exp_counter" ]; then echo "FAIL: $$bin (no $$exp_counter)"; exit 1; fi; \
	missing=""; \
	for p in "$(X86_IR_QEMU)" "$(X86_RUN_QEMU)" "$(X86_LINK_OBJ)" "$(X86_ELF_ADD_MAPS)" "$(X86_MAPPER)"; do \
		[ -e "$$p" ] || missing="$$missing $$p"; \
	done; \
	if [ -n "$(X86_PLUGIN)" ] && [ ! -e "$(X86_PLUGIN)" ]; then missing="$$missing $(X86_PLUGIN)"; fi; \
	command -v parallel >/dev/null 2>&1 || missing="$$missing parallel(not-on-PATH)"; \
	if [ ! -e "$(X86_IR_QEMU_1S1B)" ]; then missing="$$missing $(X86_IR_QEMU_1S1B)"; fi; \
	if [ ! -e "$(X86_COMBINE_SPLITTER)" ]; then missing="$$missing $(X86_COMBINE_SPLITTER)"; fi; \
	if [ -n "$$missing" ]; then \
		echo "FAIL: $$bin - missing prerequisite(s):$$missing"; exit 1; \
	fi; \
	qemu_prefix="$(X86_STDBUF)"; \
	if [ -n "$$qemu_prefix" ] && ! command -v stdbuf >/dev/null 2>&1; then \
		echo "       note: stdbuf not found; running qemu with default buffering"; qemu_prefix=""; \
	fi; \
	plugin="$(X86_PLUGIN)"; \
	if [ -n "$$plugin" ]; then plugin_args="-plugin $$plugin"; else plugin_args=""; fi; \
	tmo=""; \
	if [ -n "$(QEMU_TIMEOUT)" ]; then \
		if command -v timeout >/dev/null 2>&1; then \
			tmo="timeout -k $(QEMU_TIMEOUT_KILL) $(QEMU_TIMEOUT)"; \
		else \
			echo "       note: timeout not found; running qemu without a time limit"; \
		fi; \
	fi; \
	if [ "$$fresh" = 1 ]; then rm -rf "$$scratch"; fi; \
	mkdir -p "$$scratch" || exit 1; \
	if ! cp -f "$$bin" "$$scratch/" 2> "$$scratch/cp.err"; then \
		echo "FAIL: $$bin (could not stage executable)"; exit 1; \
	fi; \
	cd "$$scratch" || exit 1;
endef

define X86_FINISH
cd "$$name.tir.splits" || exit 1; \
	if [ -z "$$(ls *.ir 2>/dev/null)" ]; then \
		echo "FAIL: $$bin (no *.ir files in $$name.tir.splits/)"; exit 1; \
	fi; \
	nir=$$(ls *.ir 2>/dev/null | wc -l); \
	export X86_MAPPER_PATH="$(X86_MAPPER)"; \
	export X86_MAPPER_LOGDIR="$$(cd .. && pwd)"; \
	export X86_MAPPER_RETRY_FLAG="$(X86_MAPPER_RETRY_FLAG)"; \
	export X86_MAPPER_RETRY_MSG="$(X86_MAPPER_RETRY_MSG)"; \
	printf '%s\n' \
		'#!/bin/sh' \
		'ir="$$1"' \
		'base="$${ir%.ir}"' \
		'err="$$X86_MAPPER_LOGDIR/$$base.mapper.err"' \
		'out="$$X86_MAPPER_LOGDIR/$$base.mapper.out"' \
		': > "$$err"; : > "$$out"' \
		'if "$$X86_MAPPER_PATH" -c "$$ir" > "$$out" 2> "$$err"; then rc=0; else rc=$$?; fi' \
		'if [ -n "$$X86_MAPPER_RETRY_MSG" ] && grep -F -q -- "$$X86_MAPPER_RETRY_MSG" "$$err"; then' \
		'    echo "    tcg_mapper retry: $$ir with $$X86_MAPPER_RETRY_FLAG"' \
		'    if "$$X86_MAPPER_PATH" -c "$$X86_MAPPER_RETRY_FLAG" "$$ir" >> "$$out" 2>> "$$err"; then rc=0; else rc=$$?; fi' \
		'fi' \
		'if [ "$$rc" -ne 0 ]; then' \
		'    echo "tcg_mapper failed for $$ir (see $$err):" >&2' \
		'    tail -n 20 "$$err" >&2' \
		'fi' \
		'exit "$$rc"' \
		> "$$X86_MAPPER_LOGDIR/mapper-run.sh"; \
	chmod +x "$$X86_MAPPER_LOGDIR/mapper-run.sh"; \
	if ! ls *.ir | xargs -i sh -c "echo '$$X86_MAPPER_LOGDIR/mapper-run.sh' {}" | parallel --jl build.log; then \
		echo "FAIL: $$bin (tcg_mapper -c over *.ir / parallel)"; \
		echo "       mapper logs: $$X86_MAPPER_LOGDIR/*.mapper.err"; exit 1; \
	fi; \
	no=$$(ls *.o 2>/dev/null | wc -l); \
	if [ "$$nir" -ne "$$no" ]; then \
		echo "FAIL: $$bin (tcg_mapper produced $$no .o file(s) for $$nir .ir file(s) in $$name.tir.splits/)"; \
		echo "       .ir files:"; ls *.ir; \
		echo "       .o  files:"; ls *.o 2>/dev/null; \
		exit 1; \
	fi; \
	echo "    tcg_mapper: $$nir .ir -> $$no .o"; \
	cd .. || exit 1; \
	if ! $(X86_LINK_OBJ) "./$$name.tir.splits" "$$name.aot.pre" > link.out 2> link.err; then \
		echo "FAIL: $$bin (native_link_obj.pl - see $$scratch/link.err)"; \
		tail -n 20 link.err; exit 1; \
	fi; \
	pre="./$$name.tir.splits/$$name.aot.pre"; \
	if [ ! -f "$$pre" ]; then \
		echo "FAIL: $$bin (native_link_obj.pl did not produce $$pre)"; \
		ls -l "./$$name.tir.splits"; tail -n 20 link.err; exit 1; \
	fi; \
	if ! $(X86_ELF_ADD_MAPS) "$$pre" -o "$$name.aot" > maps.out 2> maps.err; then \
		echo "FAIL: $$bin (elf_add_maps - see $$scratch/maps.err)"; \
		tail -n 20 maps.err; exit 1; \
	fi; \
	qrc=0; \
	$$tmo $$qemu_prefix $(X86_RUN_QEMU) $$plugin_args "$$name" > stdout 2> stderr || qrc=$$?; \
	echo "$$qrc" > qemu.exitcode; \
	if [ "$$qrc" -eq 124 ]; then \
		echo "FAIL: $$bin (qemu-x86_64 timed out after $(QEMU_TIMEOUT) - see $$scratch/stderr)"; \
		tail -n 20 stderr; exit 1; \
	fi; \
	if [ "$$qrc" -ne 0 ]; then \
		echo "       note: qemu-x86_64 exited $$qrc (guest status); judging by $$name.exp.out / $$name.exp.counter"; \
	fi; \
	inst_of() { grep -i -E '^[[:space:]]*x86_inst[[:space:]]*[:=]' "$$1" | tail -n 1 | sed -E 's/^[^:=]*[:=][[:space:]]*([0-9]+).*$$/\1/'; }; \
	exp_inst=$$(inst_of "$$exp_counter"); \
	act_inst=$$(inst_of stderr); \
	if [ -z "$$exp_inst" ] || [ -z "$$act_inst" ]; then \
		echo "FAIL: $$bin (missing x86_inst count: .exp.counter='$$exp_inst' stderr='$$act_inst')"; \
		echo "       .exp.counter tail:"; tail -n 20 "$$exp_counter"; \
		echo "       stderr tail:"; tail -n 20 stderr; \
		exit 1; \
	fi; \
	if [ "$$act_inst" -gt "$$exp_inst" ]; then \
		delta=$$((act_inst - exp_inst)); \
	else \
		delta=$$((exp_inst - act_inst)); \
	fi; \
	if [ $$((delta * 10)) -gt $$exp_inst ]; then \
		echo "FAIL: $$bin (x86_inst differs by more than 10%: .exp.counter=$$exp_inst stderr=$$act_inst, delta=$$delta)"; \
		echo "       stderr tail:"; tail -n 20 stderr; \
		exit 1; \
	fi; \
	echo "    x86_inst: .exp.counter=$$exp_inst stderr=$$act_inst (within 10%)"; \
	if [ -n "$(value X86_STDOUT_FILTER)" ]; then \
		$(value X86_STDOUT_FILTER) < "$$exp_out" > exp.norm; \
		$(value X86_STDOUT_FILTER) < stdout > stdout.norm; \
		want="exp.norm"; got="stdout.norm"; \
		lbl_want="$$exp_out (filtered)"; lbl_got="stdout (filtered)"; \
	else \
		want="$$exp_out"; got="stdout"; \
		lbl_want="$$exp_out"; lbl_got="stdout"; \
	fi; \
	numeric_lines="$(if $(filter undefined,$(origin X86_STDOUT_NUMERIC_LINES)),$(X86_STDOUT_NUMERIC_LINES_$*),$(X86_STDOUT_NUMERIC_LINES))"; \
	if [ -n "$$numeric_lines" ]; then \
		awk -v npat="$$numeric_lines" -v tok="$(X86_STDOUT_NUMERIC_TOKEN)" ' \
			$$0 ~ npat { \
				line=$$0; \
				gsub(/0[xX][0-9a-fA-F]+/, tok, line); \
				gsub(/[0-9]+([.][0-9]+)?/, tok, line); \
				$$0=line; \
			} \
			{ print } \
		' < "$$want" > exp.chk; \
		awk -v npat="$$numeric_lines" -v tok="$(X86_STDOUT_NUMERIC_TOKEN)" ' \
			$$0 ~ npat { \
				line=$$0; \
				gsub(/0[xX][0-9a-fA-F]+/, tok, line); \
				gsub(/[0-9]+([.][0-9]+)?/, tok, line); \
				$$0=line; \
			} \
			{ print } \
		' < "$$got" > stdout.chk; \
		want="exp.chk"; got="stdout.chk"; \
		lbl_want="$$lbl_want, numeric-normalised"; lbl_got="$$lbl_got, numeric-normalised"; \
		echo "       stdout numeric normalisation: $(X86_STDOUT_NUMERIC_TOKEN) on lines matching $$numeric_lines"; \
	fi; \
	if diff -u --label "$$lbl_want" --label "$$lbl_got" "$$want" "$$got" > stdout.diff; then \
		echo "PASS: $$bin"; \
	else \
		echo "FAIL: $$bin (stdout differs from $$exp_out)"; \
		cat stdout.diff; \
		echo "       stderr tail:"; tail -n 20 stderr; \
		exit 1; \
	fi
endef

ifneq ($(strip $(X86_CASE_GOALS)),)
$(X86_CASE_GOALS): x86_64-linux-user-case-%: $(X86_DIR)/% $(TCG_MAPPER)
	@fresh=1; \
	$(X86_PREP) \
	if ! $(X86_IR_QEMU) -d op,xmmoffset_info -D "$$name.tir" "$$name" > qemu-ir.out 2> qemu-ir.err; then \
		echo "FAIL: $$bin (qemu-ir -d op,xmmoffset_info - see $$scratch/qemu-ir.err)"; \
		tail -n 20 qemu-ir.err; exit 1; \
	fi; \
	if [ ! -f "$$name.tir" ]; then \
		echo "FAIL: $$bin (qemu-ir did not produce $$name.tir)"; tail -n 20 qemu-ir.err; exit 1; \
	fi; \
	if ! $(X86_SPLITTER) "$$name.tir" 0 ALL_EXTERNAL > split.out 2> split.err; then \
		echo "FAIL: $$bin (split_tcg_ir.pl - see $$scratch/split.err)"; \
		tail -n 20 split.err; exit 1; \
	fi; \
	if [ ! -d "$$name.tir.splits" ]; then \
		echo "FAIL: $$bin (split_tcg_ir.pl did not produce $$name.tir.splits/)"; \
		tail -n 20 split.err; exit 1; \
	fi; \
	$(X86_FINISH)

$(X86_BISECT_GOALS): x86_64-linux-user-bisect-%: $(X86_DIR)/% $(TCG_MAPPER)
	@fresh=0; \
	$(X86_PREP_BISECT) \
	case "$(BISECT_N)" in ''|*[!0-9]*) \
		echo "FAIL: $$bin (BISECT_N='$(BISECT_N)' must be a non-negative integer)"; exit 1; \
	esac; \
	if [ ! -f "$$name.tir" ] || [ ! -f "$$name.1s1b.tir" ] || [ "$(BISECT_REFRESH)" = 1 ]; then \
		if ! $(X86_IR_QEMU) -d op,xmmoffset_info -D "$$name.tir" "$$name" > qemu-ir.out 2> qemu-ir.err; then \
			echo "FAIL: $$bin (qemu-ir default - see $$scratch/qemu-ir.err)"; \
			tail -n 20 qemu-ir.err; exit 1; \
		fi; \
		if [ ! -f "$$name.tir" ]; then \
			echo "FAIL: $$bin (qemu-ir did not produce $$name.tir)"; tail -n 20 qemu-ir.err; exit 1; \
		fi; \
		if ! $(X86_IR_QEMU_1S1B) -d op,xmmoffset_info -D "$$name.1s1b.tir" "$$name" > qemu-ir-1s1b.out 2> qemu-ir-1s1b.err; then \
			echo "FAIL: $$bin (qemu-ir 1s1b - see $$scratch/qemu-ir-1s1b.err)"; \
			tail -n 20 qemu-ir-1s1b.err; exit 1; \
		fi; \
		if [ ! -f "$$name.1s1b.tir" ]; then \
			echo "FAIL: $$bin (qemu-ir did not produce $$name.1s1b.tir)"; tail -n 20 qemu-ir-1s1b.err; exit 1; \
		fi; \
	else \
		echo "    bisect: reusing cached $$name.tir / $$name.1s1b.tir (BISECT_REFRESH=1 to regenerate)"; \
	fi; \
	echo "    bisect: BISECT_N=$(BISECT_N)"; \
	echo "    bisect: scratch: $$scratch"; \
	if ! $(X86_COMBINE_SPLITTER) "$$name.tir" "$$name.1s1b.tir" "$(BISECT_N)" "./$$name.tir.splits" 0 > combine.out 2> combine.err; then \
		echo "FAIL: $$bin (combine_split_tcg_ir.pl - see $$scratch/combine.err)"; \
		tail -n 20 combine.err; exit 1; \
	fi; \
	grep -E '^COMBINE_SUMMARY' combine.out || true; \
	if [ ! -d "$$name.tir.splits" ]; then \
		echo "FAIL: $$bin (combine_split_tcg_ir.pl did not produce $$name.tir.splits/)"; \
		tail -n 20 combine.err; exit 1; \
	fi; \
	$(X86_FINISH)

# Automatic binary search over BISECT_N.  Each trial is a recursive make call to
# the single-trial target above, so all the usual overrides carry through.
$(X86_BISECT_SEARCH_GOALS): x86_64-linux-user-bisect-search-%: $(X86_DIR)/% $(TCG_MAPPER)
	@if [ -n "$(findstring n,$(filter-out --%,$(firstword $(MAKEFLAGS))))" ]; then \
		echo "tests/x86_64-linux-user bisect: dry run (-n); skipping search"; \
		exit 0; \
	fi; \
	name="$*"; scratch="$(X86_SCRATCH)/$$name"; \
	hist="$(X86_OUT)/bisect-$$name.history"; \
	trials="$(X86_OUT)/bisect-$$name.trials"; \
	mkdir -p "$(X86_OUT)" "$$trials" || exit 1; \
	session=$$(date '+%Y%m%d-%H%M%S')-$$$$; \
	echo "=== bisect session $$session $$(date '+%F %T') name=$$name ===" >> "$$hist"; \
	echo "==================================================================="; \
	echo "x86_64-linux-user bisect search: $$name"; \
	echo "default ir qemu    : $(X86_IR_QEMU)"; \
	echo "1s1b ir qemu       : $(X86_IR_QEMU_1S1B)"; \
	echo "combine splitter   : $(X86_COMBINE_SPLITTER)"; \
	echo "history            : $$hist"; \
	echo "scratch snapshots   : $$trials/scratch-$$session-<N>/"; \
	echo "==================================================================="; \
	trial() { \
		n="$$1"; log="$$trials/trial-$$n.log"; \
		snap="$$trials/scratch-$$session-$$n"; \
		$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) x86_64-linux-user-bisect-$$name BISECT_N="$$n" > "$$log" 2>&1; \
		rc=$$?; \
		rm -rf "$$snap"; \
		if [ -d "$$scratch" ]; then \
			cp -a "$$scratch" "$$snap" 2>> "$$log" || echo "WARNING: scratch snapshot failed: $$scratch -> $$snap" >> "$$log"; \
		else \
			echo "WARNING: no scratch dir to snapshot: $$scratch" >> "$$log"; \
		fi; \
		if grep -q '^PASS: ' "$$log"; then r=PASS; \
		elif grep -q '^FAIL: ' "$$log"; then r=FAIL; \
		else r=ERROR; fi; \
		TRIAL_RESULT="$$r"; \
		{ echo "session=$$session"; echo "N=$$n"; echo "result=$$r"; echo "rc=$$rc"; echo "log=$$log"; } > "$$snap/BISECT_SNAPSHOT_INFO" 2>/dev/null || true; \
		TRIAL_DETAIL=$$(grep -E '^COMBINE_SUMMARY|^FAIL:' "$$log" | tr '\n' ' ' | cut -c1-400); \
		printf '%s N=%s result=%s rc=%s scratch=%s %s\n' "$$(date '+%F %T')" "$$n" "$$r" "$$rc" "$$snap" "$$TRIAL_DETAIL" >> "$$hist"; \
		echo "  trial N=$$n -> $$r (scratch: $$snap)"; \
	}; \
	trial 0; r0=$$TRIAL_RESULT; \
	cnt=$$( $(X86_COMBINE_SPLITTER) --count "$(abspath $(X86_SCRATCH))/$$name/$$name.tir" "$(abspath $(X86_SCRATCH))/$$name/$$name.1s1b.tir" 2> "$$trials/count.err" ); \
	max=$$(printf '%s\n' "$$cnt" | sed -n 's/^DEFAULT_FUNCS=//p'); \
	case "$$max" in ''|*[!0-9]*) \
		echo "ERROR: could not count default functions ($$cnt); see $$trials/count.err"; tail -n 10 "$$trials/count.err"; exit 1; \
	esac; \
	if [ -n "$(BISECT_MAX)" ]; then max="$(BISECT_MAX)"; fi; \
	if [ "$$max" -lt 1 ]; then echo "ERROR: no default functions to bisect"; exit 1; fi; \
	trial "$$max"; rh=$$TRIAL_RESULT; \
	if [ "$$r0" != PASS ] || [ "$$rh" != FAIL ]; then \
		echo "ERROR: endpoints unexpected (N=0 -> $$r0, N=$$max -> $$rh); search needs PASS -> FAIL"; \
		echo "BISECT RESULT: ABORTED endpoints N=0=$$r0 N=$$max=$$rh" >> "$$hist"; exit 1; \
	fi; \
	lo=0; hi="$$max"; \
	while [ $$((hi - lo)) -gt 1 ]; do \
		mid=$$(( (lo + hi) / 2 )); \
		trial "$$mid"; \
		if [ "$$TRIAL_RESULT" = ERROR ]; then \
			echo "ERROR: trial N=$$mid failed for an infrastructure reason; see $$trials/trial-$$mid.log"; \
			echo "BISECT RESULT: ABORTED at N=$$mid" >> "$$hist"; exit 1; \
		fi; \
		if [ "$$TRIAL_RESULT" = FAIL ]; then hi=$$mid; else lo=$$mid; fi; \
	done; \
	result="BISECT RESULT: name=$$name transition at N=$$hi (N=$$lo PASS, N=$$hi FAIL); suspect default func #$$hi"; \
	echo "$$result"; \
	echo "$$result" >> "$$hist"; \
	echo "history   : $$hist"; \
	echo "trial logs: $$trials"; \
	echo "snapshots : $$trials/scratch-$$session-*"
endif

SAN ?= asan
SAN_ERROR_EXIT ?= 99
SAN_OBJDIR := .san/$(SAN)

SAN_MAPPER  := $(SAN_OBJDIR)/tcg_mapper
SAN_PRINTER := $(SAN_OBJDIR)/tcg_printer

SAN_MAPPER_OBJS  := $(addprefix $(SAN_OBJDIR)/,$(MAPPER_OBJS))
SAN_PRINTER_OBJS := $(addprefix $(SAN_OBJDIR)/,$(PRINTER_OBJS))

ifeq ($(SAN),msan)
SAN_CC ?= clang
else
SAN_CC ?= gcc
endif

# SAN_LDFLAGS below, which expand immediately (":=").
SAN_FLAGS_asan    := -fsanitize=address,undefined -fno-omit-frame-pointer -fno-optimize-sibling-calls -fno-common
SAN_FLAGS_ubsan   := -fsanitize=undefined -fno-omit-frame-pointer
SAN_FLAGS_msan    := -fsanitize=memory -fsanitize-memory-track-origins=2 -fno-omit-frame-pointer -fPIE
ifeq ($(SAN),msan)
SAN_LDFLAGS_EXTRA := -pie
else
SAN_LDFLAGS_EXTRA :=
endif
SAN_FLAGS         := $(SAN_FLAGS_$(SAN))

SAN_OPT     ?= -O1
SAN_CFLAGS  := $(filter-out -O%,$(CFLAGS)) $(SAN_OPT) $(SAN_FLAGS)
SAN_LDFLAGS := $(SAN_FLAGS)

ASAN_DETECT_LEAKS ?= $(if $(filter 1,$(SAN_LEAKS)),1,0)
LSAN_SUPP         ?= lsan.supp

export ASAN_OPTIONS := detect_leaks=$(ASAN_DETECT_LEAKS):abort_on_error=0:exitcode=$(SAN_ERROR_EXIT):detect_stack_use_after_return=1:check_initialization_order=1:strict_string_checks=1:print_stacktrace=1
export UBSAN_OPTIONS := print_stacktrace=1:report_error_type=1
export MSAN_OPTIONS := exit_code=$(SAN_ERROR_EXIT):halt_on_error=0:print_stacktrace=1:keep_going=1
ifneq ($(wildcard $(LSAN_SUPP)),)
export LSAN_OPTIONS := suppressions=$(LSAN_SUPP):print_suppressions=0
endif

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

test-san: check-san $(SAN_MAPPER) $(SAN_PRINTER)
	@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) -k \
	TCG_MAPPER='$(SAN_MAPPER)' TCG_PRINTER='$(SAN_PRINTER)' \
	EXPAND_STDERR=separate \
	ONLY='$(ONLY)' TEST_ARCH='$(TEST_ARCH)' REPEAT='$(REPEAT)' \
	test

test: test-expand-tcg-ir test-llvm-ir test-asm test-helper test-misc

CC ?= gcc

COV_DIR   := .cov
COV_OUT   ?= coverage
COV_TITLE ?= tcg_mapper / tcg_printer coverage

COV_MAPPER       := $(COV_DIR)/tcg_mapper
COV_PRINTER      := $(COV_DIR)/tcg_printer
COV_MAPPER_OBJS  := $(addprefix $(COV_DIR)/,$(MAPPER_OBJS))
COV_PRINTER_OBJS := $(addprefix $(COV_DIR)/,$(PRINTER_OBJS))

COV_CFLAGS  := $(filter-out -O%,$(CFLAGS)) -O0 -g --coverage
COV_LDFLAGS := --coverage

COV_RUN     ?= 1
COV_EXCLUDE ?= tests/ lexer.yy.c parser.tab.c helper_lookup.c

COV_SRC := $(sort $(patsubst $(COV_DIR)/%.o,%.c,$(COV_MAPPER_OBJS) $(COV_PRINTER_OBJS)))

GCOVR  := $(shell command -v gcovr 2>/dev/null)
LCOV   := $(shell command -v lcov 2>/dev/null)
GENHTML := $(shell command -v genhtml 2>/dev/null)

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

cov-run: $(COV_MAPPER) $(COV_PRINTER)
	-@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) -k \
	TCG_MAPPER='$(COV_MAPPER)' TCG_PRINTER='$(COV_PRINTER)' \
	TEST_ARCH='$(TEST_ARCH)' ONLY='$(ONLY)' \
	test

cov-reset:
	@rm -f $(COV_DIR)/*.gcda
	@echo "coverage counters reset ($(COV_DIR)/*.gcda removed)"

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

coverage:
	@if [ "$(COV_RUN)" = 1 ]; then \
	$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) cov-run; \
	else \
	echo "COV_RUN=0: reusing existing counters in $(COV_DIR)/"; \
	fi
	@$(MAKE) --no-print-directory -f $(TOP_MAKEFILE) coverage-report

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
	x86_64-linux-user-list $(X86_CASE_GOALS) \
	$(X86_BISECT_GOALS) $(X86_BISECT_SEARCH_GOALS) \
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
# ----------------------------------------------------------------------------
ALL_DEPS := $(sort \
	$(COMMON_OBJS:.o=.d) $(MAPPER_OBJS:.o=.d) $(PRINTER_OBJS:.o=.d) \
	$(SAN_MAPPER_OBJS:.o=.d) $(SAN_PRINTER_OBJS:.o=.d) \
	$(COV_MAPPER_OBJS:.o=.d) $(COV_PRINTER_OBJS:.o=.d))
-include $(ALL_DEPS)
