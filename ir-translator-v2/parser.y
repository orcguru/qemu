%union {
    uint64_t    ival;
    OpCodeType  opc;
    HelperType  hlp;
    Operand     opnd;
    OpList      oplist;
    RelopType   r;
    SlotInfo    si;
    AttrSrcInfo attr_info;
    struct { uint8_t vs; uint8_t es; } vecspec;
}

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdbool.h>
#include "operand.h"
#include "unified_instr.h"
#include "tcg_ast.h"
#include "tcg_context.h"
#include "util.h"
#include "expander.h"

#ifndef YYSTYPE
#define YYSTYPE union YYSTYPE
#include "lexer.yy.h"
#endif
%}

%code requires {
    typedef struct TcgContext TcgContext;
    typedef void* yyscan_t;
    #include "tcg_ast.h"
    #include "operand.h"
}

%code {
    extern int yylex(YYSTYPE *, yyscan_t);
}

%define parse.error verbose
%define api.pure full
%parse-param { yyscan_t scanner }
%parse-param { TcgContext *ctx }
%lex-param { yyscan_t scanner }

%{
#include <stdio.h>
#include "tcg_context.h"
#include "mapper_util.h"

void op_list_init(OpList *l);
void op_list_add(OpList *l, Operand op);
void op_list_free(OpList *l);
void append_instr(TcgContext *ctx, UnifiedInstr *u);
void yyerror(yyscan_t scanner, TcgContext *ctx, const char *s);
extern int column;
extern char *lineptr;
extern uint8_t instr_buf[64];
#define YYERROR_VERBOSE 1
%}

/* Tokens */
%token          COMMA COLON PLUS ENV
%token <ival>   IMM IMMD IMMX LABEL SCOPE
%token <opc>    OPCODE CALL
%token <hlp>    SYMBOL
%token <r>      RELOP
%token <si>     SLOT
%token <ival>   XMMVAR XMMTMP
%token <attr_info> MEMATTR SWAPATTR
%token <vecspec> VS_TOKEN ES_TOKEN

/* Non‑terminal types */
%type <opnd>    slot_op imm_op label_op relop_op attr_op symbol_op
%type <opnd>    env
%type <opnd>    operand
%type <oplist>  arg_list
%type <ival>    scalar_instr vector_instr call_instr
%type <attr_info> attrs attr

%start program
%%

program:
    xmm_def_list func_list
;

xmm_def_list:
    /* empty */
    | xmm_def_list xmm_def
;

xmm_def:
    XMMVAR COLON IMMX
    {
        register_xmm($1, $3);
    }
    | XMMTMP COLON IMMX
    {
        register_xmm_tmp($3);
    }
;

func_list:
    func
    | func_list func
;

func:
    SCOPE COLON IMMX COLON instr_list
    {
        /* Expand macro instructions */
        ctx->hex_offset = $3;
        debug_print_instr(ctx, "ORIG");
        expand_parallel_check(ctx);
        debug_print_instr(ctx, "after expand_parallel_check");
        build_per_instr_masks_collect_use_def(ctx);
        expand_tmp_slot_preservation(ctx);
        debug_print_instr(ctx, "after expand_tmp_slot_preservation");
        expand_push_ret_addr(ctx);
        debug_print_instr(ctx, "after expand_push_ret_addr");
        expand_ret(ctx);
        debug_print_instr(ctx, "after expand_ret");
        expand_div(ctx);
        debug_print_instr(ctx, "after expand_div");
        expand_jmp_direct(ctx);
        debug_print_instr(ctx, "after expand_jmp_direct");
        expand_llvm_func(ctx);
        debug_print_instr(ctx, "after expand_llvm_func");
        expand_call_template_wo_exception(ctx);
        debug_print_instr(ctx, "after expand_call_template_wo_exception");
        expand_call_template_wi_exception(ctx);
        debug_print_instr(ctx, "after expand_call_template_wi_exception");
        expand_call_runtime(ctx);
        debug_print_instr(ctx, "after call_runtime");
        /* End of function – apply final slot types */
        sanity_check_op_type_solid(ctx);
        int rc = handle_func(ctx, $1);
        tcg_context_reset(ctx);
        if (rc != 0) {
            ctx->err = rc;
            ctx->err_scope = $1;
            YYABORT;
        }
    }
;

instr_list:
    /* empty */
    | instr_list instr
;

instr:
    scalar_instr
    | vector_instr
    | call_instr
;

