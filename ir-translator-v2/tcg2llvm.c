/*
 * FIXME: copyright
 */
#include <stdio.h>
#include "tcg2llvm.h"
#include "mapper.h"
#include "util.h"
#include "mapper_util.h"
#include <assert.h>
#include "tcg_llvm_tag.h"
#include "operand_static_types.h"
#include "i386_cpu.h"
#include "mapper_call_debug.h"
#include "qemu_cpu_sizes.h"
#include "helper_hash.h"

typedef LLVMValueRef (*LLVM_BIN_API)(LLVMBuilderRef B, LLVMValueRef LHS, LLVMValueRef RHS, const char *Name);
typedef LLVMValueRef (*LLVM_EXT_API)(LLVMBuilderRef B, LLVMValueRef Val, LLVMTypeRef DestTy, const char *Name);

void translate_common(LLVMBuilderRef builder, LLVM_BIN_API llvm_api, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    assert(u->operand_count == 3);
    LLVMValueRef in1 = NULL;
    if (u->operands[1].kind == OP_ENV && u->operands[1].env.offset == 0) {
        in1 = LLVMBuildPtrToInt(builder, stack->env, get_llvm_type(u->operands[1].env.op_type), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "env"));
    } else {
        in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    }
    LLVMValueRef in2 = NULL;
    if (u->operands[2].kind == OP_ENV && u->operands[2].env.offset == 0) {
        in2 = LLVMBuildPtrToInt(builder, stack->env, get_llvm_type(u->operands[1].env.op_type), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "env"));
    } else {
        in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    }
    LLVMValueRef out = llvm_api(builder, in1, in2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_mov(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef in = get_input_val_for_operand(&u->operands[1], stack, prefix);
    if (get_operand_type(&u->operands[1]) > get_operand_type(&u->operands[0])) {
        in = LLVMBuildTrunc(builder, in, get_llvm_type(get_operand_type(&u->operands[0])), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(in), "tr"));
    }
    do_store(&u->operands[0], in, stack, prefix, false);
}

void translate_addco_subbo(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    bool is_add = (u->opc == addco_i32 || u->opc == addco_i64);
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMTypeRef llvm_ty = get_llvm_type(tcg_ty);
    LLVMTypeRef intrinsic_types[] = {llvm_ty, llvm_ty};
    char intrinsic_func[128] = {0};
    sprintf(intrinsic_func, "llvm.%s.with.overflow.i%d", is_add ? "uadd" : "usub", llvm_vector_elem_bit_counts[tcg_ty * 2 + 1]);
    LLVMValueRef fn = get_intrinsic_declaration(intrinsic_func, intrinsic_types, 2);
    LLVMTypeRef ret_args[] = {llvm_ty, LLVMInt1Type()};
    LLVMTypeRef ret_type = LLVMStructType(ret_args, 2, false);
    LLVMTypeRef fn_type  = LLVMFunctionType(ret_type, intrinsic_types, 2, false);

    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    LLVMValueRef intrinsic_call1_args[] = {in1, in2};
    LLVMValueRef call1 = BUILD_CALL2(builder, fn_type, fn, intrinsic_call1_args, 2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "r1"));
    LLVMValueRef s1 = LLVMBuildExtractValue(builder, call1, 0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "s1"));
    LLVMValueRef c1 = LLVMBuildExtractValue(builder, call1, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "c1"));
    do_store(&u->operands[0], s1, stack, prefix, false);
    build_store_with_alignment(builder, c1, is_add ? stack->carry : stack->borrow, 8, SPILL_TAG);
}

void translate_addci_subbi(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    bool is_add = (u->opc == addci_i32 || u->opc == addci_i64);
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    LLVMValueRef sum = is_add ? LLVMBuildAdd(builder, in1, in2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "add")) : LLVMBuildSub(builder, in1, in2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "sub"));
    LLVMValueRef cin = LLVMBuildZExt(builder, build_load_with_alignment(builder, LLVMInt1Type(), is_add ? stack->carry : stack->borrow, assemble_name_2(&var_name[0], sizeof(var_name), prefix, is_add ? "ci" : "bi"), 8, SPILL_TAG), get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, is_add ? "ci_zext" : "bi_zext"));
    sum = is_add ? LLVMBuildAdd(builder, sum, cin, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "addc")) : LLVMBuildSub(builder, sum, cin, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "subb"));
    do_store(&u->operands[0], sum, stack, prefix, false);
}

void translate_addcio_subbio(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    bool is_add = (u->opc == addcio_i32 || u->opc == addcio_i64 ||
                   u->opc == addc1o_i32 || u->opc == addc1o_i64);
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMTypeRef llvm_ty = get_llvm_type(tcg_ty);
    LLVMTypeRef intrinsic_types[] = {llvm_ty, llvm_ty};
    char intrinsic_func[128] = {0};
    sprintf(intrinsic_func, "llvm.%s.with.overflow.i%d", is_add ? "uadd" : "usub", llvm_vector_elem_bit_counts[tcg_ty * 2 + 1]);
    LLVMValueRef fn = get_intrinsic_declaration(intrinsic_func, intrinsic_types, 2);
    LLVMTypeRef ret_args[] = {llvm_ty, LLVMInt1Type()};
    LLVMTypeRef ret_type = LLVMStructType(ret_args, 2, false);
    LLVMTypeRef fn_type  = LLVMFunctionType(ret_type, intrinsic_types, 2, false);

    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    LLVMValueRef intrinsic_call1_args[] = {in1, in2};
    LLVMValueRef call1 = BUILD_CALL2(builder, fn_type, fn, intrinsic_call1_args, 2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "r1"));
    LLVMValueRef s1 = LLVMBuildExtractValue(builder, call1, 0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "s1"));
    LLVMValueRef c1 = LLVMBuildExtractValue(builder, call1, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "c1"));
    LLVMValueRef ci = (u->opc == addc1o_i32 || u->opc == addc1o_i64 ||
                      u->opc == subb1o_i32 || u->opc == subb1o_i64) ?
                    LLVMConstInt(LLVMInt1Type(), 1, 0) :
                    build_load_with_alignment(builder, LLVMInt1Type(), is_add ? stack->carry : stack->borrow, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ci"), 8, SPILL_TAG);
    LLVMValueRef ci_ext = LLVMBuildZExt(builder, ci, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, is_add ? "ci_zext" : "bi_zext"));
    LLVMValueRef out = is_add ? LLVMBuildAdd(builder, s1, ci_ext, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "addc")) : LLVMBuildSub(builder, s1, ci_ext, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "subb"));
    do_store(&u->operands[0], out, stack, prefix, false);
    LLVMValueRef wrap = LLVMBuildICmp(builder, LLVMIntULT, is_add ? out : s1, ci_ext, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "wrap"));
    LLVMValueRef co = LLVMBuildOr(builder, c1, wrap, assemble_name_2(&var_name[0], sizeof(var_name), prefix, is_add ? "cout" : "bout"));
    build_store_with_alignment(builder, co, is_add ? stack->carry : stack->borrow, 8, SPILL_TAG);
}

void translate_abs_vec(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMTypeRef llvm_ty = get_llvm_type(tcg_ty);
    LLVMTypeRef intrinsic_types[] = {llvm_ty, LLVMInt1Type()};
    char intrinsic_func[128] = {0};
    sprintf(intrinsic_func, "llvm.abs.v%di%d", llvm_vector_elem_bit_counts[tcg_ty * 2], llvm_vector_elem_bit_counts[tcg_ty * 2 + 1]);
    LLVMValueRef fn = get_intrinsic_declaration(intrinsic_func, intrinsic_types, 2);
    LLVMTypeRef fn_type  = LLVMFunctionType(llvm_ty, intrinsic_types, 2, 0);
    LLVMValueRef in = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef is_int_min_poison = LLVMConstInt(LLVMInt1Type(), 0, 0);
    LLVMValueRef intrinsic_call_args[] = {in, is_int_min_poison};
    LLVMValueRef abs = BUILD_CALL2(builder, fn_type, fn, intrinsic_call_args, 2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "abs"));
    do_store(&u->operands[0], abs, stack, prefix, false);
}

static LLVMValueRef do_bitsel_vec(LLVMBuilderRef builder, LLVMValueRef sel, LLVMValueRef a, LLVMValueRef b, const char *prefix) {
    char var_name[32] = {0};
    return LLVMBuildOr(builder,
                          LLVMBuildAnd(builder, a, sel, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "and_a_sel")),
                          LLVMBuildAnd(builder, b,
                              LLVMBuildNot(builder, sel, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "not_sel")),
                                          assemble_name_2(&var_name[0], sizeof(var_name), prefix, "and_b_not_sel")),
                          assemble_name_2(&var_name[0], sizeof(var_name), prefix, "or"));
}

void translate_bitsel_vec(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    LLVMValueRef out = do_bitsel_vec(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                                    get_input_val_for_operand(&u->operands[2], stack, prefix),
                                    get_input_val_for_operand(&u->operands[3], stack, prefix), prefix);
    do_store(&u->operands[0], out, stack, prefix, false);
}

static LLVMValueRef do_cond(LLVMBuilderRef builder, LLVMValueRef in1, LLVMValueRef in2, RelopType r, LLVMType ty, const char *prefix) {
    char var_name[32] = {0};
    if (r == tsteq || r == tstne) {
        r -= (tsteq - eq);
        in1 = LLVMBuildAnd(builder, in1, in2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "and_a_b"));
        if (ty <= LLVMInt64) {
            in2 = LLVMConstInt(get_llvm_type(ty), 0, 0);
        } else {
            in2 = get_const_vector(0, ty, prefix);
        }
    }
    assert(r < RELOP_MAX && llvm_predicate[r]);
    return LLVMBuildICmp(builder, llvm_predicate[r], in1, in2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "bool"));
}

static LLVMValueRef do_cmp_vec(LLVMBuilderRef builder, LLVMValueRef in1, LLVMValueRef in2, RelopType r, LLVMType ty, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef bv = do_cond(builder, in1, in2, r, ty, prefix);
    LLVMValueRef v_one = get_const_vector(-1ULL, ty, prefix);
    LLVMValueRef v_zero = get_const_vector(0, ty, prefix);
    return LLVMBuildSelect(builder, bv, v_one, v_zero, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "predicate"));
}

void translate_cmp_vec(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    assert(u->operands[3].kind == OP_RELOP);
    LLVMValueRef out = do_cmp_vec(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                        get_input_val_for_operand(&u->operands[2], stack, prefix),
                        u->operands[3].relop, get_operand_type(&u->operands[0]), prefix);
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_cmpsel_vec(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    assert(u->operands[5].kind == OP_RELOP);
    LLVMValueRef select = do_cmp_vec(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                        get_input_val_for_operand(&u->operands[2], stack, prefix),
                        u->operands[5].relop, get_operand_type(&u->operands[0]), prefix);
    LLVMValueRef out = do_bitsel_vec(builder, select,
                                    get_input_val_for_operand(&u->operands[3], stack, prefix),
                                    get_input_val_for_operand(&u->operands[4], stack, prefix), prefix);
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_ctpop(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMTypeRef llvm_ty = get_llvm_type(tcg_ty);
    LLVMTypeRef intrinsic_types[] = {llvm_ty};
    LLVMValueRef fn = get_intrinsic_declaration("llvm.ctpop", intrinsic_types, 1);
    LLVMTypeRef fn_type  = LLVMFunctionType(llvm_ty, intrinsic_types, 1, 0);
    LLVMValueRef in = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef intrinsic_call_args[] = {in};
    LLVMValueRef pop = BUILD_CALL2(builder, fn_type, fn, intrinsic_call_args, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "pop"));
    do_store(&u->operands[0], pop, stack, prefix, false);
}

void translate_ct_intrinsic(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, const char *intrinsic) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMTypeRef llvm_ty = get_llvm_type(tcg_ty);
    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    LLVMValueRef b = LLVMBuildICmp(builder, LLVMIntEQ, in1, LLVMConstInt(get_llvm_type(tcg_ty), 0, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "icmp_eq_zero"));
    LLVMBasicBlockRef bb_ctz_is_zero = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "z"));
    LLVMBasicBlockRef bb_ctz_not_zero = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "nz"));
    LLVMBasicBlockRef bb_ctz_merge = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "merge"));
    LLVMBuildCondBr(builder, b, bb_ctz_is_zero, bb_ctz_not_zero);
    LLVMPositionBuilderAtEnd(builder, bb_ctz_is_zero);
    LLVMBuildBr(builder, bb_ctz_merge);
    LLVMTypeRef intrinsic_types[] = {llvm_ty, LLVMInt1Type()};
    char intrinsic_func[128] = {0};
    snprintf(intrinsic_func, sizeof(intrinsic_func), "%s", intrinsic);
    LLVMValueRef fn = create_intrinsic_declaration(intrinsic_func, llvm_ty, intrinsic_types, 2);
    LLVMTypeRef fn_type  = LLVMFunctionType(llvm_ty, intrinsic_types, 2, 0);

    LLVMPositionBuilderAtEnd(builder, bb_ctz_not_zero);
    LLVMValueRef false_val = LLVMConstInt(LLVMInt1Type(), 0, 0);
    LLVMValueRef call_args[] = {in1, false_val};
    LLVMValueRef call_result = BUILD_CALL2(builder, fn_type, fn, call_args, 2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ct_result"));
    LLVMBuildBr(builder, bb_ctz_merge);

    LLVMPositionBuilderAtEnd(builder, bb_ctz_merge);
    LLVMValueRef phi = LLVMBuildPhi(builder, llvm_ty, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "phi"));
    LLVMValueRef phi_incoming_values[] = {in2, call_result};
    LLVMBasicBlockRef phi_incoming_blocks[] = {bb_ctz_is_zero, bb_ctz_not_zero};
    LLVMAddIncoming(phi, phi_incoming_values, phi_incoming_blocks, 2);
    do_store(&u->operands[0], phi, stack, prefix, false);
}

