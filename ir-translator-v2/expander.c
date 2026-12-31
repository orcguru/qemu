/*
 * FIXME Copyright
 */
#include <glib.h>
#include "tcg_context.h"
#include "util.h"
#include "unified_instr.h"
#include "tcg_ast.h"
#include "operand_static_types.h"
#include "mapper_util.h"
#include "i386_cpu.h"
#include "qemu_cpu_sizes.h"

extern int cfg_xmm_count;

void sanity_check_op_type_solid(const TcgContext *ctx) {
    for (const UnifiedInstr *u = ctx->instr_head; u; u = u->next) {
        for (int i = 0; i < u->operand_count; ++i) {
            const Operand *op = &u->operands[i];
            if (op->kind == OP_SLOT) {
                assert(op->slot.op_type);
            } else if (op->kind == OP_VEC) {
                assert(op->vec.op_type);
            } else if (op->kind == OP_ENV) {
                assert(op->env.op_type);
            }       
        }
    }
}

#define EMIT_INSTR_BEFORE(ctx, hp, tp, u, opc, vs, es, ...)                 \
    do {                                                                    \
        Operand _ops[] = { __VA_ARGS__ };                                   \
        size_t _cnt = sizeof(_ops) / sizeof(_ops[0]);                       \
        UnifiedInstr *_u = new_instr(ctx, opc, vs, es, _ops, _cnt, false);         \
        const UnifiedInstr *u_orig = u;                                     \
        if (u_orig) {                                                       \
            _u->uidx = u_orig->uidx;                                        \
        } else {                                                            \
            _u->uidx = -1;                                                  \
        }                                                                   \
        expand_slot_alias(ctx, _u);                                         \
        update_slot_types(ctx, _u);                                         \
        register_vec_spare_stack_alloca(ctx, _u);                           \
        instr_list_insert_before(hp, tp, u, _u);                            \
    } while (0)

#define EMIT_INSTR_APPEND_LIST(ctx, list, opc, vs, es, ...)                 \
    do {                                                                    \
        Operand _ops[] = { __VA_ARGS__ };                                   \
        size_t _cnt = sizeof(_ops) / sizeof(_ops[0]);                       \
        UnifiedInstr *_u = new_instr(ctx, opc, vs, es, _ops, _cnt, false);         \
        expand_slot_alias(ctx, _u);                                         \
        update_slot_types(ctx, _u);                                         \
        func_list_append(list, _u);                                         \
    } while (0)

#define SLOT_OP(ty, index)  ((Operand){ .kind = OP_SLOT, .slot.type = (ty), .slot.idx = (index) })
#define VEC_OP(index, off)   ((Operand){ .kind = OP_VEC, .vec.idx = (index), .vec.offset = (off)  })
// Use SLOT_OP_EXTRA to copy from existing operand
#define SLOT_OP_EXTRA(ty, index, op_ty)                           \
            ((Operand){ .kind = OP_SLOT, .slot.type = (ty), .slot.idx = (index), .slot.op_type = (op_ty) })
#define IMM_OP(value)       ((Operand){ .kind = OP_IMM,   .imm.val = (value) })
#define ENV_OP(off)         ((Operand){ .kind = OP_ENV,   .env.offset = (off) })
#define LABEL_OP(lbl)       ((Operand){ .kind = OP_LABEL, .label = (lbl) })
#define RELOP_OP(r)         ((Operand){ .kind = OP_RELOP, .relop = (r) })
#define SYMBOL_OP(sym)      ((Operand){ .kind = OP_SYMBOL, .symbol = (sym) })
#define ARG_OP(pos, ty)     ((Operand){ .kind = OP_ARG, .arg.idx = (pos), .arg.op_type = (ty) })
#define ATTR_STORAGE_OP(nonatomic, align, sz, e)                           \
    ((Operand){ .kind = OP_ATTR, .attr_info = {                            \
        .subt = SUB_ATTR_STORAGE,                                          \
        .p.storage = { .atomic = (nonatomic), .alignment = (align), .size = (sz), .ext = (e) } \
    }})

static inline UnifiedInstr *get_single_target_opc(const TcgContext *ctx, OpCodeType opc) {
    for (UnifiedInstr *u = ctx->instr_head; u; u = u->next) {
        if (u->opc == opc)
            return u;
    }
    return NULL;
}

void expand_div(TcgContext *ctx) {
    bool got_div = false;
    int last_label = -1;
    UnifiedInstr *u = ctx->instr_head;
    while (u) {
        if (u->opc > DIV_BEGIN && u->opc < DIV_END) {
            got_div = true;
        }
        if (u->opc == set_label) {
            int label = (int)(u->operands[u->operand_count - 1].label);
            if (label >= last_label) {
                last_label = label;
            }
        }
        u = u->next;
    }
    if (!got_div) {
        return;
    }
    int trap_label = last_label + 1;
    u = ctx->instr_head;
    while (u) {
        if (!(u->opc > DIV_BEGIN && u->opc < DIV_END)) {
            u = u->next;
            continue;
        }
        /*
         * Add per instruction check
         */
        bool is_32bit = (u->opc == divs_i32 || u->opc == divu_i32 ||
                         u->opc == divs2_i32 || u->opc == divu2_i32 ||
                         u->opc == rems_i32 || u->opc == remu_i32);
        // - CHECK division by zero
        // brcond_i32/64 division,0,eq,L<TRAP>
        Operand division = (u->opc == divs_i32 || u->opc == divs_i64 ||
                            u->opc == divu_i32 || u->opc == divu_i64 ||
                            u->opc == rems_i32 || u->opc == rems_i64 ||
                            u->opc == remu_i32 || u->opc == remu_i64) ? u->operands[2] : u->operands[4];
        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? brcond_i32 : brcond_i64, 0, 0, division, IMM_OP(0), RELOP_OP(eq), LABEL_OP(trap_label));

        // - CHECK overflow INT_MIN / -1
        if (u->opc == divs_i32 || u->opc == divs_i64 ||
            u->opc == divs2_i32 || u->opc == divs2_i64 ||
            u->opc == rems_i32 || u->opc == rems_i64) {
            int b1 = get_next_tmp_idx(ctx);
            int b2 = get_next_tmp_idx(ctx);
            // setcond b1,division,-1ULL,eq
            EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? setcond_i32 : setcond_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, b1), division, IMM_OP(-1ULL), RELOP_OP(eq));

            if (u->opc == divs_i32 || u->opc == divs_i64 || u->opc == rems_i32 || u->opc == rems_i64) {
                // setcond b2,numerator,(1<<(bit_count-1)),eq
                EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? setcond_i32 : setcond_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, b2), u->operands[1], IMM_OP(1ULL << (is_32bit ? 31 : 63)), RELOP_OP(eq));
            } else {
                int b3 = get_next_tmp_idx(ctx);
                // setcond b2,nh,(1<<(bit_count-1)),eq
                EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? setcond_i32 : setcond_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, b2), u->operands[3], IMM_OP(1ULL << (is_32bit ? 31 : 63)), RELOP_OP(eq));

                // setcond b2,nl,0,eq
                EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? setcond_i32 : setcond_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, b3), u->operands[2], IMM_OP(0), RELOP_OP(eq));

                // and b2,b2,b3
                EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? and_i32 : and_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, b2), SLOT_OP(SUB_SLOT_TMP, b2), SLOT_OP(SUB_SLOT_TMP, b3));
            }

            // and b1,b1,b2
            EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? and_i32 : and_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, b1), SLOT_OP(SUB_SLOT_TMP, b1), SLOT_OP(SUB_SLOT_TMP, b2));

            // brcond_i32/64 b1,1,eq,L<TRAP>
            EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, is_32bit ? brcond_i32 : brcond_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, b1), IMM_OP(1), RELOP_OP(eq), LABEL_OP(trap_label));
        }

        // - Add <TRAP> number for later check of result overflow
        if (u->opc == divs2_i32 || u->opc == divs2_i64 ||
            u->opc == divu2_i32 || u->opc == divu2_i64) {
            Operand trap;
            trap.kind = OP_LABEL;
            trap.label = trap_label;
            UnifiedInstr *u_with_trap = clone_instr_optional_operands(u, 1, trap);
            instr_list_insert_before(&(ctx->instr_head), &(ctx->instr_tail), u, u_with_trap);
            instr_list_remove_and_free(&(ctx->instr_head), &(ctx->instr_tail), u);
            u = u_with_trap;
        }
        u = u->next;
    }
    // Add trap
    // set_label <TRAP>
    // call raise_exception,0xa,0,env,0
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, NULL, set_label, 0, 0, LABEL_OP(trap_label));
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, NULL, call, 0, 0, SYMBOL_OP(helper_raise_exception), IMM_OP(0xa), IMM_OP(0), ENV_OP(0), IMM_OP(0));
}