/* -------- Scalar instructions -------- */
scalar_instr:
    OPCODE arg_list
    {
        UnifiedInstr *u = new_instr(ctx, $1, 0, 0, $2.data, $2.len, true);
        expand_slot_alias(ctx, u);
        update_slot_types(ctx, u);
        register_stack_alloca(ctx, u);
        int skip_alias_instr = 0;
        if (u->opc == add_i64 && u->operand_count == 2) {
            register_alias(ctx, &u->operands[0], &u->operands[1]);
            skip_alias_instr = 1;
        } else if (u->opc == mov_i64 && (u->operands[1].kind == OP_VEC || u->operands[1].kind == OP_ENV)) {
            register_alias(ctx, &u->operands[0], &u->operands[1]);
            skip_alias_instr = 1;
        } else if (opcoc[u->opc] > 0) {
            for (int i = 0; i < opcoc[u->opc]; ++i) {
                try_unregister_alias(ctx, &u->operands[i]);
            }
        }
        if (u->opc == addci_i32 || u->opc == addci_i64 ||
            u->opc == addcio_i32 || u->opc == addcio_i64 ||
            u->opc == addco_i32 || u->opc == addco_i64 ||
            u->opc == addc1o_i32 || u->opc == addc1o_i64) {
            ctx->carry_on = true;
        }
        if (u->opc == subbi_i32 || u->opc == subbi_i64 ||
            u->opc == subbio_i32 || u->opc == subbio_i64 ||
            u->opc == subbo_i32 || u->opc == subbo_i64 ||
            u->opc == subb1o_i32 || u->opc == subb1o_i64) {
            ctx->borrow_on = true;
        }
        if (skip_alias_instr == 0) {
            op_list_free(&$2);
            append_instr(ctx, u);
        } else {
            free(u);
        }
        $$ = 0;
    }
;

/* -------- Vector instructions -------- */
vector_instr:
    OPCODE VS_TOKEN COMMA ES_TOKEN COMMA arg_list
    {
        UnifiedInstr *u = new_instr(ctx, $1, $2.vs, $4.es, $6.data, $6.len, true);
        expand_slot_alias(ctx, u);
        update_slot_types(ctx, u);
        register_stack_alloca(ctx, u);
        op_list_free(&$6);
        append_instr(ctx, u);
        $$ = 0;
    }
;

/* -------- Call instructions -------- */
call_instr:
    CALL SYMBOL COMMA IMMX COMMA IMMD COMMA arg_list
    {
        OpList pre;
        op_list_init(&pre);
        Operand sym_op = { .kind = OP_SYMBOL, .symbol = $2 };
        op_list_add(&pre, sym_op);
        Operand immx_op = { .kind = OP_IMM, .imm.val = $4 };
        op_list_add(&pre, immx_op);
        Operand immd_op = { .kind = OP_IMM, .imm.val = $6 };
        op_list_add(&pre, immd_op);
        int total = pre.len + $8.len;
        Operand *merged = malloc(total * sizeof(Operand));
        memcpy(merged, pre.data, pre.len * sizeof(Operand));
        memcpy(merged + pre.len, $8.data, $8.len * sizeof(Operand));
        free(pre.data);
        UnifiedInstr *u = new_instr(ctx, $1, 0, 0, merged, total, false);
        expand_slot_alias(ctx, u);
        // Create operands for YMM
        if (IS_YMM_HELPER($2)) {
            size_t sz = sizeof(UnifiedInstr) + 2 * u->operand_count * sizeof(Operand);
            UnifiedInstr *u_ymm = calloc(1, sz);
            u_ymm->opc = u->opc;
            int u_ymm_op_count = 0;
            for (int i = 0; i < TCG_CALL_PREFIX_COUNT; ++i) {
                u_ymm->operands[u_ymm_op_count++] = u->operands[i];
            }
            for (int i = TCG_CALL_PREFIX_COUNT; i < u->operand_count; ++i) {
                if (u->operands[i].kind == OP_VEC) {
                    assert(u->operands[i].vec.idx % 2 == 0 && u->operands[i].vec.offset == 0);
                    u_ymm->operands[u_ymm_op_count++] = u->operands[i];
                    u_ymm->operands[u_ymm_op_count] = u->operands[i];
                    u_ymm->operands[u_ymm_op_count].vec.idx += 1;
                    u_ymm_op_count += 1;
                    continue;
                } else if (u->operands[i].kind == OP_ENV) {
                    VecInfo vinfo = lookup_vector(u->operands[i].env.offset, false);
                    if (vinfo.idx != NON_XMM) {
                        assert(vinfo.offset == 0);
                        u_ymm->operands[u_ymm_op_count++] = u->operands[i];
                        u_ymm->operands[u_ymm_op_count] = u->operands[i];
                        u_ymm->operands[u_ymm_op_count].env.offset += 16;
                        u_ymm_op_count += 1;
                        continue;
                    }
                }
                u_ymm->operands[u_ymm_op_count++] = u->operands[i];
            }
            u_ymm->operand_count = u_ymm_op_count;
            free(u);
            u = u_ymm;
        }
        update_slot_types(ctx, u);
        register_stack_alloca(ctx, u);
        if (u->operands[2].kind == OP_IMM && u->operands[2].imm.val) {
            try_unregister_alias(ctx, &u->operands[3]);
        }
        free(merged);
        op_list_free(&$8);
        append_instr(ctx, u);
        $$ = 0;
    }