void translate_binary_intrinsic(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, const char *intrinsic_func) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMTypeRef llvm_ty = get_llvm_type(tcg_ty);
    if (mapper_use_scalable_vector() && tcg_ty >= LLVMVector16xi8) {
        llvm_ty = get_llvm_fixed_vector_type(tcg_ty);
    }
    LLVMTypeRef intrinsic_types[] = {llvm_ty, llvm_ty};
    LLVMValueRef fn = get_intrinsic_declaration(intrinsic_func, intrinsic_types, 2);
    LLVMTypeRef fn_type  = LLVMFunctionType(llvm_ty, intrinsic_types, 2, 0);
    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    if (mapper_use_scalable_vector() && tcg_ty >= LLVMVector16xi8) {
        in1 = extract_from_scalable_vector(in1, tcg_ty, prefix);
    }
    LLVMValueRef in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    if (mapper_use_scalable_vector() && tcg_ty >= LLVMVector16xi8) {
        in2 = extract_from_scalable_vector(in2, tcg_ty, prefix);
    }
    LLVMValueRef intrinsic_call_args[] = {in1, in2};
    LLVMValueRef out = BUILD_CALL2(builder, fn_type, fn, intrinsic_call_args, 2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    if (mapper_use_scalable_vector() && tcg_ty >= LLVMVector16xi8) {
        out = insert_into_scalable_vector(out, tcg_ty, prefix);
    }
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_rotate(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, bool left) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    bool is_vec = tcg_ty > LLVMInt64;
    LLVMValueRef shift_amount = NULL;
    if (!is_vec) {
        shift_amount = get_input_val_for_operand(&u->operands[2], stack, prefix);
    } else {
        // Hack op_type for rotli/s_vec
        if ((u->opc == rotli_vec || u->opc == rotls_vec) && u->operands[2].kind == OP_SLOT) {
            assert(u->operands[2].slot.type == SUB_SLOT_TMP);
            int tidx = u->operands[2].slot.idx;
            assert(stack->tmp.alloca[tidx]);
            LLVMValueRef elem = build_load_with_alignment(builder, get_llvm_type(OPC_VECTOR_TO_INT(tcg_ty)), stack->tmp.alloca[tidx], assemble_name_2(&var_name[0], sizeof(var_name), prefix, "s"), stack->tmp.align[tidx], SPILL_TAG);
            shift_amount = get_const_vector(0, tcg_ty, prefix);
            int elem_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2];
            for (int i = 0; i < elem_cnt; ++i) {
                shift_amount = LLVMBuildInsertElement(builder, shift_amount, elem, LLVMConstInt(get_llvm_type(LLVMInt64), i, 0), assemble_name_3(&var_name[0], sizeof(var_name), prefix, "shift", "ie"));
            }
        } else if (u->opc == rotlv_vec || u->opc == rotrv_vec) {
            shift_amount = get_input_val_for_operand(&u->operands[2], stack, prefix);
        } else {
            assert(u->operands[2].kind == OP_IMM);
            shift_amount = get_const_vector(u->operands[2].imm.val, tcg_ty, prefix);
        }
    }
    LLVMTypeRef llvm_ty = get_llvm_type(tcg_ty);
    LLVMTypeRef intrinsic_types[] = {llvm_ty, llvm_ty, llvm_ty};
    LLVMValueRef fn = get_intrinsic_declaration(left ? "llvm.fshl" : "llvm.fshr", intrinsic_types, 3);
    LLVMTypeRef fn_type  = LLVMFunctionType(llvm_ty, intrinsic_types, 3, 0);
    LLVMValueRef in = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef intrinsic_call_args[] = {in, in, shift_amount};
    LLVMValueRef out = BUILD_CALL2(builder, fn_type, fn, intrinsic_call_args, 3, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_shift(LLVMBuilderRef builder, LLVM_BIN_API llvm_api, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMValueRef shift_amount = NULL;
    // Hack op_type for ***i/s_vec
    if ((u->opc == shli_vec || u->opc == shls_vec ||
         u->opc == shri_vec || u->opc == shrs_vec ||
         u->opc == sari_vec || u->opc == sars_vec) && u->operands[2].kind == OP_SLOT) {
        assert(u->operands[2].slot.type == SUB_SLOT_TMP);
        int tidx = u->operands[2].slot.idx;
        assert(stack->tmp.alloca[tidx]);
        LLVMValueRef elem = build_load_with_alignment(builder, get_llvm_type(OPC_VECTOR_TO_INT(tcg_ty)), stack->tmp.alloca[tidx], assemble_name_2(&var_name[0], sizeof(var_name), prefix, "s"), stack->tmp.align[tidx], SPILL_TAG);
        shift_amount = get_const_vector(0, tcg_ty, prefix);
        int elem_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2];
        for (int i = 0; i < elem_cnt; ++i) {
            shift_amount = LLVMBuildInsertElement(builder, shift_amount, elem, LLVMConstInt(get_llvm_type(LLVMInt64), i, 0), assemble_name_3(&var_name[0], sizeof(var_name), prefix, "shift", "ie"));
        }
    } else if (u->opc == shlv_vec || u->opc == shrv_vec || u->opc == sarv_vec) {
        shift_amount = get_input_val_for_operand(&u->operands[2], stack, prefix);
    } else {
        assert(u->operands[2].kind == OP_IMM);
        shift_amount = get_const_vector(u->operands[2].imm.val, tcg_ty, prefix);
    }
    int bc = llvm_vector_elem_bit_counts[2 * OPC_VECTOR_TO_INT(tcg_ty) + 1];
    LLVMValueRef shift_mask = get_const_vector((bc - 1), tcg_ty, prefix);
    shift_amount = LLVMBuildAnd(builder, shift_amount, shift_mask, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "shift"));
    LLVMValueRef out = llvm_api(builder, get_input_val_for_operand(&u->operands[1], stack, prefix), shift_amount, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_andc(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef out = LLVMBuildAnd(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                              LLVMBuildNot(builder, get_input_val_for_operand(&u->operands[2], stack, prefix),
                                           assemble_name_2(&var_name[0], sizeof(var_name), prefix, "not")),
                              assemble_name_2(&var_name[0], sizeof(var_name), prefix, "and_a_not_b"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_nor(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef out = LLVMBuildNot(builder,
                                    LLVMBuildOr(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                                                get_input_val_for_operand(&u->operands[2], stack, prefix),
                                                assemble_name_2(&var_name[0], sizeof(var_name), prefix, "or")),
                                    assemble_name_2(&var_name[0], sizeof(var_name), prefix, "not_or_a_b"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_orc(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef out = LLVMBuildOr(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                              LLVMBuildNot(builder, get_input_val_for_operand(&u->operands[2], stack, prefix),
                                           assemble_name_2(&var_name[0], sizeof(var_name), prefix, "not")),
                              assemble_name_2(&var_name[0], sizeof(var_name), prefix, "or_a_not_b"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_nand(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef out = LLVMBuildNot(builder,
                                    LLVMBuildAnd(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                                                get_input_val_for_operand(&u->operands[2], stack, prefix),
                                                assemble_name_2(&var_name[0], sizeof(var_name), prefix, "and")),
                                    assemble_name_2(&var_name[0], sizeof(var_name), prefix, "not_and_a_b"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_eqv(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef out = LLVMBuildNot(builder,
                                    LLVMBuildXor(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                                                get_input_val_for_operand(&u->operands[2], stack, prefix),
                                                assemble_name_2(&var_name[0], sizeof(var_name), prefix, "xor")),
                                    assemble_name_2(&var_name[0], sizeof(var_name), prefix, "not_xor_a_b"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_neg(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    bool is_vec = tcg_ty > LLVMInt64;
    LLVMValueRef out = LLVMBuildSub(builder, (is_vec ? get_const_vector(0, tcg_ty, prefix) : LLVMConstInt(get_llvm_type(tcg_ty), 0, 0)),
                                    get_input_val_for_operand(&u->operands[1], stack, prefix),
                                    assemble_name_2(&var_name[0], sizeof(var_name), prefix, "sub_zero_a"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_not(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef out = LLVMBuildNot(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                                    assemble_name_2(&var_name[0], sizeof(var_name), prefix, "not"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_bswap(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, LLVMType effective_ty) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    int total_bit_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2 + 1];
    int effective_bit_cnt = llvm_vector_elem_bit_counts[effective_ty * 2 + 1];
    SwapAttrType swap_flag = 0;
    for (int i = 2; i < u->operand_count; ++i) {
        if (u->operands[i].kind == OP_ATTR && u->operands[i].attr_info.subt == SUB_ATTR_SWAP) {
            swap_flag |= u->operands[i].attr_info.p.swap;
        }
    }
    LLVMValueRef vec = LLVMBuildBitCast(builder, get_input_val_for_operand(&u->operands[1], stack, prefix), LLVMVectorType(get_llvm_type(LLVMInt8), (total_bit_cnt / 8)), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "vec"));
    LLVMValueRef constants[16];
    int elem_cnt = (total_bit_cnt / 8);
    for (int i = 0; i < elem_cnt; i++) {
        constants[i] = LLVMConstInt(get_llvm_type(LLVMInt8), 0, 0);
    }
    LLVMValueRef vec_swap = LLVMConstVector(constants, elem_cnt);
    for (int i = 0; i < total_bit_cnt / 8; ++i) {
        LLVMValueRef elem = LLVMBuildExtractElement(builder, vec, LLVMConstInt(get_llvm_type(LLVMInt64), i, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(vec), "ee"));
        vec_swap = LLVMBuildInsertElement(builder, vec_swap, elem, LLVMConstInt(get_llvm_type(LLVMInt64), ((total_bit_cnt / 8) - 1 - i), 0), assemble_name_3(&var_name[0], sizeof(var_name), prefix, "vec_swap", "ie"));
    }
    LLVMValueRef out = LLVMBuildBitCast(builder, vec_swap, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "swap_out"));
    if (swap_flag & OS) {
        out = LLVMBuildAShr(builder, out, LLVMConstInt(get_llvm_type(tcg_ty), (total_bit_cnt - effective_bit_cnt), 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    } else {
        out = LLVMBuildLShr(builder, out, LLVMConstInt(get_llvm_type(tcg_ty), (total_bit_cnt - effective_bit_cnt), 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    }
    do_store(&u->operands[0], out, stack, prefix, false);
    return;
}

static LLVMValueRef do_deposit(LLVMBuilderRef builder, LLVMValueRef in1, LLVMValueRef in2, int pos, int len, LLVMType tcg_ty, const char *prefix) {
    char var_name[32] = {0};
    in1 = LLVMBuildAnd(builder, in1, LLVMBuildNot(builder, LLVMBuildShl(builder, LLVMConstInt(get_llvm_type(tcg_ty), ((1ULL << len) - 1), 0), LLVMConstInt(get_llvm_type(tcg_ty), pos, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "bits")), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "mask")), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "t1"));
    in2 = LLVMBuildShl(builder, LLVMBuildZExt(builder, LLVMBuildTrunc(builder, in2, LLVMIntType(len), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "tr")), get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "zext")), LLVMConstInt(get_llvm_type(tcg_ty), pos, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "t2"));
    return LLVMBuildOr(builder, in1, in2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
}

void translate_deposit(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    int total_bit_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2 + 1];
    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    assert(u->operands[3].kind == OP_IMM);
    int pos = (u->operands[3].imm.val & (total_bit_cnt - 1));
    assert(u->operands[4].kind == OP_IMM);
    int len = (u->operands[4].imm.val & (total_bit_cnt - 1));
    if (len == 0) {
        do_store(&u->operands[0], in1, stack, prefix, false);
        return;
    }
    LLVMValueRef out = do_deposit(builder, in1, in2, pos, len, tcg_ty, prefix);
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_dup_vec(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMValueRef elem = NULL;
    if (u->operands[1].kind == OP_SLOT) {
        LLVMType elem_ty = OPC_VECTOR_TO_INT(tcg_ty);
        if (u->operands[1].slot.type == SUB_SLOT_XREG) {
            elem = build_load_with_alignment(builder, get_llvm_type(elem_ty), stack->xreg.alloca[u->operands[1].slot.idx], assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_element"), stack->xreg.align[u->operands[1].slot.idx], SPILL_TAG);
        } else if (u->operands[1].slot.type == SUB_SLOT_TMP) {
            elem = build_load_with_alignment(builder, get_llvm_type(elem_ty), stack->tmp.alloca[u->operands[1].slot.idx], assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_element"), stack->tmp.align[u->operands[1].slot.idx], SPILL_TAG);
        } else {
            assert(0);
        }
    } else {
        assert(u->operands[1].kind == OP_VEC);
        LLVMValueRef v = get_input_val_for_operand(&u->operands[1], stack, prefix);
        if (mapper_use_scalable_vector()) {
            v = extract_from_scalable_vector(v, tcg_ty, prefix);
        }
        elem = LLVMBuildExtractElement(builder, v, LLVMConstInt(get_llvm_type(LLVMInt64), 0, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "elem"));
    }
    uint8_t elem_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2];
    LLVMValueRef out = get_const_vector(0, tcg_ty, prefix);
    for (int i = 0; i < elem_cnt; i++) {
        out = LLVMBuildInsertElement(builder, out, elem, LLVMConstInt(get_llvm_type(LLVMInt64), i, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ie"));
    }
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_extract2(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    int total_bit_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2 + 1];
    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    LLVMValueRef in2 = get_input_val_for_operand(&u->operands[2], stack, prefix);
    assert(u->operands[3].kind == OP_IMM);
    int pos = (u->operands[3].imm.val & (total_bit_cnt - 1));
    in1 = LLVMBuildLShr(builder, in1, LLVMConstInt(get_llvm_type(tcg_ty), pos, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lshr"));
    LLVMValueRef out = do_deposit(builder, in1, in2, (total_bit_cnt - pos), pos, tcg_ty, prefix);
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_extract(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, bool sext) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    int total_bit_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2 + 1];
    LLVMValueRef in1 = get_input_val_for_operand(&u->operands[1], stack, prefix);
    assert(u->operands[2].kind == OP_IMM);
    int pos = (u->operands[2].imm.val & (total_bit_cnt - 1));
    assert(u->operands[3].kind == OP_IMM);
    int len = (u->operands[3].imm.val & (total_bit_cnt - 1));
    if (len == 0) {
        do_store(&u->operands[0], in1, stack, prefix, false);
        return;
    }
    LLVMValueRef shifted = LLVMBuildShl(builder, in1, LLVMConstInt(get_llvm_type(tcg_ty), (total_bit_cnt - pos - len), 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "shl"));
    LLVMValueRef out = NULL;
    if (sext) {
        out = LLVMBuildAShr(builder, shifted, LLVMConstInt(get_llvm_type(tcg_ty), (total_bit_cnt - len), 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    } else {
        out = LLVMBuildLShr(builder, shifted, LLVMConstInt(get_llvm_type(tcg_ty), (total_bit_cnt - len), 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    }
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_extrh(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_in_ty = get_operand_type(&u->operands[1]);
    LLVMType tcg_out_ty = get_operand_type(&u->operands[0]);
    LLVMValueRef out = LLVMBuildTrunc(builder, LLVMBuildLShr(builder, get_input_val_for_operand(&u->operands[1], stack, prefix), LLVMConstInt(get_llvm_type(tcg_in_ty), (llvm_vector_elem_bit_counts[tcg_in_ty * 2 + 1] - llvm_vector_elem_bit_counts[tcg_out_ty * 2 + 1]), 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lshr")), get_llvm_type(tcg_out_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_sext(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    do_store(&u->operands[0], LLVMBuildSExt(builder, get_input_val_for_operand(&u->operands[1], stack, prefix), get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "sext")), stack, prefix, false);
}

void translate_zext(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    do_store(&u->operands[0], LLVMBuildZExt(builder, get_input_val_for_operand(&u->operands[1], stack, prefix), get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "zext")), stack, prefix, false);
}

void translate_movcond(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    assert(u->operands[5].kind == OP_RELOP);
    LLVMValueRef bv = do_cond(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                              get_input_val_for_operand(&u->operands[2], stack, prefix),
                              u->operands[5].relop, tcg_ty, prefix);
    LLVMValueRef out = LLVMBuildSelect(builder, bv, get_input_val_for_operand(&u->operands[3], stack, prefix), get_input_val_for_operand(&u->operands[4], stack, prefix), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

static LLVMValueRef do_mul_double(LLVMBuilderRef builder, LLVMValueRef in1, LLVMValueRef in2, LLVMType tcg_ty, const char *prefix, LLVM_EXT_API llvm_api) {
    char var_name[32] = {0};
    LLVMTypeRef llvm_double_ty = (tcg_ty == LLVMInt64) ? LLVMInt128Type() : LLVMInt64Type();
    in1 = llvm_api(builder, in1, llvm_double_ty, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "double_ty"));
    in2 = llvm_api(builder, in2, llvm_double_ty, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "double_ty"));
    return LLVMBuildMul(builder, in1, in2, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "mul"));
}

void translate_mulxh(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, LLVM_EXT_API llvm_api) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    int total_bit_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2 + 1];
    LLVMTypeRef llvm_double_ty = (tcg_ty == LLVMInt64) ? LLVMInt128Type() : LLVMInt64Type();
    LLVMValueRef mul = do_mul_double(builder, get_input_val_for_operand(&u->operands[1], stack, prefix), get_input_val_for_operand(&u->operands[2], stack, prefix), tcg_ty, prefix, llvm_api);
    mul = LLVMBuildLShr(builder, mul, LLVMConstInt(llvm_double_ty, total_bit_cnt, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lshr"));
    mul = LLVMBuildTrunc(builder, mul, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "tr"));
    do_store(&u->operands[0], mul, stack, prefix, false);
}

void translate_mulx2(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, LLVM_EXT_API llvm_api) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    int total_bit_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2 + 1];
    LLVMTypeRef llvm_double_ty = (tcg_ty == LLVMInt64) ? LLVMInt128Type() : LLVMInt64Type();
    LLVMValueRef mul = do_mul_double(builder, get_input_val_for_operand(&u->operands[2], stack, prefix), get_input_val_for_operand(&u->operands[3], stack, prefix), tcg_ty, prefix, llvm_api);
    LLVMValueRef high = LLVMBuildLShr(builder, mul, LLVMConstInt(llvm_double_ty, total_bit_cnt, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lshr"));
    high = LLVMBuildTrunc(builder, high, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "tr"));
    do_store(&u->operands[1], high, stack, prefix, false);
    LLVMValueRef low = LLVMBuildTrunc(builder, mul, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "tr"));
    do_store(&u->operands[0], low, stack, prefix, false);
}

void translate_setcond(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, LLVM_EXT_API llvm_api) {
    char var_name[32] = {0};
    assert(u->operands[3].kind == OP_RELOP);
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    LLVMValueRef bv = do_cond(builder, get_input_val_for_operand(&u->operands[1], stack, prefix),
                              get_input_val_for_operand(&u->operands[2], stack, prefix),
                              u->operands[3].relop, tcg_ty, prefix);
    LLVMValueRef out = llvm_api(builder, bv, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

static LLVMBasicBlockRef get_bb(LLVMValueRef F, const char *name) {
    LLVMBasicBlockRef bb = LLVMGetFirstBasicBlock(F);
    while (bb != NULL) {
        const char *block_name = LLVMGetBasicBlockName(bb);
        if (block_name != NULL && strcmp(block_name, name) == 0) {
            return bb;
        }
        bb = LLVMGetNextBasicBlock(bb);
    }
    return NULL;
}

void translate_div2(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, LLVM_EXT_API ext_api, LLVM_BIN_API div_api, LLVM_BIN_API rem_api) {
    char var_name[32] = {0};
    LLVMType tcg_ty = get_operand_type(&u->operands[0]);
    int total_bit_cnt = llvm_vector_elem_bit_counts[tcg_ty * 2 + 1];
    LLVMTypeRef llvm_double_ty = (tcg_ty == LLVMInt64) ? LLVMInt128Type() : LLVMInt64Type();

    LLVMValueRef nl = get_input_val_for_operand(&u->operands[2], stack, prefix);
    LLVMValueRef nh = get_input_val_for_operand(&u->operands[3], stack, prefix);
    LLVMValueRef d = get_input_val_for_operand(&u->operands[4], stack, prefix);

    LLVMBasicBlockRef bb_done = LLVMAppendBasicBlock(F, "divs2.done");

    LLVMValueRef hi  = LLVMBuildShl(builder, LLVMBuildSExt(builder, nh, llvm_double_ty, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "nh_double")),
                                    LLVMConstInt(llvm_double_ty, total_bit_cnt, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "num_hi"));
    LLVMValueRef num = LLVMBuildOr(builder, hi, LLVMBuildZExt(builder, nl, llvm_double_ty, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "nl_double")),
                                   assemble_name_2(&var_name[0], sizeof(var_name), prefix, "num"));

    /* ---- the divide ---- */
    LLVMValueRef den = ext_api(builder, d, llvm_double_ty, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "d_128"));
    setup_env_for_stack_switch(builder, stack, prefix);
    LLVMValueRef q128 = div_api(builder, num, den, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "q_128"));
    LLVMValueRef r128 = rem_api(builder, num, den, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "r_128"));
    LLVMValueRef q64  = LLVMBuildTrunc(builder, q128, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "q"));
    LLVMValueRef r64  = LLVMBuildTrunc(builder, r128, get_llvm_type(tcg_ty), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "r"));

    /* ---- guard 3: quotient must fit in i64 ---- */
    LLVMValueRef fits = LLVMBuildICmp(builder, LLVMIntEQ,
                                      ext_api(builder, q64, llvm_double_ty, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "q_back")),
                                      q128, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "q_fits"));
    assert(u->operand_count == 6 && u->operands[5].kind == OP_LABEL);
    char trap_name[16] = {0};
    sprintf(trap_name, "bb_L%d", u->operands[5].label);
    LLVMBasicBlockRef bb_trap = get_bb(F, &trap_name[0]);
    assert(bb_trap);
    LLVMBuildCondBr(builder, fits, bb_done, bb_trap);
    LLVMPositionBuilderAtEnd(builder, bb_done);
    do_store(&u->operands[0], q64, stack, prefix, false);
    do_store(&u->operands[1], r64, stack, prefix, false);
}

void translate_set_label(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    assert(u->operands[0].kind == OP_LABEL);
    char label_name[16] = {0};
    sprintf(label_name, "bb_L%d", u->operands[0].label);
    LLVMBasicBlockRef label = get_bb(F, &label_name[0]);
    if (!label) {
        label = LLVMAppendBasicBlock(F, &label_name[0]);
    }
    start_llvm_bb(label, stack);
}

void translate_br(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    assert(u->operands[0].kind == OP_LABEL);
    char label_name[16] = {0};
    sprintf(label_name, "bb_L%d", u->operands[0].label);
    LLVMBasicBlockRef label = get_bb(F, &label_name[0]);
    if (!label) {
        label = LLVMAppendBasicBlock(F, &label_name[0]);
    }
    LLVMBuildBr(builder, label);
}

void translate_ld_zext(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef in = NULL;
    if (u->operand_count == 2) {
        in = get_input_val_for_operand(&u->operands[1], stack, prefix);
    } else {
        assert(u->operand_count == 3 && u->operands[1].kind == OP_VEC && u->operands[2].kind == OP_IMM);
        assert(u->operands[2].imm.val < 0x10);
        Operand op_vec_offset = u->operands[1];
        op_vec_offset.vec.offset = u->operands[2].imm.val;
        in = get_input_val_for_operand(&op_vec_offset, stack, prefix);
    }
    LLVMValueRef out = LLVMBuildZExt(builder, in, get_llvm_type(get_operand_type(&u->operands[0])), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_ld_sext(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef in = NULL;
    if (u->operand_count == 2) {
        in = get_input_val_for_operand(&u->operands[1], stack, prefix);
    } else {
        assert(u->operand_count == 3 && u->operands[1].kind == OP_VEC && u->operands[2].kind == OP_IMM);
        assert(u->operands[2].imm.val < 0x10);
        Operand op_vec_offset = u->operands[1];
        op_vec_offset.vec.offset = u->operands[2].imm.val;
        in = get_input_val_for_operand(&op_vec_offset, stack, prefix);
    }
    LLVMValueRef out = LLVMBuildSExt(builder, in, get_llvm_type(get_operand_type(&u->operands[0])), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "out"));
    do_store(&u->operands[0], out, stack, prefix, false);
}

void translate_ld(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    LLVMValueRef in = NULL;
    if (u->operand_count == 2) {
        in = get_input_val_for_operand(&u->operands[1], stack, prefix);
    } else {
        assert(u->operand_count == 3 && u->operands[1].kind == OP_VEC && u->operands[2].kind == OP_IMM);
        assert(u->operands[2].imm.val < 0x10);
        Operand op_vec_offset = u->operands[1];
        op_vec_offset.vec.offset = u->operands[2].imm.val;
        in = get_input_val_for_operand(&op_vec_offset, stack, prefix);
    }
    do_store(&u->operands[0], in, stack, prefix, false);
}

void translate_ldst_with_attr(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    bool is_store = (u->opc == qemu_st_i32 || u->opc == qemu_st_i64);
    assert(u->operands[1].kind == OP_SLOT && u->operands[2].kind == OP_ATTR);
    Operand op_addr = u->operands[1];
    assert(op_addr.slot.type == SUB_SLOT_XREG || op_addr.slot.type == SUB_SLOT_TMP);
    // Dirty hack to set address size
    op_addr.slot.op_type = LLVMInt64;
    assert(op_addr.slot.op_type <= (op_addr.slot.type == SUB_SLOT_TMP ? stack->tmp.tcg_ty[op_addr.slot.idx] : stack->xreg.tcg_ty[op_addr.slot.idx]));
    LLVMTypeRef ty_addr = get_llvm_type(LLVMInt64);
    LLVMTypeRef ty_val = get_llvm_type(u->operands[1].slot.op_type);
    LLVMValueRef addr = get_input_val_for_operand(&op_addr, stack, prefix);
    LLVMValueRef ptr = LLVMBuildIntToPtr(builder, addr, LLVMPointerType(ty_val, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "ptr"));
    LLVMValueRef val = NULL;
    if (is_store) {
        val = get_input_val_for_operand(&u->operands[0], stack, prefix);
        LLVMType src_ty = get_operand_type(&u->operands[0]);
        if (u->operands[1].slot.op_type < src_ty) {
            val = shrink_llvm_value(val, src_ty, u->operands[1].slot.op_type);
        } else if (u->operands[1].slot.op_type > src_ty) {
            if (u->operands[2].attr_info.p.storage.ext == SIGN) {
                val = LLVMBuildSExt(builder, val, get_llvm_type(u->operands[1].slot.op_type), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "sext"));
            } else {
                val = LLVMBuildZExt(builder, val, get_llvm_type(u->operands[1].slot.op_type), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "zext"));
            }
        }
    }
    unsigned align = alignment_from_attr(u->operands[2].attr_info, u->operands[1].slot.op_type);
    unsigned size = storage_size_in_bytes(u->operands[2].attr_info.p.storage.size);
    if (u->operands[2].attr_info.p.storage.atomic == ATOM_NONE) {
        // Explicitly this is not an atomic operation
        if (!is_store) {
            val = build_load_with_alignment(builder, ty_val, ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), align, GUEST_TAG);
        } else {
            build_store_with_alignment(builder, val, ptr, align, GUEST_TAG);
        }
    } else if (u->operands[2].attr_info.p.storage.atomic == ATOM_IFALIGN) {
        if (align >= size) {
            if (!is_store) {
                val = build_load_with_alignment(builder, ty_val, ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), align, GUEST_TAG);
                LLVMSetOrdering(val, LLVMAtomicOrderingMonotonic);
            } else {
                LLVMValueRef st = build_store_with_alignment(builder, val, ptr, align, GUEST_TAG);
                LLVMSetOrdering(st, LLVMAtomicOrderingMonotonic);
            }
        } else {
            // Need runtime logic to decide the address is aligned or not
            LLVMValueRef addr_align_check = LLVMBuildAnd(builder, addr, LLVMConstInt(ty_addr, (size - 1), 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "align_check"));
            LLVMValueRef b = LLVMBuildICmp(builder, LLVMIntEQ, addr_align_check, LLVMConstInt(ty_addr, 0, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "addr_al"));
            LLVMBasicBlockRef bb_addr_al = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "al"));
            LLVMBasicBlockRef bb_addr_unal = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "unal"));
            LLVMBasicBlockRef bb_addr_merge = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "merge"));
            LLVMBuildCondBr(builder, b, bb_addr_al, bb_addr_unal);

            // Atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_al);
            LLVMValueRef val_atomic = NULL;
            if (!is_store) {
                val_atomic = build_load_with_alignment(builder, ty_val, ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), size, GUEST_TAG);
                LLVMSetOrdering(val_atomic, LLVMAtomicOrderingMonotonic);
            } else {
                LLVMValueRef st = build_store_with_alignment(builder, val, ptr, size, GUEST_TAG);
                LLVMSetOrdering(st, LLVMAtomicOrderingMonotonic);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // None-atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_unal);
            LLVMValueRef val_unatomic = NULL;
            if (!is_store) {
                val_unatomic = build_load_with_alignment(builder, ty_val, ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), 1, GUEST_TAG);
            } else {
                build_store_with_alignment(builder, val, ptr, 1, GUEST_TAG);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // Merge results
            LLVMPositionBuilderAtEnd(builder, bb_addr_merge);
            if (!is_store) {
                LLVMValueRef phi = LLVMBuildPhi(builder, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "phi"));
                LLVMValueRef phi_incoming_values[] = {val_atomic, val_unatomic};
                LLVMBasicBlockRef phi_incoming_blocks[] = {bb_addr_al, bb_addr_unal};
                LLVMAddIncoming(phi, phi_incoming_values, phi_incoming_blocks, 2);
                val = phi;
            }
        }
    } else if (u->operands[2].attr_info.p.storage.atomic == ATOM_IFALIGN_PAIR) {
        assert(size > 1);
        LLVMTypeRef ty_half_val = LLVMIntType(LLVMGetIntTypeWidth(ty_val) / 2);
        unsigned half_size = size / 2;
        LLVMValueRef ptr_half_0 = LLVMBuildIntToPtr(builder, addr, LLVMPointerType(ty_half_val, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "ptr_half_0"));
        LLVMValueRef addr_half_1 = LLVMBuildAdd(builder, addr, LLVMConstInt(ty_addr, half_size, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "addr_half_1_val"));
        LLVMValueRef ptr_half_1 = LLVMBuildIntToPtr(builder, addr_half_1, LLVMPointerType(ty_half_val, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "ptr_half_1"));
        if (align >= half_size) {
            if (!is_store) {
                LLVMValueRef lo = build_load_with_alignment(builder, ty_half_val, ptr_half_0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_lo"), align, GUEST_TAG);
                LLVMSetOrdering(lo, LLVMAtomicOrderingMonotonic);
                LLVMValueRef hi = build_load_with_alignment(builder, ty_half_val, ptr_half_1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_hi"), half_size, GUEST_TAG);
                LLVMSetOrdering(hi, LLVMAtomicOrderingMonotonic);

                LLVMValueRef lo_zext = LLVMBuildZExt(builder, lo, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lo_zext"));
                LLVMValueRef hi_zext = LLVMBuildZExt(builder, hi, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_zext"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef hi_shift = LLVMBuildShl(builder, hi_zext, sh, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_shift"));
                val = LLVMBuildOr(builder, lo_zext, hi_shift, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val"));
            } else {
                LLVMValueRef lo = LLVMBuildTrunc(builder, val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "lo"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef sh_val = LLVMBuildLShr(builder, val, sh, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "sh"));
                LLVMValueRef hi = LLVMBuildTrunc(builder, sh_val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "hi"));

                LLVMValueRef st_lo = build_store_with_alignment(builder, lo, ptr_half_0, align, GUEST_TAG);
                LLVMSetOrdering(st_lo, LLVMAtomicOrderingMonotonic);
                LLVMValueRef st_hi = build_store_with_alignment(builder, hi, ptr_half_1, half_size, GUEST_TAG);
                LLVMSetOrdering(st_hi, LLVMAtomicOrderingMonotonic);
            }
        } else {
            // Need runtime logic to decide the address is aligned(to half) or not
            LLVMValueRef addr_align_check = LLVMBuildAnd(builder, addr, LLVMConstInt(ty_addr, (half_size - 1), 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "align_check"));
            LLVMValueRef b = LLVMBuildICmp(builder, LLVMIntEQ, addr_align_check, LLVMConstInt(ty_addr, 0, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "addr_al"));
            LLVMBasicBlockRef bb_addr_al = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "al"));
            LLVMBasicBlockRef bb_addr_unal = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "unal"));
            LLVMBasicBlockRef bb_addr_merge = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "merge"));
            LLVMBuildCondBr(builder, b, bb_addr_al, bb_addr_unal);

            // Atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_al);
            LLVMValueRef val_atomic = NULL;
            if (!is_store) {
                LLVMValueRef lo = build_load_with_alignment(builder, ty_half_val, ptr_half_0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_lo"), half_size, GUEST_TAG);
                LLVMSetOrdering(lo, LLVMAtomicOrderingMonotonic);
                LLVMValueRef hi = build_load_with_alignment(builder, ty_half_val, ptr_half_1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_hi"), half_size, GUEST_TAG);
                LLVMSetOrdering(hi, LLVMAtomicOrderingMonotonic);

                LLVMValueRef lo_zext = LLVMBuildZExt(builder, lo, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lo_zext"));
                LLVMValueRef hi_zext = LLVMBuildZExt(builder, hi, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_zext"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef hi_shift = LLVMBuildShl(builder, hi_zext, sh, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_shift"));
                val_atomic = LLVMBuildOr(builder, lo_zext, hi_shift, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val"));
            } else {
                LLVMValueRef lo = LLVMBuildTrunc(builder, val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "lo"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef sh_val = LLVMBuildLShr(builder, val, sh, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "sh"));
                LLVMValueRef hi = LLVMBuildTrunc(builder, sh_val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "hi"));

                LLVMValueRef st_lo = build_store_with_alignment(builder, lo, ptr_half_0, half_size, GUEST_TAG);
                LLVMSetOrdering(st_lo, LLVMAtomicOrderingMonotonic);
                LLVMValueRef st_hi = build_store_with_alignment(builder, hi, ptr_half_1, half_size, GUEST_TAG);
                LLVMSetOrdering(st_hi, LLVMAtomicOrderingMonotonic);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // None-atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_unal);
            LLVMValueRef val_unatomic = NULL;
            if (!is_store) {
                val_unatomic = build_load_with_alignment(builder, ty_val, ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), 1, GUEST_TAG);
            } else {
                build_store_with_alignment(builder, val, ptr, 1, GUEST_TAG);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // Merge results
            LLVMPositionBuilderAtEnd(builder, bb_addr_merge);
            if (!is_store) {
                LLVMValueRef phi = LLVMBuildPhi(builder, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "phi"));
                LLVMValueRef phi_incoming_values[] = {val_atomic, val_unatomic};
                LLVMBasicBlockRef phi_incoming_blocks[] = {bb_addr_al, bb_addr_unal};
                LLVMAddIncoming(phi, phi_incoming_values, phi_incoming_blocks, 2);
                val = phi;
            }
        }
    } else {
        assert(0);
    }
    if (is_store) {
        return;
    }
    if (u->operands[1].slot.op_type < get_operand_type(&u->operands[0])) {
        if (u->operands[2].attr_info.p.storage.ext == SIGN) {
            val = LLVMBuildSExt(builder, val, get_llvm_type(get_operand_type(&u->operands[0])), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "sext"));
        } else {
            val = LLVMBuildZExt(builder, val, get_llvm_type(get_operand_type(&u->operands[0])), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "zext"));
        }
    }
    if (get_operand_type(&u->operands[1]) > get_operand_type(&u->operands[0])) {
        val = LLVMBuildTrunc(builder, val, get_llvm_type(get_operand_type(&u->operands[0])), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "tr"));
    }
    do_store(&u->operands[0], val, stack, prefix, false);
}

static LLVMValueRef gen_asm_ldp(LLVMBuilderRef builder, LLVMValueRef addr_ptr, const char *prefix) {
    char var_name[32] = {0};
    LLVMTypeRef I64 = get_llvm_type(LLVMInt64);
    LLVMTypeRef Ptr = LLVMPointerType(LLVMInt128Type(), 0);
    LLVMTypeRef PairElems[2] = {I64, I64};
    LLVMTypeRef PairTy = LLVMStructType(PairElems, 2, 0);
    LLVMTypeRef AsmFnTy = LLVMFunctionType(PairTy, &Ptr, 1, 0);

    /* LLVM inline asm uses $0/$1/$2; "=r,=r,r" → two i64 outputs, ptr input. */
    static const char Asm[] = "ldp $0, $1, [$2]";
    static const char Cons[] = "=r,=r,r,~{memory}";
    LLVMValueRef AsmVal = LLVMGetInlineAsm(
        AsmFnTy, Asm, strlen(Asm), Cons, strlen(Cons),
        /*HasSideEffects=*/1, /*IsAlignStack=*/0,
        LLVMInlineAsmDialectATT, /*CanThrow=*/0);

    return LLVMBuildCall2(builder, AsmFnTy, AsmVal, &addr_ptr, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ldp"));
}

// Arch with TCG_TARGET_HAS_qemu_ldst_i128 && TCG_TARGET_REG_BITS == 64 could gen_ldst2
// Chech with TCG_TARGET_HAS_qemu_ldst_i128 for details
void translate_ldst2_with_attr(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    bool is_store = (u->opc == qemu_st2_i128);
    assert(u->operands[2].kind == OP_SLOT && u->operands[3].kind == OP_ATTR);
    Operand op_addr = u->operands[2];
    assert(op_addr.slot.type == SUB_SLOT_XREG || op_addr.slot.type == SUB_SLOT_TMP);
    // Dirty hack to set address size
    op_addr.slot.op_type = LLVMInt64;
    assert(op_addr.slot.op_type <= (op_addr.slot.type == SUB_SLOT_TMP ? stack->tmp.tcg_ty[op_addr.slot.idx] : stack->xreg.tcg_ty[op_addr.slot.idx]));
    LLVMTypeRef ty_addr = get_llvm_type(LLVMInt64);
    LLVMTypeRef ty_val = LLVMInt128Type();
    LLVMTypeRef ty_half_val = LLVMIntType(LLVMGetIntTypeWidth(ty_val) / 2);
    LLVMValueRef addr = get_input_val_for_operand(&op_addr, stack, prefix);
    LLVMValueRef addr_ptr = LLVMBuildIntToPtr(builder, addr, LLVMPointerType(ty_val, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "ptr"));
    LLVMValueRef val_lo = NULL;
    LLVMValueRef val_hi = NULL;
    if (is_store) {
        val_lo = get_input_val_for_operand(&u->operands[0], stack, prefix);
        LLVMType src_lo_ty = get_operand_type(&u->operands[0]);
        if (u->operands[2].slot.op_type < src_lo_ty) {
            val_lo = shrink_llvm_value(val_lo, src_lo_ty, u->operands[2].slot.op_type);
        } else if (u->operands[2].slot.op_type > src_lo_ty) {
            val_lo = LLVMBuildZExt(builder, val_lo, get_llvm_type(u->operands[2].slot.op_type), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lo_zext"));
        }
        val_hi = get_input_val_for_operand(&u->operands[1], stack, prefix);
        LLVMType src_hi_ty = get_operand_type(&u->operands[1]);
        if (u->operands[2].slot.op_type < src_hi_ty) {
            val_hi = shrink_llvm_value(val_hi, src_hi_ty, u->operands[2].slot.op_type);
        } else if (u->operands[2].slot.op_type > src_hi_ty) {
            val_hi = LLVMBuildZExt(builder, val_hi, get_llvm_type(u->operands[2].slot.op_type), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "lo_zext"));
        }
    }
    unsigned align = alignment_from_attr(u->operands[3].attr_info, LLVMVector2xi64);
    unsigned size = storage_size_in_bytes(u->operands[3].attr_info.p.storage.size);
    unsigned half_size = size / 2;
    if (u->operands[3].attr_info.p.storage.atomic == ATOM_NONE) {
        if (!is_store) {
            LLVMValueRef val = build_load_with_alignment(builder, ty_val, addr_ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), align, GUEST_TAG);
            val_lo = LLVMBuildTrunc(builder, val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "lo"));
            LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
            LLVMValueRef sh_val = LLVMBuildLShr(builder, val, sh, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "sh"));
            LLVMValueRef val_hi = LLVMBuildTrunc(builder, sh_val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "hi"));
            do_store(&u->operands[0], val_lo, stack, prefix, false);
            do_store(&u->operands[1], val_hi, stack, prefix, false);
        } else {
            LLVMValueRef lo = LLVMBuildZExt(builder, val_lo, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_lo"));
            LLVMValueRef hi = LLVMBuildZExt(builder, val_hi, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_hi"));
            LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
            LLVMValueRef hi_shift = LLVMBuildShl(builder, hi, sh, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_shift"));
            LLVMValueRef val = LLVMBuildOr(builder, lo, hi_shift, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val"));
            build_store_with_alignment(builder, val, addr_ptr, align, GUEST_TAG);
        }
    } else if (u->operands[3].attr_info.p.storage.atomic == ATOM_IFALIGN) {
        if (align == 16) {
            if (!is_store) {
                LLVMValueRef R = gen_asm_ldp(builder, addr_ptr, prefix);
                LLVMValueRef ldp_lo = LLVMBuildExtractValue(builder, R, 0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ldp_lo"));
                LLVMValueRef ldp_hi = LLVMBuildExtractValue(builder, R, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ldp_hi"));
                do_store(&u->operands[0], ldp_lo, stack, prefix, false);
                do_store(&u->operands[1], ldp_hi, stack, prefix, false);
            } else {
                LLVMValueRef lo = LLVMBuildZExt(builder, val_lo, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_lo"));
                LLVMValueRef hi = LLVMBuildZExt(builder, val_hi, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_hi"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef hi_shift = LLVMBuildShl(builder, hi, sh, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_shift"));
                LLVMValueRef val = LLVMBuildOr(builder, lo, hi_shift, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val"));
                LLVMValueRef st = build_store_with_alignment(builder, val, addr_ptr, align, GUEST_TAG);
                LLVMSetOrdering(st, LLVMAtomicOrderingMonotonic);
            }
        } else {
            // Need runtime logic to decide the address is aligned or not
            LLVMValueRef addr_align_check = LLVMBuildAnd(builder, addr, LLVMConstInt(ty_addr, (size - 1), 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "align_check"));
            LLVMValueRef b = LLVMBuildICmp(builder, LLVMIntEQ, addr_align_check, LLVMConstInt(ty_addr, 0, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "addr_al16"));
            LLVMBasicBlockRef bb_addr_al16 = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "al16"));
            LLVMBasicBlockRef bb_addr_unal = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "unal"));
            LLVMBasicBlockRef bb_addr_merge = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "merge"));
            LLVMBuildCondBr(builder, b, bb_addr_al16, bb_addr_unal);

            // Atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_al16);
            LLVMValueRef ldp_lo = NULL;
            LLVMValueRef ldp_hi = NULL;
            if (!is_store) {
                LLVMValueRef R = gen_asm_ldp(builder, addr_ptr, prefix);
                ldp_lo = LLVMBuildExtractValue(builder, R, 0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ldp_lo"));
                ldp_hi = LLVMBuildExtractValue(builder, R, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ldp_hi"));
            } else {
                LLVMValueRef lo = LLVMBuildZExt(builder, val_lo, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_lo"));
                LLVMValueRef hi = LLVMBuildZExt(builder, val_hi, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_hi"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef hi_shift = LLVMBuildShl(builder, hi, sh, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_shift"));
                LLVMValueRef val = LLVMBuildOr(builder, lo, hi_shift, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val"));
                LLVMValueRef st = build_store_with_alignment(builder, val, addr_ptr, size, GUEST_TAG);
                LLVMSetOrdering(st, LLVMAtomicOrderingMonotonic);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // None-atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_unal);
            LLVMValueRef load_lo = NULL;
            LLVMValueRef load_hi = NULL;
            if (!is_store) {
                LLVMValueRef val = build_load_with_alignment(builder, LLVMInt128Type(), addr_ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), align, GUEST_TAG);
                load_lo = LLVMBuildTrunc(builder, val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "lo"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef sh_val = LLVMBuildLShr(builder, val, sh, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "sh"));
                load_hi = LLVMBuildTrunc(builder, sh_val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "hi"));
            } else {
                LLVMValueRef lo = LLVMBuildZExt(builder, val_lo, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_lo"));
                LLVMValueRef hi = LLVMBuildZExt(builder, val_hi, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_hi"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef hi_shift = LLVMBuildShl(builder, hi, sh, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_shift"));
                LLVMValueRef val = LLVMBuildOr(builder, lo, hi_shift, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val"));
                build_store_with_alignment(builder, val, addr_ptr, 1, GUEST_TAG);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // Merge results
            LLVMPositionBuilderAtEnd(builder, bb_addr_merge);
            if (!is_store) {
                LLVMValueRef phi_lo = LLVMBuildPhi(builder, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "phi_lo"));
                LLVMValueRef phi_lo_incoming_values[] = {ldp_lo, load_lo};
                LLVMBasicBlockRef phi_incoming_blocks[] = {bb_addr_al16, bb_addr_unal};
                LLVMAddIncoming(phi_lo, phi_lo_incoming_values, phi_incoming_blocks, 2);
                LLVMValueRef phi_hi = LLVMBuildPhi(builder, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "phi_hi"));
                LLVMValueRef phi_hi_incoming_values[] = {ldp_hi, load_hi};
                LLVMAddIncoming(phi_hi, phi_hi_incoming_values, phi_incoming_blocks, 2);
                do_store(&u->operands[0], phi_lo, stack, prefix, false);
                do_store(&u->operands[1], phi_hi, stack, prefix, false);
            }
        }
    } else if (u->operands[3].attr_info.p.storage.atomic == ATOM_IFALIGN_PAIR) {
        LLVMValueRef ptr_half_0 = LLVMBuildIntToPtr(builder, addr, LLVMPointerType(ty_half_val, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "ptr_half_0"));
        LLVMValueRef addr_half_1 = LLVMBuildAdd(builder, addr, LLVMConstInt(ty_addr, half_size, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "addr_half_1_val"));
        LLVMValueRef ptr_half_1 = LLVMBuildIntToPtr(builder, addr_half_1, LLVMPointerType(ty_half_val, 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "ptr_half_1"));
        if (align >= half_size) {
            if (!is_store) {
                LLVMValueRef lo = build_load_with_alignment(builder, ty_half_val, ptr_half_0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_lo"), align, GUEST_TAG);
                LLVMSetOrdering(lo, LLVMAtomicOrderingMonotonic);
                LLVMValueRef hi = build_load_with_alignment(builder, ty_half_val, ptr_half_1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_hi"), half_size, GUEST_TAG);
                LLVMSetOrdering(hi, LLVMAtomicOrderingMonotonic);
                do_store(&u->operands[0], lo, stack, prefix, false);
                do_store(&u->operands[1], hi, stack, prefix, false);
            } else {
                LLVMValueRef st_lo = build_store_with_alignment(builder, val_lo, ptr_half_0, align, GUEST_TAG);
                LLVMSetOrdering(st_lo, LLVMAtomicOrderingMonotonic);
                LLVMValueRef st_hi = build_store_with_alignment(builder, val_hi, ptr_half_1, half_size, GUEST_TAG);
                LLVMSetOrdering(st_hi, LLVMAtomicOrderingMonotonic);
            }
        } else {
            // Need runtime logic to decide the address is aligned(to half) or not
            LLVMValueRef addr_align_check = LLVMBuildAnd(builder, addr, LLVMConstInt(ty_addr, (half_size - 1), 0), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(addr), "align_check"));
            LLVMValueRef b = LLVMBuildICmp(builder, LLVMIntEQ, addr_align_check, LLVMConstInt(ty_addr, 0, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "addr_al"));
            LLVMBasicBlockRef bb_addr_al = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "al"));
            LLVMBasicBlockRef bb_addr_unal = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "unal"));
            LLVMBasicBlockRef bb_addr_merge = LLVMAppendBasicBlock(F, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "merge"));
            LLVMBuildCondBr(builder, b, bb_addr_al, bb_addr_unal);

            // Atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_al);
            LLVMValueRef atomic_lo = NULL;
            LLVMValueRef atomic_hi = NULL;
            if (!is_store) {
                atomic_lo = build_load_with_alignment(builder, ty_half_val, ptr_half_0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_lo"), half_size, GUEST_TAG);
                LLVMSetOrdering(atomic_lo, LLVMAtomicOrderingMonotonic);
                atomic_hi = build_load_with_alignment(builder, ty_half_val, ptr_half_1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld_hi"), half_size, GUEST_TAG);
                LLVMSetOrdering(atomic_hi, LLVMAtomicOrderingMonotonic);
            } else {
                LLVMValueRef st_lo = build_store_with_alignment(builder, val_lo, ptr_half_0, half_size, GUEST_TAG);
                LLVMSetOrdering(st_lo, LLVMAtomicOrderingMonotonic);
                LLVMValueRef st_hi = build_store_with_alignment(builder, val_hi, ptr_half_1, half_size, GUEST_TAG);
                LLVMSetOrdering(st_hi, LLVMAtomicOrderingMonotonic);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // None-atomic path
            LLVMPositionBuilderAtEnd(builder, bb_addr_unal);
            LLVMValueRef load_lo = NULL;
            LLVMValueRef load_hi = NULL;
            if (!is_store) {
                LLVMValueRef val = build_load_with_alignment(builder, LLVMInt128Type(), addr_ptr, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "ld"), 1, GUEST_TAG);
                load_lo = LLVMBuildTrunc(builder, val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "lo"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef sh_val = LLVMBuildLShr(builder, val, sh, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "sh"));
                load_hi = LLVMBuildTrunc(builder, sh_val, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "hi"));
            } else {
                LLVMValueRef lo = LLVMBuildZExt(builder, val_lo, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_lo"));
                LLVMValueRef hi = LLVMBuildZExt(builder, val_hi, ty_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val_hi"));
                LLVMValueRef sh = LLVMConstInt(ty_val, (half_size * 8), 0);
                LLVMValueRef hi_shift = LLVMBuildShl(builder, hi, sh, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "hi_shift"));
                LLVMValueRef val = LLVMBuildOr(builder, lo, hi_shift, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "val"));
                build_store_with_alignment(builder, val, addr_ptr, 1, GUEST_TAG);
            }
            LLVMBuildBr(builder, bb_addr_merge);

            // Merge results
            LLVMPositionBuilderAtEnd(builder, bb_addr_merge);
            if (!is_store) {
                LLVMValueRef phi_lo = LLVMBuildPhi(builder, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "phi_lo"));
                LLVMValueRef phi_lo_incoming_values[] = {atomic_lo, load_lo};
                LLVMBasicBlockRef phi_incoming_blocks[] = {bb_addr_al, bb_addr_unal};
                LLVMAddIncoming(phi_lo, phi_lo_incoming_values, phi_incoming_blocks, 2);
                LLVMValueRef phi_hi = LLVMBuildPhi(builder, ty_half_val, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "phi_hi"));
                LLVMValueRef phi_hi_incoming_values[] = {atomic_hi, load_hi};
                LLVMAddIncoming(phi_hi, phi_hi_incoming_values, phi_incoming_blocks, 2);
                do_store(&u->operands[0], phi_lo, stack, prefix, false);
                do_store(&u->operands[1], phi_hi, stack, prefix, false);
            }
        }
    } else {
        assert(0);
    }
}