void expand_push_ret_addr(TcgContext *ctx) {
    UnifiedInstr *u = get_single_target_opc(ctx, push_ret_addr);
    if (!u) {
        return;
    }
    int tmp2 = get_next_tmp_idx(ctx);
    int tmp3 = get_next_tmp_idx(ctx);

    // - LOAD the shadow stack ptr
    // ld_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, ld_i64, 0, 0,
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

    // - ALLOCATE an entry on the shadow stack
    // add_i64 tmp_N2,tmp_N2,-8UL
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, add_i64, 0, 0,
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        IMM_OP(-8ULL));

    // - STORE x64_ret_addr into the entry
    // qemu_st_i64 op0,tmp_N2,attr:ATOM_IFALIGN,ALIGN_8,SRC8B
    assert(u->operands[0].kind == OP_SLOT);
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, qemu_st_i64, 0, 0,
        SLOT_OP_EXTRA(u->operands[0].slot.type, u->operands[0].slot.idx, u->operands[0].slot.op_type),
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_8, SRC8B, ZERO));

    // - ALLOCATE an entry on the shadow stack
    // add_i64 tmp_N2,tmp_N2,-8UL
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, add_i64, 0, 0,
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        IMM_OP(-8ULL));

    // - GET the address of return
    // func_addr tmp_N3,op1,0
    assert(u->operands[1].kind == OP_IMM);
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, func_addr, 0, 0,
        SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp3, LLVMFuncPtr),
        IMM_OP(u->operands[1].imm.val),
        IMM_OP(0));

    // - STORE the address of return into the entry
    // qemu_st_i64 tmp_N3,tmp_N2,attr:ATOM_IFALIGN,ALIGN_8,SRC8B
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, qemu_st_i64, 0, 0,
        SLOT_OP(SUB_SLOT_TMP, tmp3),
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_8, SRC8B, ZERO));

    // - UPDATE the shadow stack ptr
    // st_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, st_i64, 0, 0,
        SLOT_OP(SUB_SLOT_TMP, tmp2),
        ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

    instr_list_remove_and_free(&ctx->instr_head, &ctx->instr_tail, u);
}

void expand_ret(TcgContext *ctx) {
    UnifiedInstr *u = get_single_target_opc(ctx, ret);
    if (!u) {
        return;
    }
    int tmp2 = get_next_tmp_idx(ctx);
    int tmp3 = get_next_tmp_idx(ctx);
    int tmp4 = get_next_tmp_idx(ctx);

    // - LOAD the shadow stack ptr
    // ld_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, ld_i64, 0, 0,
                      SLOT_OP(SUB_SLOT_TMP, tmp2),
                      ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

    // - LOAD the address of return
    // qemu_ld_i64 tmp_N3,tmp_N2,attr:ATOM_IFALIGN,ALIGN_8,SRC8B
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, qemu_ld_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, tmp3), SLOT_OP(SUB_SLOT_TMP, tmp2), ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_8, SRC8B, ZERO));

    // - POP the shadow stack
    // add_i64 tmp_N2,tmp_N2,8ULL
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, add_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, tmp2), SLOT_OP(SUB_SLOT_TMP, tmp2), IMM_OP(8ULL));

    // - LOAD the x64_ret_addr
    // qemu_ld_i64 tmp_N4,tmp_N2,attr:ATOM_IFALIGN,ALIGN_8,SRC8B
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, qemu_ld_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, tmp4), SLOT_OP(SUB_SLOT_TMP, tmp2), ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_8, SRC8B, ZERO));

    // - POP the shadow stack
    // add_i64 tmp_N2,tmp_N2,8ULL
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, add_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, tmp2), SLOT_OP(SUB_SLOT_TMP, tmp2), IMM_OP(8ULL));

    // - UPDATE the shadow stack ptr
    // st_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, st_i64, 0, 0,
                      SLOT_OP(SUB_SLOT_TMP, tmp2),
                      ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

    // - CHECK if lookup is needed
    // brcond_i64 op0,tmp_N4,ne,L0
    assert(u->operands[0].kind == OP_SLOT);
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, brcond_i64, 0, 0, SLOT_OP_EXTRA(u->operands[0].slot.type, u->operands[0].slot.idx, u->operands[0].slot.op_type), SLOT_OP(SUB_SLOT_TMP, tmp4), RELOP_OP(ne), LABEL_OP(0));

    // - TAIL call
    // tail_call_qemuaot tmp_N3,0,0
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, tail_call_qemuaot, 0, 0,
                      SLOT_OP(SUB_SLOT_TMP, tmp3),
                      IMM_OP(0),
                      IMM_OP(0));

    // - LOOKUP return address
    // set_label L0
    // call jmp_ind,0x1,0,env,op0
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, set_label, 0, 0, LABEL_OP(0));
    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, call, 0, 0, SYMBOL_OP(helper_jmp_ind), IMM_OP(0x1), IMM_OP(0),
                      ENV_OP(0), SLOT_OP_EXTRA(u->operands[0].slot.type, u->operands[0].slot.idx, u->operands[0].slot.op_type));

    instr_list_remove_and_free(&ctx->instr_head, &ctx->instr_tail, u);
}

extern int get_cf_parallel_setting(void);
void expand_parallel_check(TcgContext *ctx) {
    if (!get_cf_parallel_setting()) {
        return;
    }
    bool got_brcond = false;
    uint16_t max_label = 0;
    UnifiedInstr *u = ctx->instr_head;
    while (u) {
        if (u->opc == brcond_i64 || u->opc == brcond_i32) {
            got_brcond = true;
        } else if (u->opc == set_label) {
            assert(u->operands[0].kind == OP_LABEL);
            if (u->operands[0].label > max_label) {
                max_label = u->operands[0].label;
            }
        }
        u = u->next;
    }
    if (!got_brcond) {
        return;
    }
    // Insert aot_park check
    u = ctx->instr_head;
    while (u) {
        if (u->opc != jmp_direct) {
            u = u->next;
            continue;
        }
        uint16_t next_label = ++max_label;
        int tmp1 = get_next_tmp_idx(ctx);

        // - GET CPUState.exit_request
        // ld8u_i64 tmp_N1,env,$0xb7f
        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, ld8u_i64, 0, 0,
                          SLOT_OP(SUB_SLOT_TMP, tmp1),
                          ENV_OP(0), IMM_OP(-(QEMU_SIZEOF_CPUSTATE - QEMU_OFFSETOF_CPUSTATE_EXIT_REQUEST)));

        // - Branch to jmp_direct when exit_request is off
        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, brcond_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, tmp1), IMM_OP(0), RELOP_OP(eq), LABEL_OP(next_label));

        // - Call helper_aot_park since exit_request is on
        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, call, 0, 0, SYMBOL_OP(helper_aot_park), IMM_OP(0), IMM_OP(0), ENV_OP(0));

        // - Branch target
        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, set_label, 0, 0, LABEL_OP(next_label));

        u = u->next;
    }
}

void expand_jmp_direct(TcgContext *ctx) {
    UnifiedInstr *u = ctx->instr_head;
    while (u) {
        if (u->opc != jmp_direct) {
            u = u->next;
            continue;
        }
        int tmp1 = get_next_tmp_idx(ctx);

        // - GET the address of return
        // func_addr tmp_N1,op0,0
        assert(u->operands[0].kind == OP_IMM);
        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, func_addr, 0, 0,
            SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp1, LLVMFuncPtr),
            IMM_OP(u->operands[0].imm.val),
            IMM_OP(0));

        // - TAIL call
        // tail_call_qemuaot tmp_N1,0,0
        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, u, tail_call_qemuaot, 0, 0,
                          SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp1, LLVMFuncPtr),
                          IMM_OP(0),
                          IMM_OP(0));

        UnifiedInstr *next = u->next;
        instr_list_remove_and_free(&ctx->instr_head, &ctx->instr_tail, u);
        u = next;
    }
}

static int get_def_tmp_indices(const UnifiedInstr *u, int *out_idx, int out_cnt) {
    int ret_cnt = 0;
    if (u->opc == call &&
        u->operands[TCG_CALL_OUT_FLAG_IDX].kind == OP_IMM && u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) {
        for (int i = TCG_CALL_PREFIX_COUNT; i < (TCG_CALL_PREFIX_COUNT + u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val); ++i) {
            if (u->operands[i].kind == OP_SLOT && u->operands[i].slot.type == SUB_SLOT_TMP) {
                out_idx[ret_cnt++] = u->operands[i].slot.idx;
            }
        }
    } else {
        for (int i = 0; i < opcoc[u->opc]; ++i) {
            if (u->operands[i].kind == OP_SLOT && u->operands[i].slot.type == SUB_SLOT_TMP) {
                out_idx[ret_cnt++] = u->operands[i].slot.idx;
            }
        }
    }
    return ret_cnt;
}

static int get_use_tmp_indices(const UnifiedInstr *u, int *out_idx, int out_cnt) {
    int ret_cnt = 0;
    int in_idx = 0;
    if (u->opc == call) {
        in_idx = get_first_input_idx_on_call(u);
    } else {
        in_idx = opcoc[u->opc];
    }
    for (int i = in_idx; i < u->operand_count; ++i) {
        if (u->operands[i].kind == OP_SLOT && u->operands[i].slot.type == SUB_SLOT_TMP) {
            out_idx[ret_cnt++] = u->operands[i].slot.idx;
        }
    }
    return ret_cnt;
}