;

/* -------- Operand building rules -------- */
slot_op:
    SLOT
    {
        $$.kind = OP_SLOT;
        if ($1.type == SUB_SLOT_TMPL || $1.type == SUB_SLOT_TMPT) {
            $$.slot = get_slot_for(ctx, $1.type, $1.idx);
        } else {
            $$.slot = $1;
        }
    }
;

imm_op:
    IMM
    {
        $$.kind = OP_IMM;
        $$.imm.val = $1;
        $$.imm.op_type = LLVMInvalidType;
    }
    | IMMD
    {
        $$.kind = OP_IMM;
        $$.imm.val = $1;
        $$.imm.op_type = LLVMInvalidType;
    }
    | IMMX
    {
        $$.kind = OP_IMM;
        $$.imm.val = $1;
        $$.imm.op_type = LLVMInvalidType;
    }
    | VS_TOKEN IMMX
    {
        $$.kind = OP_IMM;
        $$.imm.val = $2;
        $$.imm.op_type = LLVMInvalidType;
    }
;

label_op:
    LABEL
    {
        $$.kind = OP_LABEL;
        $$.label = (uint16_t)$1;
    }
;

relop_op:
    RELOP
    {
        $$.kind = OP_RELOP;
        $$.relop = (uint8_t)$1;
    }
;

attr_op:
    attrs
    {
        $$.kind = OP_ATTR;
        $$.attr_info = $1;
        if ($$.attr_info.p.storage.atomic == INVALID_ATOMIC) {
            $$.attr_info.p.storage.atomic = ATOM_IFALIGN;
        }
    }
;

attrs:
    attr
    {
        $$ = $1;
    }
    | attrs PLUS attr
    {
        $$.subt = $3.subt;
        if ($3.subt == SUB_ATTR_STORAGE) {
            $$.p.storage.atomic |= $3.p.storage.atomic;
            $$.p.storage.alignment |= $3.p.storage.alignment;
            $$.p.storage.ext |= $3.p.storage.ext;
            $$.p.storage.size |= $3.p.storage.size;
        } else if ($3.subt == SUB_ATTR_SWAP) {
            $$.p.swap |= $3.p.swap;
        } else {
            assert(0);
        }
    }
;

attr:
    SWAPATTR
    {
        $$ = $1;
    }
    | MEMATTR
    {
        $$ = $1;
    }
;

symbol_op:
    SYMBOL
    {
        $$.kind = OP_SYMBOL;
        $$.symbol = $1;
    }
;

/* new_instr handles OP_ENV+OP_IMM collapse */
env:
    ENV
    {
        $$.kind = OP_ENV;
        $$.env.offset = 0;
        $$.env.op_type = LLVMInvalidType;
    }
;

/* -------- Argument list -------- */
arg_list:
    /* empty */
    {
        op_list_init(&$$);
    }
    | operand
    {
        op_list_init(&$$);
        op_list_add(&$$, $1);
    }
    | arg_list COMMA operand
    {
        $$ = $1;
        op_list_add(&$$, $3);
    }
    | arg_list COMMA
    {
        $$ = $1;
    }
;

operand:
    slot_op   { $$ = $1; }
    | imm_op  { $$ = $1; }
    | label_op { $$ = $1; }
    | relop_op { $$ = $1; }
    | attr_op  { $$ = $1; }
    | symbol_op { $$ = $1; }
    | env      { $$ = $1; }
;

%%

/* ---- Helper functions ---- */
void op_list_init(OpList *l) {
    l->data = NULL;
    l->len = 0;
    l->cap = 0;
}

void op_list_add(OpList *l, Operand op) {
    if (l->len >= l->cap) {
        l->cap = l->cap ? l->cap * 2 : 8;
        l->data = realloc(l->data, l->cap * sizeof(Operand));
    }
    l->data[l->len++] = op;
}

void op_list_free(OpList *l) {
    free(l->data);
    op_list_init(l);
}

void append_instr(TcgContext *ctx, UnifiedInstr *u) {
    instr_list_insert_before(&ctx->instr_head, &ctx->instr_tail, NULL, u);
}

void yyerror(yyscan_t scanner, TcgContext *ctx, const char *s) {
    int line = yyget_lineno(scanner);
    fprintf(stderr, "error: %s in line %d, column %d\n", s, line, column);
    if (lineptr) {
        fprintf(stderr, "%s\n", lineptr);
    }
    for (int i = 0; i < column - 1; i++) {
        fprintf(stderr, "_");
    }
    fprintf(stderr, "^\n");
}