void translate_st(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char var_name[32] = {0};
    LLVMValueRef val = get_input_val_for_operand(&u->operands[0], stack, prefix);
    Operand out = u->operands[1];
    if (u->operand_count == 3) {
        assert(u->operands[1].kind == OP_VEC && u->operands[2].kind == OP_IMM);
        assert(u->operands[2].imm.val < 0x10);
        out.vec.offset = u->operands[2].imm.val;
    }
    if (get_operand_type(&u->operands[0]) > get_operand_type(&u->operands[1])) {
        val = LLVMBuildTrunc(builder, val, get_llvm_type(get_operand_type(&u->operands[1])), assemble_name_2(&var_name[0], sizeof(var_name), LLVMGetValueName(val), "tr"));
    }
    bool skip_env_check = false;
    if (u->operands[0].kind == OP_SLOT && u->operands[0].slot.type == SUB_SLOT_XREG && u->operands[1].kind == OP_ENV && env_regs_offset[u->operands[0].slot.idx] == u->operands[1].env.offset) {
        skip_env_check = true;
    } else if (u->operands[0].kind == OP_VEC && u->operands[1].kind == OP_ENV && get_vec_offset(u->operands[0].vec.idx) == u->operands[1].env.offset) {
        skip_env_check = true;
    }
    do_store(&out, val, stack, prefix, skip_env_check);
}