void build_per_instr_masks_collect_use_def(TcgContext *ctx) {
    int n = 0;
    UnifiedInstr *u = ctx->instr_head;
    while (u) { n++; u = u->next; }
    ctx->num_instrs = n;

    int max_tmp = ctx->next_tmp_idx;
    int words = (max_tmp + 63) / 64;
    ctx->words_needed = words;

    ctx->def_mask = calloc(n * words, sizeof(uint64_t));
    ctx->use_mask = calloc(n * words, sizeof(uint64_t));
    ctx->reaching_def_exclude_self_def = calloc(n * words, sizeof(uint64_t));
    ctx->forward_use = calloc(n * words, sizeof(uint64_t));
    ctx->unexpected_branch = calloc(n, sizeof(bool));
    GHashTable *label_tracking = g_hash_table_new(NULL, NULL);

    int idx = 0;
    u = ctx->instr_head;
    while (u) {
        if (u->opc == set_label) {
            assert(u->operands[0].kind == OP_LABEL);
            uint16_t label = u->operands[0].label;
            assert(!g_hash_table_contains(label_tracking, (gconstpointer)(long)label));
            g_hash_table_insert(label_tracking, (gpointer)(long)label, (gpointer)(long)idx);
        } else if (u->opc == br || u->opc == brcond_i32 || u->opc == brcond_i64) {
            assert(u->operands[u->operand_count - 1].kind == OP_LABEL);
            uint16_t label = u->operands[u->operand_count - 1].label;
            if (g_hash_table_contains(label_tracking, (gconstpointer)(long)label)) {
                int label_idx = (int)(long)g_hash_table_lookup(label_tracking, (gpointer)(long)label);
                for (int i = label_idx; i < idx; ++i)
                    ctx->unexpected_branch[i] = true;
            }
        }
        int def_indices[2];
        int def_cnt = get_def_tmp_indices(u, def_indices, sizeof(def_indices)/sizeof(int));
        for (int i = 0; i < def_cnt; i++)
            set_bit(&ctx->def_mask[idx * words], def_indices[i]);
        int use_indices[16];
        int use_cnt = get_use_tmp_indices(u, use_indices, sizeof(use_indices)/sizeof(int));
        for (int i = 0; i < use_cnt; i++)
            set_bit(&ctx->use_mask[idx * words], use_indices[i]);

        u = u->next;
        idx++;
    }
    // Setup USE/DEF
    uint64_t *accum = calloc(words, sizeof(uint64_t));
    for (int i = 0; i < n; i++) {
        copy_mask(&ctx->reaching_def_exclude_self_def[i * words], accum, words);
        clear_mask(&ctx->reaching_def_exclude_self_def[i * words], &ctx->def_mask[i * words], words);
        or_mask(accum, &ctx->def_mask[i * words], words);
    }
    memset(accum, 0, (words * sizeof(uint64_t)));
    for (int i = n - 1; i >= 0; i--) {
        copy_mask(&ctx->forward_use[i * words], accum, words);
        or_mask(accum, &ctx->use_mask[i * words], words);
    }
    free(accum);
    g_hash_table_destroy(label_tracking);
}

#define TMP_SLOT_PRESERVE_OFFSET_MAX      (4096 - 32)

/*
 * NOTICE: LLVM IR should store zero into stack alloca to avoid potential
 * poison value in case unexpected branch confused the dummy reaching-def
 * analysis
 */
void expand_tmp_slot_preservation(TcgContext *ctx) {
    uint64_t *buf = calloc(ctx->words_needed, sizeof(uint64_t));
    UnifiedInstr *u = ctx->instr_head;
    int uidx = 0;
    while (u) {
        if (u->opc != call) {
            u = u->next;
            uidx += 1;
            continue;
        }
        UnifiedInstr *c = u;
        u = u->next;

        // Below three helpers need shadow stack to pass argument
        // -helper_atomic_cmpxchgo_be
        // -helper_atomic_cmpxchgo_le
        // -helper_nonatomic_cmpxchgo
        assert(c->operands[0].kind == OP_SYMBOL);
        HelperType h = c->operands[0].symbol;
        int ss_arg_cnt = 0;
        if (!HELPER_TEMPLATE_ENABLED(h)) {
            if (helper_arg_type[h][MAX_QEMUAOT_PARAM_CNT - 1] != LLVMInvalidType) {
                int total_arg_cnt = 1;
                for (int i = 0; i < MAX_HELPER_PARAM_CNT; ++i) {
                    if (helper_arg_type[h][i] != LLVMInvalidType) {
                        total_arg_cnt += 1;
                    }
                }
                ss_arg_cnt = total_arg_cnt - MAX_QEMUAOT_PARAM_CNT;
            }
        }

        uint64_t accumulated = 0;
        for (int i = 0; i < ctx->words_needed; ++i) {
            buf[i] = ctx->reaching_def_exclude_self_def[uidx * ctx->words_needed + i] & (ctx->unexpected_branch[uidx] ? -1UL : ctx->forward_use[uidx * ctx->words_needed + i]);
            accumulated |= buf[i];
        }
        // Instructions to backup slot contents
        if (accumulated) {
            uint64_t tmp_slot_preserve_offset = 16 + 16 * ss_arg_cnt;
            int tmp2 = get_next_tmp_idx(ctx);
            int tmp3 = get_next_tmp_idx(ctx);
            // - LOAD the shadow stack ptr
            // ld_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
            EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c, ld_i64, 0, 0,
                              SLOT_OP(SUB_SLOT_TMP, tmp2),
                              ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

            for (int i = 0; i < ctx->next_tmp_idx; ++i) {
                if (test_bit(buf, i)) {
                    assert(g_hash_table_contains(ctx->stack_type_map, (gconstpointer)(long)i));
                    LLVMType current_ty = (LLVMType)(long)g_hash_table_lookup(ctx->stack_type_map, (gpointer)(long)i);
                    if (current_ty == LLVMFuncPtr) {
                        continue;
                    }
                    // - CALCULATE negative offset into the shadow stack
                    // sub_i64 tmp_N3, tmp_N2, $tmp_slot_preserve_offset
                    assert(tmp_slot_preserve_offset < TMP_SLOT_PRESERVE_OFFSET_MAX);
                    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c, sub_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, tmp3), SLOT_OP(SUB_SLOT_TMP, tmp2), IMM_OP(tmp_slot_preserve_offset));
                    tmp_slot_preserve_offset += 16;
                    SrcSizeType src_sz = INVALID_SRCSIZE;
                    switch (current_ty) {
                    case LLVMInt64:
                    case LLVMVector8xi8:
                    case LLVMVector4xi16:
                    case LLVMVector2xi32:
                    case LLVMVector1xi64:
                        src_sz += (SRC8B - SRC4B);
                    case LLVMInt32:
                        src_sz += (SRC4B - SRC2B);
                    case LLVMInt16:
                        src_sz += (SRC2B - SRC1B);
                    case LLVMInt8:
                        src_sz += (SRC1B - INVALID_SRCSIZE);
                        // - BACKUP tmp slot
                        // qemu_st_i64 i,tmp_N3,attr:ATOM_IFALIGN,ALIGN_16,$src_sz
                        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c, qemu_st_i64, 0, 0,
                            SLOT_OP(SUB_SLOT_TMP, i),
                            SLOT_OP(SUB_SLOT_TMP, tmp3),
                            ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_16, src_sz, ZERO));
                        break;
                    case LLVMVector16xi8:
                    case LLVMVector8xi16:
                    case LLVMVector4xi32:
                    case LLVMVector2xi64:
                        // - BACKUP tmp slot
                        // st_vec v128,e8,tmp_i,tmp_N3
                        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c, st_vec, 128, 8,
                            SLOT_OP(SUB_SLOT_TMP, i),
                            SLOT_OP(SUB_SLOT_TMP, tmp3));
                        break;
                    default:
                        assert(0);
                    }
                }
            }
        }
        // Instructions to restore slot contents
        if (accumulated) {
            UnifiedInstr *c_next = c->next;
            uint64_t tmp_slot_preserve_offset = 16 + 16 * ss_arg_cnt;
            int tmp2 = get_next_tmp_idx(ctx);
            int tmp3 = get_next_tmp_idx(ctx);
            // - LOAD the shadow stack ptr
            // ld_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
            EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c_next, ld_i64, 0, 0,
                              SLOT_OP(SUB_SLOT_TMP, tmp2),
                              ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

            for (int i = 0; i < ctx->next_tmp_idx; ++i) {
                if (test_bit(buf, i)) {
                    assert(g_hash_table_contains(ctx->stack_type_map, (gconstpointer)(long)i));
                    LLVMType current_ty = (LLVMType)(long)g_hash_table_lookup(ctx->stack_type_map, (gpointer)(long)i);
                    if (current_ty == LLVMFuncPtr) {
                        continue;
                    }
                    // - CALCULATE negative offset into the shadow stack
                    // sub_i64 tmp_N3, tmp_N2, $tmp_slot_preserve_offset
                    assert(tmp_slot_preserve_offset < TMP_SLOT_PRESERVE_OFFSET_MAX);
                    EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c_next, sub_i64, 0, 0, SLOT_OP(SUB_SLOT_TMP, tmp3), SLOT_OP(SUB_SLOT_TMP, tmp2), IMM_OP(tmp_slot_preserve_offset));
                    tmp_slot_preserve_offset += 16;
                    SrcSizeType src_sz = INVALID_SRCSIZE;
                    switch (current_ty) {
                    case LLVMInt64:
                    case LLVMVector8xi8:
                    case LLVMVector4xi16:
                    case LLVMVector2xi32:
                    case LLVMVector1xi64:
                        src_sz += (SRC8B - SRC4B);
                    case LLVMInt32:
                        src_sz += (SRC4B - SRC2B);
                    case LLVMInt16:
                        src_sz += (SRC2B - SRC1B);
                    case LLVMInt8:
                        src_sz += (SRC1B - INVALID_SRCSIZE);
                        // - RESTORE tmp slot
                        // qemu_ld_i64 i,tmp_N3,attr:ATOM_IFALIGN,ALIGN_16,$src_sz
                        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c_next, qemu_ld_i64, 0, 0,
                            SLOT_OP(SUB_SLOT_TMP, i),
                            SLOT_OP(SUB_SLOT_TMP, tmp3),
                            ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_16, src_sz, ZERO));
                        break;
                    case LLVMVector16xi8:
                    case LLVMVector8xi16:
                    case LLVMVector4xi32:
                    case LLVMVector2xi64:
                        // - RESTORE tmp slot
                        // ld_vec v128,e8,tmp_i,tmp_N3
                        EMIT_INSTR_BEFORE(ctx, &ctx->instr_head, &ctx->instr_tail, c_next, ld_vec, 128, 8,
                            SLOT_OP(SUB_SLOT_TMP, i),
                            SLOT_OP(SUB_SLOT_TMP, tmp3));
                        break;
                    default:
                        assert(0);
                    }
                }
            }
        }
        uidx += 1;
    }
    free(buf);
}

/*
 * -----------------------------------------------------------------
 *  Label tracker: dynamic array (replaces GHashTable)
 * -----------------------------------------------------------------
 *
 * Each entry tracks a label number and its "seen" status (0 or 1).
 * The array is kept sorted by label so that lookup/insert are O(log n)
 * and iteration is trivially ordered.
 */