int translate_func_addr(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    char fname[32] = {0};
    LLVMValueRef TF = NULL;
    assert(u->operands[0].kind == OP_SLOT && u->operands[0].slot.type == SUB_SLOT_TMP);
    int tmp_slot = u->operands[0].slot.idx;
    assert(stack->tmp.tcg_ty[tmp_slot] == LLVMFuncPtr);
    if (u->operands[1].kind == OP_IMM) {
        assert(u->operands[2].kind == OP_IMM);
        TF = get_or_add_func_with_qemuaot_cc(get_func_name(u->operands[1].imm.val, (int)u->operands[2].imm.val, &fname[0], sizeof(fname)), u->operands[1].imm.val, (int)u->operands[2].imm.val);
    } else {
        assert(u->operands[1].kind == OP_SYMBOL);
        TF = get_or_add_helper_with_qemuaot_cc(u->operands[1].symbol, u);
        if (!TF) {
            return 1;
        }
        assert(LLVMCountParamTypes(LLVMGlobalGetValueType(TF)) == LLVMCountParamTypes(stack->tmp.llvm_ty[tmp_slot]));
    }
    build_store_with_alignment(builder, TF, stack->tmp.alloca[tmp_slot], stack->tmp.align[tmp_slot], SPILL_TAG);
    return 0;
}