typedef struct {
    uint16_t label;
    uint8_t  value;
} LabelTrackerEntry;

typedef struct {
    LabelTrackerEntry *data;
    int len;
    int cap;
} LabelTracker;

static void label_tracker_init(LabelTracker *lt) {
    lt->data = NULL;
    lt->len = 0;
    lt->cap = 0;
}

static void label_tracker_free(LabelTracker *lt) {
    free(lt->data);
    lt->data = NULL;
    lt->len = 0;
    lt->cap = 0;
}

static int label_tracker_find(const LabelTracker *lt, uint16_t label) {
    for (int i = 0; i < lt->len; i++) {
        if (lt->data[i].label == label)
            return i;
    }
    return -1;
}

static bool label_tracker_contains(const LabelTracker *lt, uint16_t label) {
    return label_tracker_find(lt, label) >= 0;
}

static void label_tracker_insert(LabelTracker *lt, uint16_t label, uint8_t value) {
    assert(!label_tracker_contains(lt, label));
    if (lt->len >= lt->cap) {
        lt->cap = lt->cap ? lt->cap * 2 : 8;
        lt->data = realloc(lt->data, lt->cap * sizeof(LabelTrackerEntry));
    }
    lt->data[lt->len].label = label;
    lt->data[lt->len].value = value;
    lt->len++;
}

/* Find the first entry whose value is 0. Returns -1 if none. */
static int label_tracker_find_zero(const LabelTracker *lt) {
    for (int i = 0; i < lt->len; i++) {
        if (lt->data[i].value == 0)
            return i;
    }
    return -1;
}

static inline bool is_instr_end_of_control_flow(const UnifiedInstr *u) {
    if (u->opc == tail_call_qemuaot)
        return true;
    if (u->opc == call) {
        assert(u->operands[0].kind == OP_SYMBOL);
        HelperType h = u->operands[0].symbol;
        if (HELPER_TEMPLATE_ENABLED_NOSPLIT(h))
            return false;
        else
            return true;
    }
    return false;
}

/*
 * Locate the instruction of the first still-unprocessed label (value == 0).
 * Returns the corresponding set_label instruction from the original list,
 * or NULL if every label has been processed.
 */
static const UnifiedInstr *get_next_missing_label_instr(const TcgContext *ctx,
                                                        const LabelTracker *lt) {
    int idx = label_tracker_find_zero(lt);
    if (idx < 0)
        return NULL;
    uint16_t label = lt->data[idx].label;
    for (const UnifiedInstr *u = ctx->instr_head; u; u = u->next) {
        if (u->opc == set_label) {
            assert(u->operands[0].kind == OP_LABEL);
            if (u->operands[0].label == label)
                return u;
        }
    }
    assert(0);
    return NULL;
}

static void collect_func_instr_list_for_llvm(TcgContext *ctx,
                                             const UnifiedInstr *next);

static void emulate_control_flow(TcgContext *ctx,
                         const UnifiedInstr *cur,
                         FuncInstrList *list,
                         LabelTracker *lt) {
    while (cur) {
        /*
         * For set_label, it is possible that the label has been emitted
         * due to fall-through path. In that case, we simply branch to it
         */
        if (cur->opc == set_label) {
            assert(cur->operands[cur->operand_count - 1].kind == OP_LABEL);
            uint16_t label = cur->operands[cur->operand_count - 1].label;
            if (label_tracker_contains(lt, label)) {
                int idx = label_tracker_find(lt, label);
                if (lt->data[idx].value == 1) {
                    // Label already exists, add br label
                    UnifiedInstr *u = clone_instr_optional_operands(cur, 0);
                    u->opc = br;
                    func_list_append(list, u);
                    break;
                }
            }
            // If the last instruction is not end of control flow or
            // the set_label is the first one, add br
            if (!list->tail || (list->tail && !is_instr_end_of_control_flow(list->tail) &&
                !(list->tail->opc == br || list->tail->opc == brcond_i64 || list->tail->opc == brcond_i32))) {
                UnifiedInstr *u = clone_instr_optional_operands(cur, 0);
                u->opc = br;
                func_list_append(list, u);
            }
        }
        UnifiedInstr *copy = clone_instr_optional_operands(cur, 0);
        func_list_append(list, copy);
        if (is_instr_end_of_control_flow(cur)) {
            const UnifiedInstr *label_u;
            while ((label_u = get_next_missing_label_instr(ctx, lt))) {
                emulate_control_flow(ctx, label_u, list, lt);
            }
            if (cur->opc == call && !helper_runtime_does_not_return[cur->operands[0].symbol]) {
                collect_func_instr_list_for_llvm(ctx, cur->next);
            }
            return;
        } else if (cur->opc == br || cur->opc == brcond_i32 || cur->opc == brcond_i64) {
            assert(cur->operands[cur->operand_count - 1].kind == OP_LABEL);
            uint16_t label = cur->operands[cur->operand_count - 1].label;
            if (!label_tracker_contains(lt, label)) {
                label_tracker_insert(lt, label, 0);
            }
        } else if (cur->opc == set_label) {
            assert(cur->operands[cur->operand_count - 1].kind == OP_LABEL);
            uint16_t label = cur->operands[cur->operand_count - 1].label;
            if (label_tracker_contains(lt, label)) {
                int idx = label_tracker_find(lt, label);
                assert(lt->data[idx].value == 0);
                lt->data[idx].value = 1;
            } else {
                label_tracker_insert(lt, label, 1);
            }
        }
        cur = cur->next;
    }
    return;
}

/* Recursively collect LLVM functions */
static void collect_func_instr_list_for_llvm(TcgContext *ctx,
                                             const UnifiedInstr *next) {
    if (!next)
        return;

    for (int i = 0; i < ctx->llvm_func_set.num_lists; ++i) {
        if (ctx->llvm_func_set.lists[i].head_uidx == next->uidx) {
            return;
        }
    }

    FuncInstrList result;
    func_list_init(&result);
    int func_idx = get_next_func_list_idx(ctx);
    const UnifiedInstr *cur = next;
    // Early info for dedup
    ctx->llvm_func_set.lists[func_idx].head_uidx = cur->uidx;
    LabelTracker lt;
    label_tracker_init(&lt);
    emulate_control_flow(ctx, cur, &result, &lt);
    label_tracker_free(&lt);
    // LLVM function is setup lazily
    ctx->llvm_func_set.lists[func_idx] = result;
}

void expand_llvm_func(TcgContext *ctx) {
    collect_func_instr_list_for_llvm(ctx, ctx->instr_head);
}

int lookup_next_func_idx(const TcgContext *ctx,
                         const UnifiedInstr *u) {
    // Lookup the index of the next instruction from instr_head list
    uint32_t next_idx = -1;
    for (const UnifiedInstr *i = ctx->instr_head; i; i = i->next) {
        if (i->uidx == u->uidx &&
            (i->opc == u->opc || (i->opc == call && u->opc == tail_call_qemuaot)) &&
            i->next) {
            next_idx = i->next->uidx;
            break;
        }
    }
    assert(next_idx != -1);
    for (int i = 0; i < ctx->llvm_func_set.num_lists; ++i) {
        const UnifiedInstr *ui = ctx->llvm_func_set.lists[i].head;
        if (!ui) {
            continue;
        }
        if (ui->uidx == next_idx) {
            return i;
        } else {
            while (ui && ui->uidx == -1 && ui->next) {
                ui = ui->next;
            }
            if (ui && ui->uidx == next_idx) {
                return i;
            }
        }
    }
    debug_print_instr(ctx, "at error");
    assert(0);
    return -1;
}

int get_vector_spill_info(const UnifiedInstr *u,
                          Operand *env_vecs,
                          Operand *spare_vecs,
                          int cnt) {
    assert(u->opc == call && u->operands[0].kind == OP_SYMBOL);
    bool is_ymm = IS_YMM_HELPER(u->operands[0].symbol);
    int rc = 0;
    uint32_t vec_valid = 0;
    // Collect all vectors being used in current instruction
    for (int i = 0; i < u->operand_count; ++i) {
        if (u->operands[i].kind == OP_VEC) {
            vec_valid |= (1 << u->operands[i].vec.idx);
        }
    }
    // Allocate spare vector for ENV pointers
    for (int i = 0; i < u->operand_count; ++i) {
        if (u->operands[i].kind == OP_ENV) {
            VecInfo vinfo = lookup_vector(u->operands[i].env.offset, false);
            if (vinfo.idx != NON_XMM) {
                bool dup = false;
                for (int j = 0; j < rc; ++j) {
                    if (env_vecs[j].env.offset == u->operands[i].env.offset) {
                        dup = true;
                        break;
                    }
                }
                if (dup)
                    continue;

                // pcmpistrm implicitly writes to xmm0, skip the first pair of vectors
                int spare_idx = 2;
                for (; spare_idx < (cfg_xmm_count * 2); spare_idx += (is_ymm ? 1 : 2)) {
                    if ((vec_valid & (1 << spare_idx)) == 0) {
                        break;
                    }
                }
                assert(spare_idx < (cfg_xmm_count * 2));
                vec_valid |= (1 << spare_idx);

                // Do update mapping info
                env_vecs[rc] = u->operands[i];
                spare_vecs[rc].kind = OP_VEC;
                spare_vecs[rc].vec.idx = spare_idx;
                spare_vecs[rc].vec.offset = 0;
                rc += 1;
                assert(rc <= cnt);
            }
        }
    }
    return rc;
}

/*
 * Setup additional argument type and name for
 * template trampoline with next_call
 * sub-qemuaot-func with return_value
 */