void translate_call_qemuaot(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, bool is_tail) {
    char var_name[32] = {0};
    LLVMTypeRef f_type = NULL;
    LLVMValueRef loaded_fn = NULL;
    bool callee_scalable = false;
    LLVMTypeRef arg_types[QEMUAOT_PARAM_COUNT] = {NULL};
    int arg_cnt = 0;
    for (int i = 0; i < (XREG_MAX + 2 * XMM_COUNT); ++i) {
        arg_types[arg_cnt++] = get_llvm_type(qemuaot_default_param_type[i]);
    }
    arg_types[arg_cnt++] = LLVMPointerType(get_llvm_type(LLVMInt64), 0);
    if (u->operands[0].kind == OP_SLOT && u->operands[0].slot.type == SUB_SLOT_TMP) {
        int func_slot = u->operands[0].slot.idx;
        assert(stack->tmp.alloca[func_slot] != NULL);
        f_type = stack->tmp.llvm_ty[func_slot];
        if (stack->tmp.tcg_ty[func_slot] != LLVMFuncPtr) {
            f_type = LLVMFunctionType(LLVMVoidType(), arg_types, arg_cnt, 0);
        } else {
            unsigned N = LLVMCountParamTypes(f_type);
            LLVMTypeRef *P = malloc((N ? N : 1) * sizeof(LLVMTypeRef));
            LLVMGetParamTypes(f_type, P);
            if (LLVMGetTypeKind(P[XREG_MAX]) == LLVMScalableVectorTypeKind) {
                callee_scalable = true;
            }
            for (int i = XREG_MAX + 2 * XMM_COUNT + 1; i < N; ++i) {
                assert(LLVMGetTypeKind(P[i]) == LLVMIntegerTypeKind);
                if (LLVMGetIntTypeWidth(P[i]) == 8) {
                    arg_types[arg_cnt++] = get_llvm_type(LLVMInt8);
                } else if (LLVMGetIntTypeWidth(P[i]) == 16) {
                    arg_types[arg_cnt++] = get_llvm_type(LLVMInt16);
                } else if (LLVMGetIntTypeWidth(P[i]) == 32) {
                    arg_types[arg_cnt++] = get_llvm_type(LLVMInt32);
                } else if (LLVMGetIntTypeWidth(P[i]) == 64) {
                    arg_types[arg_cnt++] = get_llvm_type(LLVMInt64);
                } else {
                    assert(0);
                }
            }
            free(P);
        }
        loaded_fn = LLVMBuildLoad2(builder, LLVMPointerType(f_type, 0), stack->tmp.alloca[func_slot], assemble_name_2(&var_name[0], sizeof(var_name), prefix, "loaded_fn"));
    } else {
        assert(u->operands[0].kind == OP_ARG && u->operands[0].arg.idx == -1);
        for (int i = (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val ? (TCG_CALL_PREFIX_COUNT + u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) : TCG_CALL_PREFIX_COUNT);
             i < u->operand_count; ++i) {
            assert(u->operands[i].kind == OP_SLOT);
            arg_types[arg_cnt++] = get_llvm_type(u->operands[i].slot.op_type);
        }
        assert(arg_cnt <= QEMUAOT_PARAM_COUNT);
        // This is the tail call to the next call pointer
        f_type = LLVMFunctionType(LLVMVoidType(), arg_types, arg_cnt, 0);
        loaded_fn = LLVMBuildIntToPtr(builder, LLVMGetParam(F, (LLVMCountParams(F) - 1)), LLVMPointerType(f_type, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "loaded_fn"));
    }

    LLVMValueRef call_args[QEMUAOT_PARAM_COUNT] = {NULL};
    arg_cnt = 0;
    for (int i = 0; i < XREG_MAX; ++i) {
        if (stack->xreg.alloca[i]) {
            call_args[arg_cnt++] = load_from_stack_as_type(&stack->xreg, i, stack->xreg.tcg_ty[i], prefix, qemuaot_default_stack_alloca_name[i]);
        } else {
            call_args[arg_cnt++] = LLVMGetParam(F, i);
        }
    }
    for (int i = 0; i < (2 * XMM_COUNT); ++i) {
        LLVMValueRef arg = NULL;
        if (stack->vector.alloca[i]) {
            arg = load_from_stack_as_type(&stack->vector, i, stack->vector.tcg_ty[i], prefix, qemuaot_default_stack_alloca_name[XREG_MAX + i]);
        } else {
            arg = LLVMGetParam(F, (XREG_MAX + i));
        }
        if (callee_scalable) {
            arg = insert_into_scalable_vector(arg, qemuaot_default_param_type[XREG_MAX + i], prefix);
        }
        call_args[arg_cnt++] = arg;
    }
    call_args[arg_cnt++] = LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT));
    assert(u->operands[TCG_CALL_OUT_FLAG_IDX].kind == OP_IMM);
    for (int i = (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val ? (TCG_CALL_PREFIX_COUNT + u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) : TCG_CALL_PREFIX_COUNT);
         i < u->operand_count; ++i) {
        if (u->operands[i].kind == OP_ENV) {
            LLVMValueRef env_val = LLVMBuildPtrToInt(builder, stack->env, get_llvm_type(LLVMInt64), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "env_val"));
            call_args[arg_cnt++] = LLVMBuildAdd(builder, env_val, LLVMConstInt(get_llvm_type(LLVMInt64), u->operands[i].env.offset, 0), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "env_pointer"));
        } else if (u->operands[i].kind == OP_ARG) {
            if (u->operands[i].arg.idx == -1) {
                call_args[arg_cnt++] = LLVMGetParam(F, (LLVMCountParams(F) - 1));
            } else {
                call_args[arg_cnt++] = LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT + 1 + u->operands[i].arg.idx));
            }
        } else if (u->operands[i].kind != OP_VEC) {
            LLVMValueRef arg = get_input_val_for_operand(&u->operands[i], stack, prefix);
            LLVMTypeRef arg_type = LLVMTypeOf(arg);
            assert(LLVMGetTypeKind(arg_type) == LLVMIntegerTypeKind);
            assert(LLVMGetTypeKind(arg_types[arg_cnt]) == LLVMIntegerTypeKind);
            if (LLVMGetIntTypeWidth(arg_type) < LLVMGetIntTypeWidth(arg_types[arg_cnt])) {
                arg = LLVMBuildZExt(builder, arg, arg_types[arg_cnt], assemble_name_2(&var_name[0], sizeof(var_name), prefix, "arg_zext"));
            } else if (LLVMGetIntTypeWidth(arg_type) > LLVMGetIntTypeWidth(arg_types[arg_cnt])) {
                arg = LLVMBuildTrunc(builder, arg, arg_types[arg_cnt], assemble_name_2(&var_name[0], sizeof(var_name), prefix, "arg_trunc"));
            }
            call_args[arg_cnt++] = arg;
        }
    }
    if (get_counter_setting()) {
        uint64_t call_qemuaot_pos = DISTANCE_FROM_COUNTER_CALL_QEMUAOT_TO_ENV;
        update_counter(LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT)), &call_qemuaot_pos, 1, 1, prefix);
    }
    assert(arg_cnt <= QEMUAOT_PARAM_COUNT);
    LLVMValueRef call_inst = BUILD_CALL2(builder, f_type, loaded_fn, call_args, arg_cnt, u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val ? assemble_name_2(&var_name[0], sizeof(var_name), prefix, "cr") : "");
    if (is_tail) {
        LLVMSetTailCall(call_inst, 1);
    }
    LLVMSetInstructionCallConv(call_inst, QEMUAOT_CC);
    if (is_tail) {
        LLVMBuildRetVoid(builder);
    }
    if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val == 1) {
        do_store(&u->operands[TCG_CALL_PREFIX_COUNT], call_inst, stack, prefix, false);
    } else if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val == 2) {
        LLVMValueRef ret0 = LLVMBuildExtractValue(builder, call_inst, 0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "low"));
        do_store(&u->operands[TCG_CALL_PREFIX_COUNT], ret0, stack, prefix, false);
        LLVMValueRef ret1 = LLVMBuildExtractValue(builder, call_inst, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "high"));
        do_store(&u->operands[TCG_CALL_PREFIX_COUNT + 1], ret1, stack, prefix, false);
    }
}