void setup_additional_param(FuncInstrList *f, HelperType h, bool with_nc, int with_rv_cnt, LLVMType rv_type) {
    int collapsed_arg_cnt = 0;
    int cnt = 0;
    for (; collapsed_arg_cnt < MAX_HELPER_PARAM_CNT && helper_template_arg_type[h][collapsed_arg_cnt] != LLVMInvalidType; ++collapsed_arg_cnt) ;
    cnt = collapsed_arg_cnt;
    if (with_nc)
        cnt += 1;
    cnt += with_rv_cnt;
    f->added_param_count = cnt;
    f->added_param_type = (LLVMType *)malloc(cnt * sizeof(LLVMType));
    f->added_param_name = (const char **)malloc(cnt * sizeof(const char *));
    memcpy(f->added_param_type, &(helper_template_arg_type[h][0]), collapsed_arg_cnt * sizeof(LLVMType));
    memcpy(f->added_param_name, &(helper_template_arg_name[h][0]), collapsed_arg_cnt * sizeof(const char *));
    int idx = collapsed_arg_cnt;
    if (with_nc) {
        f->added_param_type[idx] = LLVMInt64;
        f->added_param_name[idx] = "nc";
        idx += 1;
    }
    for (int i = 0; i < with_rv_cnt; ++i) {
        f->added_param_type[idx] = rv_type;
        f->added_param_name[idx] = "rv";
        idx += 1;
    }
}

/*
 * Setup additional argument type and name for
 * runtime trampoline with next_call
 */
void setup_additional_runtime_param(FuncInstrList *f, int argc, bool with_nc,
                                    const UnifiedInstr *u, HelperType h) {
    assert(argc <= MAX_HELPER_PARAM_CNT);
    int cnt = 0;
    cnt = argc;
    if (with_nc)
        cnt += 1;
    f->added_param_count = cnt;
    f->added_param_type = (LLVMType *)malloc(cnt * sizeof(LLVMType));
    f->added_param_name = (const char **)malloc(cnt * sizeof(const char *));
    int arg_type_idx = 0;
    for (int i = 0; i < cnt; ++i) {
        if (i < argc) {
            assert(helper_arg_type[h][arg_type_idx] != LLVMInvalidType);
            f->added_param_type[i] = helper_arg_type[h][arg_type_idx++];
        } else {
            f->added_param_type[i] = LLVMInt64;
        }
    }
    memcpy(f->added_param_name, &(helper_runtime_arg_name[0]), argc * sizeof(const char *));
    if (with_nc) {
        f->added_param_name[cnt - 1] = "nc";
    }
}

void add_spill_load_vector(TcgContext *ctx,
                              UnifiedInstr **head_p,
                              UnifiedInstr **tail_p,
                              UnifiedInstr *u,
                              const Operand *env_vecs,
                              const Operand *spare_vecs,
                              const int cnt,
                              bool before_call) {
    for (int i = 0; i < cnt; ++i) {
        // - SPILL
        // st_vec v128,e8,spare_vecs[i],env,offset
        EMIT_INSTR_BEFORE(ctx, head_p, tail_p, u, st_vec, 128, 8,
            VEC_OP(spare_vecs[i].vec.idx, spare_vecs[i].vec.offset),
            ENV_OP(0), (before_call ? IMM_OP(get_vec_offset(spare_vecs[i].vec.idx)) : IMM_OP(env_vecs[i].env.offset)));
        // - LOAD
        // ld_vec v128,e8,spare_vecs[i],env,offset
        EMIT_INSTR_BEFORE(ctx, head_p, tail_p, u, ld_vec, 128, 8,
            VEC_OP(spare_vecs[i].vec.idx, spare_vecs[i].vec.offset),
            ENV_OP(0), (before_call ? IMM_OP(env_vecs[i].env.offset) : IMM_OP(get_vec_offset(spare_vecs[i].vec.idx))));
    }
}

static void move_rv_to_next(TcgContext *ctx, const UnifiedInstr *orig_u, UnifiedInstr *update_u) {
    assert(update_u->operands[TCG_CALL_OUT_FLAG_IDX].kind == OP_IMM);
    int nfidx = lookup_next_func_idx(ctx, orig_u);
    int op_idx = TCG_CALL_PREFIX_COUNT;
    if (update_u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val == 2) {
        EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[nfidx].head), &(ctx->llvm_func_set.lists[nfidx].tail), ctx->llvm_func_set.lists[nfidx].head, mov_i64, 0, 0,
            SLOT_OP_EXTRA(update_u->operands[op_idx].slot.type, update_u->operands[op_idx].slot.idx, update_u->operands[op_idx].slot.op_type),
            ARG_OP(-2, update_u->operands[op_idx].slot.op_type));
        op_idx += 1;
    }
    EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[nfidx].head), &(ctx->llvm_func_set.lists[nfidx].tail), ctx->llvm_func_set.lists[nfidx].head, mov_i64, 0, 0,
        SLOT_OP_EXTRA(update_u->operands[op_idx].slot.type, update_u->operands[op_idx].slot.idx, update_u->operands[op_idx].slot.op_type),
        ARG_OP(-1, update_u->operands[op_idx].slot.op_type));
    setup_additional_param(&(ctx->llvm_func_set.lists[nfidx]), not_a_helper, false/*with_nc*/, update_u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val/*with_rv*/, update_u->operands[TCG_CALL_PREFIX_COUNT].slot.op_type);
    memmove(&update_u->operands[TCG_CALL_PREFIX_COUNT], &update_u->operands[TCG_CALL_PREFIX_COUNT + update_u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val],
           (update_u->operand_count - TCG_CALL_PREFIX_COUNT - update_u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) * sizeof(Operand));
    update_u->operand_count -= update_u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val;
    update_u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val = 0;
}

void expand_call_template_wo_exception(TcgContext *ctx) {
    for (int fi = 0; fi < ctx->llvm_func_set.num_lists; ++fi) {
        for (UnifiedInstr *u = ctx->llvm_func_set.lists[fi].head; u; u = u->next) {
            if (u->opc != call)
                continue;
            assert(u->operands[0].kind == OP_SYMBOL);
            HelperType h = u->operands[0].symbol;
            if (!HELPER_TEMPLATE_ENABLED(h))
                continue;
            if (helper_require_exception_path[h])
                continue;

            // Need double size for ymm
            Operand env_vecs[MAX_INLINE_VEC_ARG_CNT * 2] = {0};
            Operand spare_vecs[MAX_INLINE_VEC_ARG_CNT * 2] = {0};
            int spill_cnt = get_vector_spill_info(u, env_vecs, spare_vecs, (MAX_INLINE_VEC_ARG_CNT * 2));

            // - GET the address of helper_template
            // func_addr tmp_entry,helper,...(OP_VEC)
            int tmp_entry = get_next_tmp_idx(ctx);
            UnifiedInstr *entry = clone_instr_optional_operands(u, 0);
            entry->opc = func_addr;
            Operand op_entry;
            op_entry.kind = OP_SLOT;
            op_entry.slot.type = SUB_SLOT_TMP;
            op_entry.slot.idx = tmp_entry;
            op_entry.slot.op_type = LLVMFuncPtr;
            entry->operands[0] = op_entry;
            entry->operands[1] = u->operands[0];
            entry->operand_count = 2;
            for (int i = 0; i < u->operand_count; ++i) {
                if (u->operands[i].kind == OP_ENV) {
                    for (int j = 0; j < spill_cnt; ++j) {
                        if (u->operands[i].env.offset == env_vecs[j].env.offset) {
                            entry->operands[entry->operand_count++] = spare_vecs[j];
                            break;
                        }
                    }
                } else if (u->operands[i].kind == OP_VEC) {
                    entry->operands[entry->operand_count++] = u->operands[i];
                }
            }
            update_slot_types(ctx, entry);
            instr_list_insert_before(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, entry);

            /*
             * Update call opc and remove head ENV
             * Inlined helper functions do not need the initial ENV argument,
             * drop it saves one argument slot
             */
            int first_input_idx = get_first_input_idx_on_call(u);
            if (u->operands[first_input_idx].kind == OP_ENV && u->operands[first_input_idx].env.offset == 0) {
                memmove(&u->operands[first_input_idx], &u->operands[first_input_idx + 1],
                       ((u->operand_count - (first_input_idx + 1)) * sizeof(Operand)));
                u->operand_count -= 1;
            }
            if (HELPER_TEMPLATE_ENABLED_NOSPLIT(h)) {
                u->operands[0] = op_entry;
                u->opc = call_qemuaot;
            } else {
                int nfidx = lookup_next_func_idx(ctx, u);

                // - GET the address of next
                // func_addr tmp_n,hex_offset,nfidx
                int tmp_n = get_next_tmp_idx(ctx);
                EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                    SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_n, LLVMFuncPtr),
                    IMM_OP(ctx->hex_offset),
                    IMM_OP(nfidx));

                Operand nf;
                nf.kind = OP_SLOT;
                nf.slot.type = SUB_SLOT_TMP;
                nf.slot.idx = tmp_n;
                nf.slot.op_type = LLVMInt64;
                UnifiedInstr *uu = clone_instr_optional_operands(u, 1, nf);
                uu->opc = tail_call_qemuaot;
                uu->operands[0] = op_entry;

                // Move the output from the call to the beginning of the next step
                assert(uu->operands[TCG_CALL_OUT_FLAG_IDX].kind == OP_IMM);
                if (uu->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) {
                    move_rv_to_next(ctx, u, uu);
                }
                instr_list_insert_before(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, uu);
                instr_list_remove_and_free(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u);
                u = uu;
            }

            // Check if require vector register spill/reload
            if (!spill_cnt)
                continue;

            add_spill_load_vector(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail),
                                     u, env_vecs, spare_vecs, spill_cnt, true /*before call*/);

            for (int i = 0; i < u->operand_count; ++i) {
                if (u->operands[i].kind == OP_ENV) {
                    for (int j = 0; j < spill_cnt; ++j) {
                        if (u->operands[i].env.offset == env_vecs[j].env.offset) {
                            u->operands[i] = spare_vecs[j];
                            break;
                        }
                    }
                }
            }

            if (u->next) {
                add_spill_load_vector(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail),
                                         u->next, env_vecs, spare_vecs, spill_cnt, false /*after call*/);
            } else {
                // Add SPILL/RELOAD to the beginning of the next call
                int nfidx = lookup_next_func_idx(ctx, u);
                UnifiedInstr *next_u = ctx->llvm_func_set.lists[nfidx].head;
                assert(next_u);
                add_spill_load_vector(ctx, &(ctx->llvm_func_set.lists[nfidx].head), &(ctx->llvm_func_set.lists[nfidx].tail),
                                      next_u, env_vecs, spare_vecs, spill_cnt, false /*after call*/);
            }
        }
    }
}

int create_trampoline_for_inline_exception(TcgContext *ctx,
                                           const UnifiedInstr *u,
                                           const Operand *env_vecs,
                                           const Operand *spare_vecs,
                                           const int cnt) {
    assert(u->opc == call && u->operands[0].kind == OP_SYMBOL);
    HelperType h = u->operands[0].symbol;
    FuncInstrList result;
    func_list_init(&result);
    // Setup func name
    sprintf(&result.trampoline_name[0], "trampoline_exception_%s", helper_str[h]);
    for (int i = 0; i < u->operand_count; ++i) {
        if (u->operands[i].kind == OP_VEC) {
            char vec_name[6] = {0};
            sprintf(&vec_name[0], "_V%02x", u->operands[i].vec.idx & 0xff);
            strcat(&result.trampoline_name[0], &vec_name[0]);
        } else if (u->operands[i].kind == OP_ENV) {
            int idx = 0;
            for (; idx < cnt; ++idx) {
                if (env_vecs[idx].env.offset == u->operands[i].env.offset) {
                    break;
                }
            }
            if (idx < cnt) {
                char vec_name[8] = {0};
                VecInfo vinfo = lookup_vector(env_vecs[idx].env.offset, false);
                assert(vinfo.idx != NON_XMM);
                sprintf(&vec_name[0], "_E%02xS%02x", vinfo.idx & 0xff, spare_vecs[idx].vec.idx & 0xff);
                strcat(&result.trampoline_name[0], &vec_name[0]);
            }
        }
    }
    // Setup additional arguments
    setup_additional_param(&result, h, true/*nc*/, 0/*rv*/, LLVMInvalidType);
    int func_idx = get_next_func_list_idx(ctx);

    // Store all GP registers to ENV
    for (int r = rax; r < XREG_MAX; ++r) {
        uint64_t off = env_regs_offset[r];
        LLVMType ty = env_regs_type[r];
        if (ty == LLVMInt64) {
            // st_i64 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, st_i64, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        } else {
            // st_i32 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, st_i32, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        }
    }

    // Add SPILL/RELOAD to revert vector reuse at the beginning
    add_spill_load_vector(ctx, &result.head, &result.tail,
                          result.head, env_vecs, spare_vecs, cnt, false /*after call*/);

    // Store all Vector registers to ENV
    for (int i = 0; i < (cfg_xmm_count * 2); ++i) {
        uint64_t off = get_vec_offset(i);
        EMIT_INSTR_APPEND_LIST(ctx, &result, st_vec, 128, 8,
            VEC_OP(i, 0),
            ENV_OP(0), IMM_OP(off));
    }

    // Setup native call arguments
    UnifiedInstr *nc = clone_instr_optional_operands(u, 0);
    nc->opc = call_default;
    // Fold vector operands for YMM
    int fold_idx = 0;
    for (int i = 0; i < nc->operand_count; ++i) {
        if (nc->operands[i].kind == OP_VEC && (nc->operands[i].vec.idx % 2 == 1))
            continue;
        if (nc->operands[i].kind == OP_ENV) {
            VecInfo vinfo = lookup_vector(u->operands[i].env.offset, false);
            if (vinfo.idx % 2 == 1)
                continue;
        }
        nc->operands[fold_idx++] = nc->operands[i];
    }
    nc->operand_count = fold_idx;
    int arg_idx = 0;
    for (int i = get_first_input_idx_on_call(u); i < nc->operand_count; ++i) {
        if (i == get_first_input_idx_on_call(u) && nc->operands[i].kind == OP_ENV &&
            nc->operands[i].env.offset == 0) {
            // The initial ENV argument has been dropped in templates
            continue;
        }
        if (nc->operands[i].kind == OP_VEC) {
            int tmp2 = get_next_tmp_idx(ctx);
            uint64_t off = get_vec_offset(nc->operands[i].vec.idx);
            // - CALCULATE offset to CPUArchState xmm
            // add_i64 tmp_N2,env,offset
            EMIT_INSTR_APPEND_LIST(ctx, &result, add_i64, 0, 0,
                SLOT_OP(SUB_SLOT_TMP, tmp2),
                ENV_OP(0), IMM_OP(0), IMM_OP(off));
            nc->operands[i].kind = OP_SLOT;
            nc->operands[i].slot.type = SUB_SLOT_TMP;
            nc->operands[i].slot.idx = tmp2;
            nc->operands[i].slot.op_type = LLVMInt64;
        } else if (nc->operands[i].kind == OP_ENV) {
            int idx = 0;
            for (; idx < cnt; ++idx) {
                if (env_vecs[idx].env.offset == nc->operands[i].env.offset) {
                    break;
                }
            }
            if (idx < cnt) {
                int tmp2 = get_next_tmp_idx(ctx);
                // - CALCULATE offset to CPUArchState xmm
                // add_i64 tmp_N2,env,env.offset
                EMIT_INSTR_APPEND_LIST(ctx, &result, add_i64, 0, 0,
                    SLOT_OP(SUB_SLOT_TMP, tmp2),
                    ENV_OP(0), IMM_OP(0), IMM_OP(nc->operands[i].env.offset));
                nc->operands[i].kind = OP_SLOT;
                nc->operands[i].slot.type = SUB_SLOT_TMP;
                nc->operands[i].slot.idx = tmp2;
                nc->operands[i].slot.op_type = LLVMInt64;
            } else {
                nc->operands[i].kind = OP_ARG;
                nc->operands[i].arg.idx = arg_idx++;
                nc->operands[i].arg.op_type = LLVMInvalidType;
            }
        } else {
            nc->operands[i].kind = OP_ARG;
            nc->operands[i].arg.idx = arg_idx++;
            nc->operands[i].arg.op_type = LLVMInvalidType;
        }
    }

    // Emit call fixed native helper
    func_list_append(&result, nc);

    // Load all GP registers from ENV
    for (int r = rax; r < XREG_MAX; ++r) {
        uint64_t off = env_regs_offset[r];
        LLVMType ty = env_regs_type[r];
        if (ty == LLVMInt64) {
            // ld_i64 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, ld_i64, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        } else {
            // ld_i32 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, ld_i32, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        }
    }

    // Load all Vector registers from ENV
    for (int i = 0; i < (cfg_xmm_count * 2); ++i) {
        uint64_t off = get_vec_offset(i);
        EMIT_INSTR_APPEND_LIST(ctx, &result, ld_vec, 128, 8,
            VEC_OP(i, 0),
            ENV_OP(0), IMM_OP(off));
    }

    // Get the next call from argument (the last argument implicitly is the next call target), and do tail_call_qemuaot
    if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) {
        // - tail_call_qemuaot next,helper_out
        // tail_call_qemuaot OP_LASTARG,helper_out
        EMIT_INSTR_APPEND_LIST(ctx, &result, tail_call_qemuaot, 0, 0,
            ARG_OP(-1, LLVMInt64),
            IMM_OP(0),
            IMM_OP(0),
            SLOT_OP_EXTRA(u->operands[TCG_CALL_PREFIX_COUNT].slot.type, u->operands[TCG_CALL_PREFIX_COUNT].slot.idx, u->operands[TCG_CALL_PREFIX_COUNT].slot.op_type));
    } else {
        // - tail_call_qemuaot next
        // tail_call_qemuaot OP_LASTARG
        EMIT_INSTR_APPEND_LIST(ctx, &result, tail_call_qemuaot, 0, 0,
            ARG_OP(-1, LLVMInt64),
            IMM_OP(0),
            IMM_OP(0));
    }

    // Add SPILL/LOAD to apply vector reuse before the next step
    add_spill_load_vector(ctx, &result.head, &result.tail,
                          result.tail, env_vecs, spare_vecs, cnt, true /*before call*/);

    ctx->llvm_func_set.lists[func_idx] = result;
    return func_idx;
}

/*
 * Create trampoline to handle inline exception path
 * Insert vector register spill logic in case vector reuse happens before original call
 * Insert vector register reload logic in case reuse at the beginning of the next
 */
void expand_call_template_wi_exception(TcgContext *ctx) {
    for (int fi = 0; fi < ctx->llvm_func_set.num_lists; ++fi) {
        for (UnifiedInstr *u = ctx->llvm_func_set.lists[fi].head; u; u = u->next) {
            if (u->opc != call)
                continue;
            assert(u->operands[0].kind == OP_SYMBOL);
            if (!HELPER_TEMPLATE_ENABLED(u->operands[0].symbol))
                continue;
            if (!helper_require_exception_path[u->operands[0].symbol])
                continue;

            // Need double size for ymm
            Operand env_vecs[MAX_INLINE_VEC_ARG_CNT * 2] = {0};
            Operand spare_vecs[MAX_INLINE_VEC_ARG_CNT * 2] = {0};
            int spill_cnt = get_vector_spill_info(u, env_vecs, spare_vecs, (MAX_INLINE_VEC_ARG_CNT * 2));

            // Create trampoline
            int tfidx = create_trampoline_for_inline_exception(ctx, u, &env_vecs[0], &spare_vecs[0], spill_cnt);
            int nfidx = lookup_next_func_idx(ctx, u);

            // - GET the address of trampoline
            // func_addr tmp_t,hex_offset,tfidx
            int tmp_t = get_next_tmp_idx(ctx);
            EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_t, LLVMFuncPtr),
                IMM_OP(ctx->hex_offset),
                IMM_OP(tfidx));

            // - GET the address of next
            // func_addr tmp_n,hex_offset,nfidx
            int tmp_n = get_next_tmp_idx(ctx);
            EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_n, LLVMFuncPtr),
                IMM_OP(ctx->hex_offset),
                IMM_OP(nfidx));

            // - GET the address of helper_template
            // func_addr tmp_entry,helper,...(OP_VEC)
            int tmp_entry = get_next_tmp_idx(ctx);
            UnifiedInstr *entry = clone_instr_optional_operands(u, 0);
            entry->opc = func_addr;
            Operand op_entry;
            op_entry.kind = OP_SLOT;
            op_entry.slot.type = SUB_SLOT_TMP;
            op_entry.slot.idx = tmp_entry;
            op_entry.slot.op_type = LLVMFuncPtr;
            entry->operands[0] = op_entry;
            entry->operands[1] = u->operands[0];
            entry->operand_count = 2;
            for (int i = 0; i < u->operand_count; ++i) {
                if (u->operands[i].kind == OP_ENV) {
                    for (int j = 0; j < spill_cnt; ++j) {
                        if (u->operands[i].env.offset == env_vecs[j].env.offset) {
                            entry->operands[entry->operand_count++] = spare_vecs[j];
                            break;
                        }
                    }
                } else if (u->operands[i].kind == OP_VEC) {
                    entry->operands[entry->operand_count++] = u->operands[i];
                }
            }
            update_slot_types(ctx, entry);
            instr_list_insert_before(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, entry);

            Operand tf;
            tf.kind = OP_SLOT;
            tf.slot.type = SUB_SLOT_TMP;
            tf.slot.idx = tmp_t;
            tf.slot.op_type = LLVMInt64;
            Operand nf;
            nf.kind = OP_SLOT;
            nf.slot.type = SUB_SLOT_TMP;
            nf.slot.idx = tmp_n;
            nf.slot.op_type = LLVMInt64;
            UnifiedInstr *uu = clone_instr_optional_operands(u, 2, tf, nf);
            uu->opc = tail_call_qemuaot;
            uu->operands[0] = op_entry;

            // Move the output from the call to the beginning of the next step
            assert(uu->operands[TCG_CALL_OUT_FLAG_IDX].kind == OP_IMM);
            if (uu->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) {
                move_rv_to_next(ctx, u, uu);
            }

            instr_list_insert_before(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, uu);
            instr_list_remove_and_free(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u);
            u = uu;

            /*
             * Remove head ENV
             * Inlined helper functions do not need the initial ENV argument,
             * drop it saves one argument slot
             */
            int first_input_idx = get_first_input_idx_on_call(u);
            if (u->operands[first_input_idx].kind == OP_ENV && u->operands[first_input_idx].env.offset == 0) {
                memmove(&u->operands[first_input_idx], &u->operands[first_input_idx + 1],
                       ((u->operand_count - (first_input_idx + 1)) * sizeof(Operand)));
                u->operand_count -= 1;
            }

            // Check if require vector register spill/reload
            if (!spill_cnt)
                continue;

            add_spill_load_vector(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail),
                                     u, env_vecs, spare_vecs, spill_cnt, true /*before call*/);

            for (int i = 0; i < u->operand_count; ++i) {
                if (u->operands[i].kind == OP_ENV) {
                    for (int j = 0; j < spill_cnt; ++j) {
                        if (u->operands[i].env.offset == env_vecs[j].env.offset) {
                            u->operands[i] = spare_vecs[j];
                            break;
                        }
                    }
                }
            }

            // Add SPILL/RELOAD to the beginning of the next call
            UnifiedInstr *next_u = ctx->llvm_func_set.lists[nfidx].head;
            assert(next_u);
            add_spill_load_vector(ctx, &(ctx->llvm_func_set.lists[nfidx].head), &(ctx->llvm_func_set.lists[nfidx].tail),
                                     next_u, env_vecs, spare_vecs, spill_cnt, false /*after call*/);
        }
    }
}