void translate_call_default(LLVMBuilderRef builder, LLVMValueRef F, FuncInstrList *f, StackAlloca *stack, const UnifiedInstr *u, const char *prefix, bool is_tail) {
    char var_name[32] = {0};
    assert(u->operands[0].kind == OP_SYMBOL);
    HelperType h = u->operands[0].symbol;
    LLVMValueRef TF = get_or_add_func_with_default_cc(h, u);
    LLVMValueRef call_args[MAX_HELPER_PARAM_CNT] = {NULL};
    int arg_cnt = 0;
    assert(u->operands[TCG_CALL_OUT_FLAG_IDX].kind == OP_IMM);
    for (int i = (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val ? (TCG_CALL_PREFIX_COUNT + u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val) : TCG_CALL_PREFIX_COUNT);
         i < u->operand_count; ++i) {
        if (u->operands[i].kind == OP_ENV && u->operands[i].env.offset == 0) {
            call_args[arg_cnt++] = LLVMBuildPtrToInt(builder, stack->env, get_llvm_type(LLVMInt64), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "env"));
        } else if (u->operands[i].kind == OP_ARG) {
            if (u->operands[i].arg.idx == -1) {
                assert(LLVMCountParams(F) > (XREG_MAX + 2 * XMM_COUNT + 1));
                call_args[arg_cnt++] = LLVMGetParam(F, (LLVMCountParams(F) - 1));
            } else {
                assert((XREG_MAX + 2 * XMM_COUNT + 1 + u->operands[i].arg.idx) < LLVMCountParams(F));
                assert(f->added_param_type[u->operands[i].arg.idx] <= LLVMInt64);
                LLVMValueRef arg = LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT + 1 + u->operands[i].arg.idx));
                assert(arg_cnt < MAX_HELPER_PARAM_CNT);
                assert(helper_arg_type[h][arg_cnt] != LLVMInvalidType);
                if (f->added_param_type[u->operands[i].arg.idx] < helper_arg_type[h][arg_cnt]) {
                    arg = LLVMBuildZExt(builder, arg, get_llvm_type(helper_arg_type[h][arg_cnt]), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "arg_zext"));
                } else if (f->added_param_type[u->operands[i].arg.idx] > helper_arg_type[h][arg_cnt]) {
                    arg = LLVMBuildTrunc(builder, arg, get_llvm_type(helper_arg_type[h][arg_cnt]), assemble_name_2(&var_name[0], sizeof(var_name), prefix, "arg_trunc"));
                }
                call_args[arg_cnt++] = arg;
            }
        } else {
            LLVMValueRef arg = get_input_val_for_operand(&u->operands[i], stack, prefix);
            LLVMTypeRef arg_type = LLVMTypeOf(arg);
            assert(arg_cnt < MAX_HELPER_PARAM_CNT);
            assert(helper_arg_type[h][arg_cnt] != LLVMInvalidType);
            LLVMTypeRef arg_type_exp = get_llvm_type(helper_arg_type[h][arg_cnt]);
            if (LLVMGetIntTypeWidth(arg_type) < LLVMGetIntTypeWidth(arg_type_exp)) {
                arg = LLVMBuildZExt(builder, arg, arg_type_exp, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "arg_zext"));
            } else if (LLVMGetIntTypeWidth(arg_type) > LLVMGetIntTypeWidth(arg_type_exp)) {
                arg = LLVMBuildTrunc(builder, arg, arg_type_exp, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "arg_trunc"));
            }
            call_args[arg_cnt++] = arg;
        }
    }
    if (get_counter_setting()) {
        uint64_t pos[] = {DISTANCE_FROM_COUNTERS_HELPER_DEFAULT_TO_ENV, helper_name_hash(h == helper_memset ? "memset" : helper_str[h])};
        update_counter(LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT)), &pos[0], sizeof(pos)/sizeof(pos[0]), 1, prefix);
        uint64_t call_default_pos = DISTANCE_FROM_COUNTER_CALL_DEFAULT_TO_ENV;
        update_counter(LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT)), &call_default_pos, 1, 1, prefix);
    }
    setup_env_for_stack_switch(builder, stack, prefix);
    assert(arg_cnt <= MAX_HELPER_PARAM_CNT);
    LLVMValueRef call_inst = BUILD_CALL2(builder, LLVMGlobalGetValueType(TF), TF, call_args, arg_cnt, u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val ? assemble_name_2(&var_name[0], sizeof(var_name), prefix, "cr") : "");
    if (is_tail) {
        LLVMSetTailCall(call_inst, 1);
        LLVMBuildRetVoid(builder);
    }
    if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val == 1) {
        do_store(&u->operands[TCG_CALL_PREFIX_COUNT], call_inst, stack, prefix, false);
    } else if (u->operands[TCG_CALL_OUT_FLAG_IDX].imm.val == 2) {
        LLVMValueRef ret0 = LLVMBuildExtractValue(builder, call_inst, 0, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "low"));
        do_store(&u->operands[TCG_CALL_PREFIX_COUNT], ret0, stack, prefix, false);
        LLVMValueRef ret1 = LLVMBuildExtractValue(builder, call_inst, 1, assemble_name_2(&var_name[0], sizeof(var_name), prefix, "high"));
        do_store(&u->operands[TCG_CALL_PREFIX_COUNT + 1], ret1, stack, prefix, false);
    }
}

void translate_brcond(LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    assert(u->operands[2].kind == OP_RELOP);
    LLVMValueRef bv = do_cond(builder, get_input_val_for_operand(&u->operands[0], stack, prefix),
                              get_input_val_for_operand(&u->operands[1], stack, prefix),
                              u->operands[2].relop, (u->opc == brcond_i64 ? LLVMInt64 : LLVMInt32), prefix);
    //LLVMBasicBlockRef cur = LLVMGetInsertBlock(builder);
    LLVMBasicBlockRef bb_false = LLVMAppendBasicBlock(F, "bb_false");
    assert(u->operands[3].kind == OP_LABEL);
    char true_bb_name[16] = {0};
    snprintf(true_bb_name, sizeof(true_bb_name), "bb_L%d", u->operands[3].label);
    LLVMBasicBlockRef bb_true = get_bb(F, &true_bb_name[0]);
    if (!bb_true) {
        bb_true = LLVMAppendBasicBlock(F, &true_bb_name[0]);
    }
    //LLVMPositionBuilderAtEnd(builder, cur);
    LLVMBuildCondBr(builder, bv, bb_true, bb_false);
    LLVMPositionBuilderAtEnd(builder, bb_false);
}

void translate_discard(LLVMBuilderRef builder, StackAlloca *stack, const UnifiedInstr *u, const char *prefix) {
    if (u->operands[0].kind == OP_SLOT) {
        if (u->operands[0].slot.type == SUB_SLOT_XREG) {
            build_store_with_alignment(builder, LLVMConstInt(stack->xreg.llvm_ty[u->operands[0].slot.idx], 0, 0), stack->xreg.alloca[u->operands[0].slot.idx], stack->xreg.align[u->operands[0].slot.idx], SPILL_TAG);
        } else if (u->operands[0].slot.type == SUB_SLOT_TMP) {
            build_store_with_alignment(builder, stack->tmp.tcg_ty[u->operands[0].slot.idx] > LLVMInt64 ? get_const_vector(0, stack->tmp.tcg_ty[u->operands[0].slot.idx], prefix) : LLVMConstInt(stack->tmp.llvm_ty[u->operands[0].slot.idx], 0, 0), stack->tmp.alloca[u->operands[0].slot.idx], stack->tmp.align[u->operands[0].slot.idx], SPILL_TAG);
        }
    }
}

static void print_operand(const Operand *op, int is_output, SBuf *b) {
    if (is_output) {
        sbuf_putc(b, '[');
    }
    switch (op->kind) {
    case OP_SLOT:
        switch (op->slot.type) {
        case SUB_SLOT_ENVVAR:
            sbuf_printf(b, "%s(env)", envvar_type_str[op->slot.idx]);
            break;
        case SUB_SLOT_XREG:
            sbuf_printf(b, "%s", xreg_type_str[op->slot.idx]);
            break;
        case SUB_SLOT_TMP:
            sbuf_printf(b, "t%d", op->slot.idx);
            break;
        default:
            assert(0);
        }
        break;
    case OP_IMM:
        sbuf_printf(b, "0x%lx", op->imm.val);
        break;
    case OP_LABEL:
        sbuf_printf(b, "L%d", op->label);
        break;
    case OP_RELOP:
        sbuf_printf(b, "%s", relop_type_str[op->relop]);
        break;
    case OP_ATTR:
        sbuf_printf(b, "attr");
        assert(op->attr_info.subt != SUB_ATTR_INVALID);
        sbuf_printf(b, "-");
        if (op->attr_info.subt == SUB_ATTR_STORAGE) {
            sbuf_printf(b, "stg");
            sbuf_printf(b, ":%s", atomic_type_str[op->attr_info.p.storage.atomic]);
            sbuf_printf(b, ":%s", alignment_type_str[op->attr_info.p.storage.alignment]);
            sbuf_printf(b, ":%s", srcext_type_str[op->attr_info.p.storage.ext]);
            sbuf_printf(b, ":%s", srcsize_type_str[op->attr_info.p.storage.size]);
        } else {
            sbuf_printf(b, "swp");
            sbuf_printf(b, "%s", (op->attr_info.p.swap & (1 << 0)) ? ":iz" : "");
            sbuf_printf(b, "%s", (op->attr_info.p.swap & (1 << 1)) ? ":oz" : "");
            sbuf_printf(b, "%s", (op->attr_info.p.swap & (1 << 2)) ? ":is" : "");
            sbuf_printf(b, "%s", (op->attr_info.p.swap & (1 << 3)) ? ":os" : "");
        }
        break;
    case OP_SYMBOL:
        sbuf_printf(b, "%s", helper_str[op->symbol]);
        break;
    case OP_VEC:
        if (op->vec.offset == 0) {
            sbuf_printf(b, "v%d", op->vec.idx);
        } else {
            sbuf_printf(b, "v%d:o%d", op->vec.idx, op->vec.offset);
        }
        break;
    case OP_ENV:
        if (op->env.offset == 0) {
            sbuf_printf(b, "env");
        } else {
            sbuf_printf(b, "env:0x%lx", op->env.offset);
        }
        break;
    case OP_ARG:
        if (op->arg.idx == -1) {
            sbuf_printf(b, "__last_arg__");
        } else if (op->arg.idx == -2) {
            sbuf_printf(b, "__last_but_one_arg__");
        } else {
            sbuf_printf(b, "arg%d", op->arg.idx);
        }
        break;
    default:
        assert(0);
    }
    if (is_output) {
        sbuf_putc(b, ']');
    }
}

static void print_instr(const UnifiedInstr *u, SBuf *b) {
    sbuf_printf(b, "%s", opcode_type_str[u->opc]);
    if (u->opc == call) {
        sbuf_printf(b, " %s,", helper_str[u->operands[0].symbol]);
        for (int i = TCG_CALL_PREFIX_COUNT; i < u->operand_count; ++i) {
            print_operand(&u->operands[i], (u->operands[2].imm.val && i == TCG_CALL_PREFIX_COUNT) ? 1 : 0, b);
            if (i < (u->operand_count - 1)) {
                sbuf_putc(b, ',');
            }
        }
        return;
    } else if (u->opc == tail_call_qemuaot || u->opc == call_qemuaot) {
        sbuf_putc(b, ' ');
        print_operand(&u->operands[0], 0, b);
        for (int i = TCG_CALL_PREFIX_COUNT; i < u->operand_count; ++i) {
            if (u->operands[i].kind != OP_VEC) {
                sbuf_putc(b, ',');
                print_operand(&u->operands[i], (u->operands[2].imm.val && i == TCG_CALL_PREFIX_COUNT) ? 1 : 0, b);
            }
        }
        sbuf_printf(b, " VEC_ARGS:");
        for (int i = TCG_CALL_PREFIX_COUNT; i < u->operand_count; ++i) {
            if (u->operands[i].kind == OP_VEC) {
                print_operand(&u->operands[i], (u->operands[2].imm.val && i == TCG_CALL_PREFIX_COUNT) ? 1 : 0, b);
                sbuf_putc(b, ',');
            }
        }
        return;
    } else if (u->opc == tail_call_default || u->opc == call_default) {
        sbuf_putc(b, ' ');
        print_operand(&u->operands[0], 0, b);
        for (int i = TCG_CALL_PREFIX_COUNT; i < u->operand_count; ++i) {
            assert(u->operands[i].kind != OP_VEC);
            sbuf_putc(b, ',');
            print_operand(&u->operands[i], (u->operands[2].imm.val && i == TCG_CALL_PREFIX_COUNT) ? 1 : 0, b);
        }
        return;
    } else if (u->vs != 0) {
        sbuf_printf(b, " v%d,e%d,", u->vs, u->es);
    } else {
        sbuf_putc(b, ' ');
    }
    for (int i = 0; i < u->operand_count; ++i) {
        print_operand(&u->operands[i], i < opcoc[u->opc] ? 1 : 0, b);
        if (i < (u->operand_count - 1)) {
            sbuf_putc(b, ',');
        }
    }
}

#define CASE(opc, entry)                            \
        case opc:                                   \
            entry(builder, stack, u, &prefix[0]);   \
            break

#define CASE_BOOL(opc, entry, b)                    \
        case opc:                                   \
            entry(builder, stack, u, &prefix[0], b);\
            break

#define CASE_BSWAP(opc, ty)                                     \
        case opc:                                               \
            translate_bswap(builder, stack, u, &prefix[0], ty); \
            break

#define CASE_EXTRACT(opc, sext)                                     \
        case opc:                                                   \
            translate_extract(builder, stack, u, &prefix[0], sext); \
            break

#define CASE_MULXH(opc, llvm_api)                                       \
        case opc:                                                       \
            translate_mulxh(builder, stack, u, &prefix[0], llvm_api);   \
            break

#define CASE_MULX2(opc, llvm_api)                                       \
        case opc:                                                       \
            translate_mulx2(builder, stack, u, &prefix[0], llvm_api);   \
            break

#define CASE_SETCOND(opc, llvm_api)                                     \
        case opc:                                                       \
            translate_setcond(builder, stack, u, &prefix[0], llvm_api); \
            break

#define CASE_DIV2(opc, ext_api, div_api, rem_api)                       \
        case opc:                                                       \
            translate_div2(builder, F, stack, u, &prefix[0], ext_api, div_api, rem_api);    \
            break

#define CASE_COMMON(opc, llvm_api)                                      \
        case opc:                                                       \
            translate_common(builder, llvm_api, stack, u, &prefix[0]);  \
            break

#define CASE_SHIFT(opc, llvm_api)                                       \
        case opc:                                                       \
            translate_shift(builder, llvm_api, stack, u, &prefix[0]);   \
            break

#define CASE_FUNC(opc, entry)                       \
        case opc:                                   \
            entry(builder, F, stack, u, &prefix[0]);\
            break

#define CASE_FUNC_WITH_RC(opc, entry)               \
        case opc:                                   \
            rc = entry(builder, F, stack, u, &prefix[0]);\
            break

#define CASE_CT_INTRINSIC(opc, intrinsic)           \
        case opc:                                   \
            translate_ct_intrinsic(builder, F, stack, u, &prefix[0], intrinsic);   \
            break

#define CASE_BINARY_INTRINSIC(opc, intrinsic)        \
        case opc:                                   \
            translate_binary_intrinsic(builder, stack, u, &prefix[0], intrinsic);   \
            break