int create_trampoline_for_runtime(TcgContext *ctx,
                                  const UnifiedInstr *u,
                                  bool will_return_back) {
    assert(u->opc == call && u->operands[0].kind == OP_SYMBOL);
    HelperType h = u->operands[0].symbol;
    if (h == helper_jmp_ind) {
        h = helper_jit;
    }
    FuncInstrList result;
    func_list_init(&result);
    // Setup func name
    sprintf(&result.trampoline_name[0], "trampoline_%s", helper_str[h]);
    int func_idx = get_next_func_list_idx(ctx);

    // Store all GP registers to ENV
    for (int r = rax; r < XREG_MAX; ++r) {
        uint64_t off = env_regs_offset[r];
        LLVMType ty = env_regs_type[r];
        if (ty == LLVMInt64) {
            // st_i64 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, st_i64, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        } else {
            // st_i32 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, st_i32, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        }
    }

    // Store all Vector registers to ENV
    for (int i = 0; i < (cfg_xmm_count * 2); ++i) {
        uint64_t off = get_vec_offset(i);
        EMIT_INSTR_APPEND_LIST(ctx, &result, st_vec, 128, 8,
            VEC_OP(i, 0),
            ENV_OP(0), IMM_OP(off));
    }

    // Setup native call arguments
    UnifiedInstr *nc = clone_instr_optional_operands(u, 0);
    if (will_return_back) {
        nc->opc = call_default;
    } else {
        nc->opc = tail_call_default;
    }
    if (u->operands[0].symbol == helper_jmp_ind) {
        nc->operands[0].symbol = helper_jit;
    }
    int argc = 0;
    int i = get_first_input_idx_on_call(u);
    for (; i < nc->operand_count; ++i) {
        if ((argc + 1) >= MAX_QEMUAOT_PARAM_CNT) {
            break;
        }
        nc->operands[i].kind = OP_ARG;
        nc->operands[i].arg.idx = argc++;
        nc->operands[i].arg.op_type = helper_arg_type[h][nc->operands[i].arg.idx];
    }

    // Setup params for LLVM IR
    setup_additional_runtime_param(&result, argc, will_return_back, u, h);

    if (i < nc->operand_count) {
        uint64_t tmp_slot_preserve_offset = 16;
        int tmp2 = get_next_tmp_idx(ctx);
        int tmp3 = get_next_tmp_idx(ctx);
        // - LOAD the shadow stack ptr
        // ld_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
        EMIT_INSTR_APPEND_LIST(ctx, &result, ld_i64, 0, 0,
                          SLOT_OP(SUB_SLOT_TMP, tmp2),
                          ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

        for (; i < nc->operand_count; ++i) {
            // - CALCULATE negative offset into the shadow stack
            // sub_i64 tmp_N3, tmp_N2, $tmp_slot_preserve_offset
            assert(tmp_slot_preserve_offset < TMP_SLOT_PRESERVE_OFFSET_MAX);
            EMIT_INSTR_APPEND_LIST(ctx, &result, sub_i64, 0, 0,
                                   SLOT_OP(SUB_SLOT_TMP, tmp3), SLOT_OP(SUB_SLOT_TMP, tmp2), IMM_OP(tmp_slot_preserve_offset));
            tmp_slot_preserve_offset += 16;
            SrcSizeType src_sz = INVALID_SRCSIZE;
            int tmp4 = get_next_tmp_idx(ctx);
            assert(argc < MAX_HELPER_PARAM_CNT);
            LLVMType ty = helper_arg_type[h][argc];
            switch (ty) {
            case LLVMInt64:
                src_sz += (SRC8B - SRC4B);
            case LLVMInt32:
                src_sz += (SRC4B - SRC2B);
            case LLVMInt16:
                src_sz += (SRC2B - SRC1B);
            case LLVMInt8:
                src_sz += (SRC1B - INVALID_SRCSIZE);
                // - RESTORE tmp slot
                // qemu_ld_i64 i,tmp_N3,attr:ATOM_IFALIGN,ALIGN_16,$src_sz
                EMIT_INSTR_APPEND_LIST(ctx, &result, qemu_ld_i64, 0, 0,
                    SLOT_OP(SUB_SLOT_TMP, tmp4),
                    SLOT_OP(SUB_SLOT_TMP, tmp3),
                    ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_16, src_sz, ZERO));
                break;
            default:
                assert(0);
            }
            nc->operands[i].kind = OP_SLOT;
            nc->operands[i].slot.type = SUB_SLOT_TMP;
            nc->operands[i].slot.idx = tmp4;
            nc->operands[i].slot.op_type = ty;
            argc += 1;
        }
    }

    // Emit call fixed native helper
    func_list_append(&result, nc);

    if (!will_return_back) {
        ctx->llvm_func_set.lists[func_idx] = result;
        return func_idx;
    }

    // Load all GP registers from ENV
    for (int r = rax; r < XREG_MAX; ++r) {
        bool skip_reload = false;
        if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) {
            for (int i = TCG_CALL_PREFIX_COUNT; i < (TCG_CALL_PREFIX_COUNT + u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val); ++i) {
                if (u->operands[i].kind == OP_SLOT && u->operands[i].slot.type == SUB_SLOT_XREG && u->operands[i].slot.idx == r) {
                    skip_reload = true;
                }
            }
        }
        if (skip_reload) {
            continue;
        }
        uint64_t off = env_regs_offset[r];
        LLVMType ty = env_regs_type[r];
        if (ty == LLVMInt64) {
            // ld_i64 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, ld_i64, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        } else {
            // ld_i32 r,env,off
            EMIT_INSTR_APPEND_LIST(ctx, &result, ld_i32, 0, 0,
                SLOT_OP_EXTRA(SUB_SLOT_XREG, r, ty),
                ENV_OP(0), IMM_OP(off));
        }
    }

    // Load all Vector registers from ENV
    for (int i = 0; i < (cfg_xmm_count * 2); ++i) {
        uint64_t off = get_vec_offset(i);
        EMIT_INSTR_APPEND_LIST(ctx, &result, ld_vec, 128, 8,
            VEC_OP(i, 0),
            ENV_OP(0), IMM_OP(off));
    }

    // Get the next call from argument (the last argument implicitly is the next call target), and do tail_call_qemuaot
    if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) {
        // - tail_call_qemuaot next,helper_out
        // tail_call_qemuaot OP_LASTARG,helper_out
        if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val == 1) {
            EMIT_INSTR_APPEND_LIST(ctx, &result, tail_call_qemuaot, 0, 0,
                ARG_OP(-1, LLVMInt64),
                IMM_OP(0),
                IMM_OP(0),
                SLOT_OP_EXTRA(u->operands[TCG_CALL_PREFIX_COUNT].slot.type, u->operands[TCG_CALL_PREFIX_COUNT].slot.idx, u->operands[TCG_CALL_PREFIX_COUNT].slot.op_type));
        } else if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val == 2) {
            EMIT_INSTR_APPEND_LIST(ctx, &result, tail_call_qemuaot, 0, 0,
                ARG_OP(-1, LLVMInt64),
                IMM_OP(0),
                IMM_OP(0),
                SLOT_OP_EXTRA(u->operands[TCG_CALL_PREFIX_COUNT].slot.type, u->operands[TCG_CALL_PREFIX_COUNT].slot.idx, u->operands[TCG_CALL_PREFIX_COUNT].slot.op_type),
                SLOT_OP_EXTRA(u->operands[TCG_CALL_PREFIX_COUNT + 1].slot.type, u->operands[TCG_CALL_PREFIX_COUNT + 1].slot.idx, u->operands[TCG_CALL_PREFIX_COUNT + 1].slot.op_type));
        } else {
            assert(0);
        }
    } else {
        // - tail_call_qemuaot next
        // tail_call_qemuaot OP_LASTARG
        EMIT_INSTR_APPEND_LIST(ctx, &result, tail_call_qemuaot, 0, 0,
            ARG_OP(-1, LLVMInt64),
            IMM_OP(0),
            IMM_OP(0));
    }

    ctx->llvm_func_set.lists[func_idx] = result;
    return func_idx;
}