int translate_batch(LLVMModuleRef module, LLVMBuilderRef builder, LLVMValueRef F, StackAlloca *stack, FuncInstrList *f, bool x86_bb_head) {
    int rc = 0;
    int idx = 0;
    char prefix[32] = {0};

    TcgTag tag;
    tcg_tag_init(&tag, LLVMGetModuleContext(module), builder);

#ifdef USE_TCG_DEBUGINFO
    LLVMDIBuilderRef dib = NULL;
    if (tcg_tag_setup_dbg(&tag, module, F, "tcg.ir", "tb", &dib) != 0)
        fprintf(stderr, "warning: debug info setup failed\n");
#endif

    for (const UnifiedInstr *u = f->head; u && !rc; u = u->next, ++idx) {
        snprintf(&prefix[0], sizeof(prefix), "T%d", idx);
        SBuf b;
        char dump_instr_buf[128] = {0};
        sbuf_init(&b, &dump_instr_buf[0], sizeof(dump_instr_buf));
        print_instr(u, &b);
        tcg_tag_begin(&tag, idx, "%s", &dump_instr_buf[0]);
        if (x86_bb_head && u == f->head && get_counter_setting()) {
            uint64_t x86_bb_pos = DISTANCE_FROM_COUNTER_X86_BB_TO_ENV;
            update_counter(LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT)), &x86_bb_pos, 1, 1, prefix);
        }
        switch (u->opc) {
            CASE(addco_i32, translate_addco_subbo);
            CASE(addco_i64, translate_addco_subbo);
            CASE(addci_i32, translate_addci_subbi);
            CASE(addci_i64, translate_addci_subbi);
            CASE(addcio_i32, translate_addcio_subbio);
            CASE(addcio_i64, translate_addcio_subbio);
            CASE(subbo_i32, translate_addco_subbo);
            CASE(subbo_i64, translate_addco_subbo);
            CASE(subbi_i32, translate_addci_subbi);
            CASE(subbi_i64, translate_addci_subbi);
            CASE(subbio_i32, translate_addcio_subbio);
            CASE(subbio_i64, translate_addcio_subbio);
            CASE(addc1o_i32, translate_addcio_subbio);
            CASE(addc1o_i64, translate_addcio_subbio);
            CASE(subb1o_i32, translate_addcio_subbio);
            CASE(subb1o_i64, translate_addcio_subbio);
            CASE_COMMON(add_i32, LLVMBuildAdd);
            CASE_COMMON(add_i64, LLVMBuildAdd);
            CASE_COMMON(add_vec, LLVMBuildAdd);
            CASE_COMMON(sub_i32, LLVMBuildSub);
            CASE_COMMON(sub_i64, LLVMBuildSub);
            CASE_COMMON(sub_vec, LLVMBuildSub);
            CASE(extrl_i64_i32, translate_mov);
            CASE(mov_i32, translate_mov);
            CASE(mov_i64, translate_mov);
            CASE(mov_vec, translate_mov);
            CASE(abs_vec, translate_abs_vec);
            CASE(bitsel_vec, translate_bitsel_vec);
            CASE(cmp_vec, translate_cmp_vec);
            CASE(cmpsel_vec, translate_cmpsel_vec);
            CASE(ctpop_i32, translate_ctpop);
            CASE(ctpop_i64, translate_ctpop);
            CASE_COMMON(divs_i32, LLVMBuildSDiv);
            CASE_COMMON(divs_i64, LLVMBuildSDiv);
            CASE_COMMON(divu_i32, LLVMBuildUDiv);
            CASE_COMMON(divu_i64, LLVMBuildUDiv);
            CASE_COMMON(rems_i32, LLVMBuildSRem);
            CASE_COMMON(rems_i64, LLVMBuildSRem);
            CASE_COMMON(remu_i32, LLVMBuildURem);
            CASE_COMMON(remu_i64, LLVMBuildURem);
            CASE_COMMON(sar_i32, LLVMBuildAShr);
            CASE_COMMON(sar_i64, LLVMBuildAShr);
            CASE_COMMON(and_i32, LLVMBuildAnd);
            CASE_COMMON(and_i64, LLVMBuildAnd);
            CASE_COMMON(and_vec, LLVMBuildAnd);
            CASE_COMMON(mul_i32, LLVMBuildMul);
            CASE_COMMON(mul_i64, LLVMBuildMul);
            CASE_COMMON(mul_vec, LLVMBuildMul);
            CASE_COMMON(or_i32, LLVMBuildOr);
            CASE_COMMON(or_i64, LLVMBuildOr);
            CASE_COMMON(or_vec, LLVMBuildOr);
            CASE_COMMON(shl_i32, LLVMBuildShl);
            CASE_COMMON(shl_i64, LLVMBuildShl);
            CASE_COMMON(shr_i32, LLVMBuildLShr);
            CASE_COMMON(shr_i64, LLVMBuildLShr);
            CASE_COMMON(xor_i32, LLVMBuildXor);
            CASE_COMMON(xor_i64, LLVMBuildXor);
            CASE_COMMON(xor_vec, LLVMBuildXor);
            CASE_CT_INTRINSIC(clz_i32, "llvm.ctlz.i32");
            CASE_CT_INTRINSIC(clz_i64, "llvm.ctlz.i64");
            CASE_CT_INTRINSIC(ctz_i32, "llvm.cttz.i32");
            CASE_CT_INTRINSIC(ctz_i64, "llvm.cttz.i64");
            CASE_BINARY_INTRINSIC(smax_vec, "llvm.smax");
            CASE_BINARY_INTRINSIC(smin_vec, "llvm.smin");
            CASE_BINARY_INTRINSIC(umax_vec, "llvm.umax");
            CASE_BINARY_INTRINSIC(umin_vec, "llvm.umin");
            CASE_BINARY_INTRINSIC(ssadd_vec, "llvm.sadd.sat");
            CASE_BINARY_INTRINSIC(sssub_vec, "llvm.ssub.sat");
            CASE_BINARY_INTRINSIC(usadd_vec, "llvm.uadd.sat");
            CASE_BINARY_INTRINSIC(ussub_vec, "llvm.usub.sat");
            CASE_BOOL(rotl_i32, translate_rotate, true);
            CASE_BOOL(rotl_i64, translate_rotate, true);
            CASE_BOOL(rotli_vec, translate_rotate, true);
            CASE_BOOL(rotls_vec, translate_rotate, true);
            CASE_BOOL(rotlv_vec, translate_rotate, true);
            CASE_BOOL(rotr_i32, translate_rotate, false);
            CASE_BOOL(rotr_i64, translate_rotate, false);
            CASE_BOOL(rotrv_vec, translate_rotate, false);
            CASE_SHIFT(shli_vec, LLVMBuildShl);
            CASE_SHIFT(shls_vec, LLVMBuildShl);
            CASE_SHIFT(shlv_vec, LLVMBuildShl);
            CASE_SHIFT(shri_vec, LLVMBuildLShr);
            CASE_SHIFT(shrs_vec, LLVMBuildLShr);
            CASE_SHIFT(shrv_vec, LLVMBuildLShr);
            CASE_SHIFT(sari_vec, LLVMBuildAShr);
            CASE_SHIFT(sars_vec, LLVMBuildAShr);
            CASE_SHIFT(sarv_vec, LLVMBuildAShr);
            CASE(andc_i32, translate_andc);
            CASE(andc_i64, translate_andc);
            CASE(andc_vec, translate_andc);
            CASE(nor_i32, translate_nor);
            CASE(nor_i64, translate_nor);
            CASE(nor_vec, translate_nor);
            CASE(orc_i32, translate_orc);
            CASE(orc_i64, translate_orc);
            CASE(orc_vec, translate_orc);
            CASE(nand_i32, translate_nand);
            CASE(nand_i64, translate_nand);
            CASE(nand_vec, translate_nand);
            CASE(eqv_i32, translate_eqv);
            CASE(eqv_i64, translate_eqv);
            CASE(eqv_vec, translate_eqv);
            CASE(neg_i32, translate_neg);
            CASE(neg_i64, translate_neg);
            CASE(neg_vec, translate_neg);
            CASE(not_i32, translate_not);
            CASE(not_i64, translate_not);
            CASE(not_vec, translate_not);
            CASE_BSWAP(bswap16_i32, LLVMInt16);
            CASE_BSWAP(bswap16_i64, LLVMInt16);
            CASE_BSWAP(bswap32_i32, LLVMInt32);
            CASE_BSWAP(bswap32_i64, LLVMInt32);
            CASE_BSWAP(bswap64_i64, LLVMInt64);
            CASE(deposit_i32, translate_deposit);
            CASE(deposit_i64, translate_deposit);
            CASE(dupm_vec, translate_dup_vec);
            CASE(dup_vec, translate_dup_vec);
            CASE(extract2_i32, translate_extract2);
            CASE(extract2_i64, translate_extract2);
            CASE_EXTRACT(extract_i32, false);
            CASE_EXTRACT(extract_i64, false);
            CASE_EXTRACT(sextract_i32, true);
            CASE_EXTRACT(sextract_i64, true);
            CASE(extrh_i64_i32, translate_extrh);
            CASE(ext_i32_i64, translate_sext);
            CASE(extu_i32_i64, translate_zext);
            CASE(movcond_i32, translate_movcond);
            CASE(movcond_i64, translate_movcond);
            CASE(movcond_vec, translate_movcond);
            CASE_MULXH(mulsh_i32, LLVMBuildSExt);
            CASE_MULXH(mulsh_i64, LLVMBuildSExt);
            CASE_MULXH(muluh_i32, LLVMBuildZExt);
            CASE_MULXH(muluh_i64, LLVMBuildZExt);
            CASE_MULX2(muls2_i32, LLVMBuildSExt);
            CASE_MULX2(muls2_i64, LLVMBuildSExt);
            CASE_MULX2(mulu2_i32, LLVMBuildZExt);
            CASE_MULX2(mulu2_i64, LLVMBuildZExt);
            CASE_SETCOND(setcond_i32, LLVMBuildZExt);
            CASE_SETCOND(setcond_i64, LLVMBuildZExt);
            CASE_SETCOND(negsetcond_i32, LLVMBuildSExt);
            CASE_SETCOND(negsetcond_i64, LLVMBuildSExt);
            CASE_DIV2(divs2_i32, LLVMBuildSExt, LLVMBuildSDiv, LLVMBuildSRem);
            CASE_DIV2(divs2_i64, LLVMBuildSExt, LLVMBuildSDiv, LLVMBuildSRem);
            CASE_DIV2(divu2_i32, LLVMBuildZExt, LLVMBuildUDiv, LLVMBuildURem);
            CASE_DIV2(divu2_i64, LLVMBuildZExt, LLVMBuildUDiv, LLVMBuildURem);
            CASE(ld8u_i32, translate_ld_zext);
            CASE(ld8u_i64, translate_ld_zext);
            CASE(ld16u_i32, translate_ld_zext);
            CASE(ld16u_i64, translate_ld_zext);
            CASE(ld32u_i64, translate_ld_zext);
            CASE(ld8s_i32, translate_ld_sext);
            CASE(ld8s_i64, translate_ld_sext);
            CASE(ld16s_i32, translate_ld_sext);
            CASE(ld16s_i64, translate_ld_sext);
            CASE(ld32s_i64, translate_ld_sext);
            CASE(ld_vec, translate_ld);
            CASE(ld_i32, translate_ld);
            CASE(ld_i64, translate_ld);
            CASE_FUNC(qemu_ld_i32, translate_ldst_with_attr);
            CASE_FUNC(qemu_ld_i64, translate_ldst_with_attr);
            CASE_FUNC(qemu_ld2_i128, translate_ldst2_with_attr);
            CASE(st8_i32, translate_st);
            CASE(st8_i64, translate_st);
            CASE(st16_i32, translate_st);
            CASE(st16_i64, translate_st);
            CASE(st32_i64, translate_st);
            CASE(st_i32, translate_st);
            CASE(st_i64, translate_st);
            CASE(st_vec, translate_st);
            CASE_FUNC(qemu_st_i32, translate_ldst_with_attr);
            CASE_FUNC(qemu_st_i64, translate_ldst_with_attr);
            CASE_FUNC(qemu_st2_i128, translate_ldst2_with_attr);
            CASE_FUNC(set_label, translate_set_label);
            CASE_FUNC(br, translate_br);
            CASE_FUNC_WITH_RC(func_addr, translate_func_addr);
            CASE_FUNC(brcond_i32, translate_brcond);
            CASE_FUNC(brcond_i64, translate_brcond);
            case tail_call_qemuaot:
                translate_call_qemuaot(builder, F, stack, u, &prefix[0], true);
                break;
            case call_qemuaot:
                translate_call_qemuaot(builder, F, stack, u, &prefix[0], false);
                break;
            case tail_call_default:
                translate_call_default(builder, F, f, stack, u, &prefix[0], true);
                break;
            case call_default:
                translate_call_default(builder, F, f, stack, u, &prefix[0], false);
                break;
            CASE(discard, translate_discard);
            case x86_inst_cnt:
                assert(u->operand_count > 0 && u->operands[0].kind == OP_IMM);
                if (get_counter_setting()) {
                    uint64_t x86_inst_pos = DISTANCE_FROM_COUNTER_X86_INST_TO_ENV;
                    update_counter(LLVMGetParam(F, (XREG_MAX + 2 * XMM_COUNT)), &x86_inst_pos, 1, u->operands[0].imm.val, prefix);
                }
                break;
            default: assert(0);
        }
        tcg_tag_end(&tag);
    }

    //if (tcg_tag_dump_map(&tag, "tb.tcgmap") != 0)
    //    fprintf(stderr, "warning: could not write tb.tcgmap\n");

#ifdef USE_TCG_DEBUGINFO
    if (dib) {
        LLVMDIBuilderFinalize(dib);
        LLVMDisposeDIBuilder(dib);
    }
#endif
    tcg_tag_dispose(&tag);
    return rc;
}