void expand_call_runtime(TcgContext *ctx) {
    for (int fi = 0; fi < ctx->llvm_func_set.num_lists; ++fi) {
        for (UnifiedInstr *u = ctx->llvm_func_set.lists[fi].head; u; u = u->next) {
            if (u->opc != call)
                continue;
            assert(u->operands[0].kind == OP_SYMBOL);
            HelperType h = u->operands[0].symbol;
            if (HELPER_TEMPLATE_ENABLED(h))
                continue;

            // Create entry
            // - GET the address of trampoline
            // func_addr tmp_entry,(hex_offset,tfidx/helper_jmp_ind)
            int tmp_entry = get_next_tmp_idx(ctx);
            if (h != helper_jmp_ind) {
                EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                    SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_entry, LLVMFuncPtr),
                    IMM_OP(ctx->hex_offset),
                    IMM_OP(create_trampoline_for_runtime(ctx, u, !helper_runtime_does_not_return[h])));
            } else {
                EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                    SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_entry, LLVMFuncPtr),
                    SYMBOL_OP(helper_jmp_ind));
            }

            // Next step in case runtime returns/helper_jmp_ind
            int tmp_n = -1;
            if (!helper_runtime_does_not_return[h]) {
                tmp_n = get_next_tmp_idx(ctx);
                // - GET the address of next
                // func_addr tmp_n,hex_offset,nfidx
                EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                    SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_n, LLVMFuncPtr),
                    IMM_OP(ctx->hex_offset),
                    IMM_OP(lookup_next_func_idx(ctx, u)));
            } else if (h == helper_jmp_ind) {
                tmp_n = get_next_tmp_idx(ctx);
                // - GET the address of next
                // func_addr tmp_n,jmp_ind_callback
                EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                    SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_n, LLVMFuncPtr),
                    SYMBOL_OP(jmp_ind_callback));
            }

            // Create tail_call_qemuaot instruction
            size_t sz = sizeof(UnifiedInstr) + (u->operand_count + 2) * sizeof(Operand);
            UnifiedInstr *uu = calloc(1, sz);
            uu->opc = tail_call_qemuaot;
            int i = 0;
            int argc = 0;
            for (; i < u->operand_count; ++i) {
                if ((argc + 1) >= MAX_QEMUAOT_PARAM_CNT) {
                  break;
                }
                if (u->operands[i].kind == OP_VEC) {
                    int tmp2 = get_next_tmp_idx(ctx);
                    uint64_t off = get_vec_offset(u->operands[i].vec.idx);
                    // - CALCULATE offset to CPUArchState xmm
                    // add_i64 tmp_N2,env,offset
                    EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, add_i64, 0, 0,
                        SLOT_OP(SUB_SLOT_TMP, tmp2),
                        ENV_OP(0), IMM_OP(0), IMM_OP(off));
                    uu->operands[i].kind = OP_SLOT;
                    uu->operands[i].slot.type = SUB_SLOT_TMP;
                    uu->operands[i].slot.idx = tmp2;
                    uu->operands[i].slot.op_type = LLVMInt64;
                } else {
                    uu->operands[i] = u->operands[i];
                }
                if (i >= get_first_input_idx_on_call(u)) {
                    argc += 1;
                }
            }
            uu->operand_count = i;
            if (i < u->operand_count) {
                uint64_t tmp_slot_preserve_offset = 16;
                int tmp2 = get_next_tmp_idx(ctx);
                int tmp3 = get_next_tmp_idx(ctx);
                // - LOAD the shadow stack ptr
                // ld_i64 tmp_N2,env,-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV
                EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, ld_i64, 0, 0,
                                  SLOT_OP(SUB_SLOT_TMP, tmp2),
                                  ENV_OP(0), IMM_OP(-DISTANCE_FROM_SHADOW_STACK_POINTER_TO_ENV));

                for (; i < u->operand_count; ++i) {
                    // - CALCULATE negative offset into the shadow stack
                    // sub_i64 tmp_N3, tmp_N2, $tmp_slot_preserve_offset
                    assert(tmp_slot_preserve_offset < TMP_SLOT_PRESERVE_OFFSET_MAX);
                    EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, sub_i64, 0, 0,
                                           SLOT_OP(SUB_SLOT_TMP, tmp3), SLOT_OP(SUB_SLOT_TMP, tmp2), IMM_OP(tmp_slot_preserve_offset));
                    tmp_slot_preserve_offset += 16;
                    SrcSizeType src_sz = INVALID_SRCSIZE;
                    assert(argc < MAX_HELPER_PARAM_CNT);
                    LLVMType ty = helper_arg_type[h][argc];
                    switch (ty) {
                    case LLVMInt64:
                        src_sz += (SRC8B - SRC4B);
                    case LLVMInt32:
                        src_sz += (SRC4B - SRC2B);
                    case LLVMInt16:
                        src_sz += (SRC2B - SRC1B);
                    case LLVMInt8:
                        src_sz += (SRC1B - INVALID_SRCSIZE);
                        // - BACKUP tmp slot
                        // qemu_st_i64 i,tmp_N3,attr:ATOM_IFALIGN,ALIGN_16,$src_sz
                        EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, qemu_st_i64, 0, 0,
                            u->operands[i],
                            SLOT_OP(SUB_SLOT_TMP, tmp3),
                            ATTR_STORAGE_OP(ATOM_IFALIGN, ALIGN_16, src_sz, ZERO));
                        break;
                    default:
                        assert(0);
                    }
                    argc += 1;
                }
            }
            Operand ec;
            ec.kind = OP_SLOT;
            ec.slot.type = SUB_SLOT_TMP;
            ec.slot.idx = tmp_entry;
            ec.slot.op_type = LLVMInt64;
            uu->operands[0] = ec;

            // Create failure case trampoline into helper_jit
            if (h == helper_jmp_ind) {
                int tmp_t = get_next_tmp_idx(ctx);
                EMIT_INSTR_BEFORE(ctx, &(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, func_addr, 0, 0,
                    SLOT_OP_EXTRA(SUB_SLOT_TMP, tmp_t, LLVMFuncPtr),
                    IMM_OP(ctx->hex_offset),
                    IMM_OP(create_trampoline_for_runtime(ctx, u, !helper_runtime_does_not_return[h])));
                Operand tf;
                tf.kind = OP_SLOT;
                tf.slot.type = SUB_SLOT_TMP;
                tf.slot.idx = tmp_t;
                tf.slot.op_type = LLVMInt64;
                uu->operands[uu->operand_count++] = tf;
            }

            // Setup the next step
            if (!helper_runtime_does_not_return[h] || h == helper_jmp_ind) {
                Operand nf;
                nf.kind = OP_SLOT;
                nf.slot.type = SUB_SLOT_TMP;
                nf.slot.idx = tmp_n;
                nf.slot.op_type = LLVMInt64;
                uu->operands[uu->operand_count++] = nf;
            }

            // Move the output from the call to the beginning of the next step
            assert(uu->operands[TCG_CALL_OUT_FLAG_IDX].kind == OP_IMM);
            if (uu->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) {
                move_rv_to_next(ctx, u, uu);
            }

            instr_list_insert_before(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u, uu);
            instr_list_remove_and_free(&(ctx->llvm_func_set.lists[fi].head), &(ctx->llvm_func_set.lists[fi].tail), u);
            u = uu;
        }
    }
}
