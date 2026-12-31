; ModuleID = 'qemuaot'
source_filename = "qemuaot"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: noinline nounwind
define qemuaot void @Fx0(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu) #0 section ".text.Fx0" {
entry:
  %rcx.stack = alloca i64, align 8
  store i64 %rcx, ptr %rcx.stack, align 8, !tbaa !0
  %rip.stack = alloca i64, align 8
  store i64 %rip, ptr %rip.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca ptr, align 8
  %tmp3.stack = alloca ptr, align 8
  %tmp4.stack = alloca ptr, align 8
  %tmp5.stack = alloca ptr, align 8
  %tmp6.stack = alloca ptr, align 8
  %tmp7.stack = alloca ptr, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] brcond_i64 rcx,0xffffffffffffffff,tsteq,L0 ========
  %T0.rcx = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !3
  %T0.and_a_b = and i64 %T0.rcx, -1, !tcg.op !3
  %T0.bool = icmp eq i64 %T0.and_a_b, 0, !tcg.op !3
  br i1 %T0.bool, label %bb_L0, label %bb_false, !tcg.op !3

bb_false:                                         ; preds = %entry
; ======== TCG [1] add_i64 [rip],rip,0x38 ========
  %T1.rip = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !4
  %T1.out = add i64 %T1.rip, 56, !tcg.op !4
  store i64 %T1.out, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !4
; ======== TCG [2] ld8u_i64 [t0],env:0xffffffffffffd427 ========
  %T2.envptr = getelementptr i8, ptr %env, i64 -11225, !tcg.op !5
  %T2.envval = load i8, ptr %T2.envptr, align 1, !tbaa !6, !tcg.op !5
  %T2.out = zext i8 %T2.envval to i64, !tcg.op !5
  store i64 %T2.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !5
; ======== TCG [3] brcond_i64 t0,0x0,eq,L1 ========
  %T3.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !8
  %T3.bool = icmp eq i64 %T3.tmp0, 0, !tcg.op !8
  br i1 %T3.bool, label %bb_L1, label %bb_false1, !tcg.op !8

bb_L0:                                            ; preds = %entry
; ======== TCG [8] add_i64 [rip],rip,0x3b ========
  %T8.rip = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !9
  %T8.out = add i64 %T8.rip, 59, !tcg.op !9
  store i64 %T8.out, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !9
; ======== TCG [9] ld8u_i64 [t1],env:0xffffffffffffd427 ========
  %T9.envptr = getelementptr i8, ptr %env, i64 -11225, !tcg.op !10
  %T9.envval = load i8, ptr %T9.envptr, align 1, !tbaa !6, !tcg.op !10
  %T9.out = zext i8 %T9.envval to i64, !tcg.op !10
  store i64 %T9.out, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !10
; ======== TCG [10] brcond_i64 t1,0x0,eq,L2 ========
  %T10.tmp1 = load i64, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !11
  %T10.bool = icmp eq i64 %T10.tmp1, 0, !tcg.op !11
  br i1 %T10.bool, label %bb_L2, label %bb_false2, !tcg.op !11

bb_false1:                                        ; preds = %bb_false
; ======== TCG [4] func_addr t4,0x0,0x3 ========
  store ptr @trampoline_helper_aot_park, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !12
; ======== TCG [5] func_addr t5,0x0,0x2 ========
  store ptr @Fx0_2, ptr %tmp5.stack, align 8, !tbaa !0, !tcg.op !13
; ======== TCG [6] tail_call_qemuaot t4,env,t5 VEC_ARGS: ========
  %T6.loaded_fn = load ptr, ptr %tmp4.stack, align 8, !tcg.op !14
  %T6.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !14
  %T6.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !14
  %T6.env_val = ptrtoint ptr %env to i64, !tcg.op !14
  %T6.env_pointer = add i64 %T6.env_val, 0, !tcg.op !14
  %T6.tmp5 = load i64, ptr %tmp5.stack, align 8, !tbaa !0, !tcg.op !14
  tail call qemuaot void %T6.loaded_fn(i64 %rax, i64 %T6.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T6.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu, i64 %T6.env_pointer, i64 %T6.tmp5), !tcg.op !14
  ret void, !tcg.op !14

bb_L1:                                            ; preds = %bb_false
; ======== TCG [15] func_addr t2,0xa8d77,0x0 ========
  store ptr @Fxa8d77, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !15
; ======== TCG [16] tail_call_qemuaot t2 VEC_ARGS: ========
  %T16.loaded_fn = load ptr, ptr %tmp2.stack, align 8, !tcg.op !16
  %T16.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !16
  %T16.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !16
  tail call qemuaot void %T16.loaded_fn(i64 %rax, i64 %T16.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T16.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !16
  ret void, !tcg.op !16

bb_false2:                                        ; preds = %bb_L0
; ======== TCG [11] func_addr t6,0x0,0x4 ========
  store ptr @trampoline_helper_aot_park, ptr %tmp6.stack, align 8, !tbaa !0, !tcg.op !17
; ======== TCG [12] func_addr t7,0x0,0x1 ========
  store ptr @Fx0_1, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !18
; ======== TCG [13] tail_call_qemuaot t6,env,t7 VEC_ARGS: ========
  %T13.loaded_fn = load ptr, ptr %tmp6.stack, align 8, !tcg.op !19
  %T13.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !19
  %T13.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !19
  %T13.env_val = ptrtoint ptr %env to i64, !tcg.op !19
  %T13.env_pointer = add i64 %T13.env_val, 0, !tcg.op !19
  %T13.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !19
  tail call qemuaot void %T13.loaded_fn(i64 %rax, i64 %T13.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T13.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu, i64 %T13.env_pointer, i64 %T13.tmp7), !tcg.op !19
  ret void, !tcg.op !19

bb_L2:                                            ; preds = %bb_L0
; ======== TCG [18] func_addr t3,0xa8d7a,0x0 ========
  store ptr @Fxa8d7a, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !20
; ======== TCG [19] tail_call_qemuaot t3 VEC_ARGS: ========
  %T19.loaded_fn = load ptr, ptr %tmp3.stack, align 8, !tcg.op !21
  %T19.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !21
  %T19.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !21
  tail call qemuaot void %T19.loaded_fn(i64 %rax, i64 %T19.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T19.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !21
  ret void, !tcg.op !21
}

; Function Attrs: noinline nounwind
define qemuaot void @trampoline_helper_aot_park(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu, i64 %arg0, i64 %nc) #0 section ".text.trampoline" {
entry:
  %v27.stack199 = alloca <2 x i64>, align 16
  %v26.stack196 = alloca <2 x i64>, align 16
  %v25.stack193 = alloca <2 x i64>, align 16
  %v24.stack190 = alloca <2 x i64>, align 16
  %v23.stack187 = alloca <2 x i64>, align 16
  %v22.stack184 = alloca <2 x i64>, align 16
  %v21.stack181 = alloca <2 x i64>, align 16
  %v20.stack178 = alloca <2 x i64>, align 16
  %v19.stack175 = alloca <2 x i64>, align 16
  %v18.stack172 = alloca <2 x i64>, align 16
  %v17.stack169 = alloca <2 x i64>, align 16
  %v16.stack166 = alloca <2 x i64>, align 16
  %v15.stack163 = alloca <2 x i64>, align 16
  %v14.stack160 = alloca <2 x i64>, align 16
  %v13.stack157 = alloca <2 x i64>, align 16
  %v12.stack154 = alloca <2 x i64>, align 16
  %v11.stack151 = alloca <2 x i64>, align 16
  %v10.stack148 = alloca <2 x i64>, align 16
  %v9.stack145 = alloca <2 x i64>, align 16
  %v8.stack142 = alloca <2 x i64>, align 16
  %v7.stack139 = alloca <2 x i64>, align 16
  %v6.stack136 = alloca <2 x i64>, align 16
  %v5.stack133 = alloca <2 x i64>, align 16
  %v4.stack130 = alloca <2 x i64>, align 16
  %v3.stack127 = alloca <2 x i64>, align 16
  %v2.stack124 = alloca <2 x i64>, align 16
  %v1.stack121 = alloca <2 x i64>, align 16
  %v0.stack118 = alloca <2 x i64>, align 16
  %cc_op.stack113 = alloca i32, align 8
  %cc_dst.stack110 = alloca i64, align 8
  %cc_src.stack107 = alloca i64, align 8
  %r15.stack104 = alloca i64, align 8
  %r14.stack101 = alloca i64, align 8
  %r13.stack98 = alloca i64, align 8
  %r12.stack95 = alloca i64, align 8
  %r11.stack92 = alloca i64, align 8
  %r10.stack89 = alloca i64, align 8
  %r9.stack86 = alloca i64, align 8
  %r8.stack83 = alloca i64, align 8
  %rdi.stack80 = alloca i64, align 8
  %rsi.stack77 = alloca i64, align 8
  %rbp.stack74 = alloca i64, align 8
  %rsp.stack71 = alloca i64, align 8
  %rbx.stack68 = alloca i64, align 8
  %rdx.stack65 = alloca i64, align 8
  %rax.stack60 = alloca i64, align 8
  %v27.stack = alloca <2 x i64>, align 16
  %v26.stack = alloca <2 x i64>, align 16
  %v25.stack = alloca <2 x i64>, align 16
  %v24.stack = alloca <2 x i64>, align 16
  %v23.stack = alloca <2 x i64>, align 16
  %v22.stack = alloca <2 x i64>, align 16
  %v21.stack = alloca <2 x i64>, align 16
  %v20.stack = alloca <2 x i64>, align 16
  %v19.stack = alloca <2 x i64>, align 16
  %v18.stack = alloca <2 x i64>, align 16
  %v17.stack = alloca <2 x i64>, align 16
  %v16.stack = alloca <2 x i64>, align 16
  %v15.stack = alloca <2 x i64>, align 16
  %v14.stack = alloca <2 x i64>, align 16
  %v13.stack = alloca <2 x i64>, align 16
  %v12.stack = alloca <2 x i64>, align 16
  %v11.stack = alloca <2 x i64>, align 16
  %v10.stack = alloca <2 x i64>, align 16
  %v9.stack = alloca <2 x i64>, align 16
  %v8.stack = alloca <2 x i64>, align 16
  %v7.stack = alloca <2 x i64>, align 16
  %v6.stack = alloca <2 x i64>, align 16
  %v5.stack = alloca <2 x i64>, align 16
  %v4.stack = alloca <2 x i64>, align 16
  %v3.stack = alloca <2 x i64>, align 16
  %v2.stack = alloca <2 x i64>, align 16
  %v1.stack = alloca <2 x i64>, align 16
  %v0.stack = alloca <2 x i64>, align 16
  %cc_op.stack = alloca i32, align 8
  %cc_dst.stack = alloca i64, align 8
  %cc_src.stack = alloca i64, align 8
  %r15.stack = alloca i64, align 8
  %r14.stack = alloca i64, align 8
  %r13.stack = alloca i64, align 8
  %r12.stack = alloca i64, align 8
  %r11.stack = alloca i64, align 8
  %r10.stack = alloca i64, align 8
  %r9.stack = alloca i64, align 8
  %r8.stack = alloca i64, align 8
  %rdi.stack = alloca i64, align 8
  %rsi.stack = alloca i64, align 8
  %rbp.stack = alloca i64, align 8
  %rsp.stack = alloca i64, align 8
  %rbx.stack = alloca i64, align 8
  %rdx.stack = alloca i64, align 8
  %rax.stack = alloca i64, align 8
  %rcx.stack = alloca i64, align 8
  store i64 %rcx, ptr %rcx.stack, align 8, !tbaa !0
  %rip.stack = alloca i64, align 8
  store i64 %rip, ptr %rip.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] st_i64 rax,env ========
  %T0.envptr = getelementptr i8, ptr %env, i64 0, !tcg.op !22
  store i64 %rax, ptr %T0.envptr, align 16, !tbaa !6, !tcg.op !22
; ======== TCG [1] st_i64 rcx,env:0x8 ========
  %T1.rcx = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !23
  %T1.envptr = getelementptr i8, ptr %env, i64 8, !tcg.op !23
  store i64 %T1.rcx, ptr %T1.envptr, align 8, !tbaa !6, !tcg.op !23
; ======== TCG [2] st_i64 rdx,env:0x10 ========
  %T2.envptr = getelementptr i8, ptr %env, i64 16, !tcg.op !24
  store i64 %rdx, ptr %T2.envptr, align 16, !tbaa !6, !tcg.op !24
; ======== TCG [3] st_i64 rbx,env:0x18 ========
  %T3.envptr = getelementptr i8, ptr %env, i64 24, !tcg.op !25
  store i64 %rbx, ptr %T3.envptr, align 8, !tbaa !6, !tcg.op !25
; ======== TCG [4] st_i64 rsp,env:0x20 ========
  %T4.envptr = getelementptr i8, ptr %env, i64 32, !tcg.op !26
  store i64 %rsp, ptr %T4.envptr, align 16, !tbaa !6, !tcg.op !26
; ======== TCG [5] st_i64 rbp,env:0x28 ========
  %T5.envptr = getelementptr i8, ptr %env, i64 40, !tcg.op !27
  store i64 %rbp, ptr %T5.envptr, align 8, !tbaa !6, !tcg.op !27
; ======== TCG [6] st_i64 rsi,env:0x30 ========
  %T6.envptr = getelementptr i8, ptr %env, i64 48, !tcg.op !28
  store i64 %rsi, ptr %T6.envptr, align 16, !tbaa !6, !tcg.op !28
; ======== TCG [7] st_i64 rdi,env:0x38 ========
  %T7.envptr = getelementptr i8, ptr %env, i64 56, !tcg.op !29
  store i64 %rdi, ptr %T7.envptr, align 8, !tbaa !6, !tcg.op !29
; ======== TCG [8] st_i64 r8,env:0x40 ========
  %T8.envptr = getelementptr i8, ptr %env, i64 64, !tcg.op !30
  store i64 %r8, ptr %T8.envptr, align 16, !tbaa !6, !tcg.op !30
; ======== TCG [9] st_i64 r9,env:0x48 ========
  %T9.envptr = getelementptr i8, ptr %env, i64 72, !tcg.op !31
  store i64 %r9, ptr %T9.envptr, align 8, !tbaa !6, !tcg.op !31
; ======== TCG [10] st_i64 r10,env:0x50 ========
  %T10.envptr = getelementptr i8, ptr %env, i64 80, !tcg.op !32
  store i64 %r10, ptr %T10.envptr, align 16, !tbaa !6, !tcg.op !32
; ======== TCG [11] st_i64 r11,env:0x58 ========
  %T11.envptr = getelementptr i8, ptr %env, i64 88, !tcg.op !33
  store i64 %r11, ptr %T11.envptr, align 8, !tbaa !6, !tcg.op !33
; ======== TCG [12] st_i64 r12,env:0x60 ========
  %T12.envptr = getelementptr i8, ptr %env, i64 96, !tcg.op !34
  store i64 %r12, ptr %T12.envptr, align 16, !tbaa !6, !tcg.op !34
; ======== TCG [13] st_i64 r13,env:0x68 ========
  %T13.envptr = getelementptr i8, ptr %env, i64 104, !tcg.op !35
  store i64 %r13, ptr %T13.envptr, align 8, !tbaa !6, !tcg.op !35
; ======== TCG [14] st_i64 r14,env:0x70 ========
  %T14.envptr = getelementptr i8, ptr %env, i64 112, !tcg.op !36
  store i64 %r14, ptr %T14.envptr, align 16, !tbaa !6, !tcg.op !36
; ======== TCG [15] st_i64 r15,env:0x78 ========
  %T15.envptr = getelementptr i8, ptr %env, i64 120, !tcg.op !37
  store i64 %r15, ptr %T15.envptr, align 8, !tbaa !6, !tcg.op !37
; ======== TCG [16] st_i64 cc_src,env:0x98 ========
  %T16.envptr = getelementptr i8, ptr %env, i64 152, !tcg.op !38
  store i64 %cc_src, ptr %T16.envptr, align 8, !tbaa !6, !tcg.op !38
; ======== TCG [17] st_i64 cc_dst,env:0x90 ========
  %T17.envptr = getelementptr i8, ptr %env, i64 144, !tcg.op !39
  store i64 %cc_dst, ptr %T17.envptr, align 16, !tbaa !6, !tcg.op !39
; ======== TCG [18] st_i32 cc_op,env:0xa8 ========
  %T18.envptr = getelementptr i8, ptr %env, i64 168, !tcg.op !40
  store i32 %cc_op, ptr %T18.envptr, align 8, !tbaa !6, !tcg.op !40
; ======== TCG [19] st_i64 rip,env:0x80 ========
  %T19.rip = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !41
  %T19.envptr = getelementptr i8, ptr %env, i64 128, !tcg.op !41
  store i64 %T19.rip, ptr %T19.envptr, align 16, !tbaa !6, !tcg.op !41
; ======== TCG [20] st_vec v128,e8,v0,env:0x360 ========
  %T20.envptr = getelementptr i8, ptr %env, i64 864, !tcg.op !42
  store <2 x i64> %xmm0, ptr %T20.envptr, align 16, !tbaa !6, !tcg.op !42
; ======== TCG [21] st_vec v128,e8,v1,env:0x370 ========
  %T21.envptr = getelementptr i8, ptr %env, i64 880, !tcg.op !43
  store <2 x i64> %ymm0_h, ptr %T21.envptr, align 16, !tbaa !6, !tcg.op !43
; ======== TCG [22] st_vec v128,e8,v2,env:0x3a0 ========
  %T22.envptr = getelementptr i8, ptr %env, i64 928, !tcg.op !44
  store <2 x i64> %xmm1, ptr %T22.envptr, align 16, !tbaa !6, !tcg.op !44
; ======== TCG [23] st_vec v128,e8,v3,env:0x3b0 ========
  %T23.envptr = getelementptr i8, ptr %env, i64 944, !tcg.op !45
  store <2 x i64> %ymm1_h, ptr %T23.envptr, align 16, !tbaa !6, !tcg.op !45
; ======== TCG [24] st_vec v128,e8,v4,env:0x3e0 ========
  %T24.envptr = getelementptr i8, ptr %env, i64 992, !tcg.op !46
  store <2 x i64> %xmm2, ptr %T24.envptr, align 16, !tbaa !6, !tcg.op !46
; ======== TCG [25] st_vec v128,e8,v5,env:0x3f0 ========
  %T25.envptr = getelementptr i8, ptr %env, i64 1008, !tcg.op !47
  store <2 x i64> %ymm2_h, ptr %T25.envptr, align 16, !tbaa !6, !tcg.op !47
; ======== TCG [26] st_vec v128,e8,v6,env:0x420 ========
  %T26.envptr = getelementptr i8, ptr %env, i64 1056, !tcg.op !48
  store <2 x i64> %xmm3, ptr %T26.envptr, align 16, !tbaa !6, !tcg.op !48
; ======== TCG [27] st_vec v128,e8,v7,env:0x430 ========
  %T27.envptr = getelementptr i8, ptr %env, i64 1072, !tcg.op !49
  store <2 x i64> %ymm3_h, ptr %T27.envptr, align 16, !tbaa !6, !tcg.op !49
; ======== TCG [28] st_vec v128,e8,v8,env:0x460 ========
  %T28.envptr = getelementptr i8, ptr %env, i64 1120, !tcg.op !50
  store <2 x i64> %xmm4, ptr %T28.envptr, align 16, !tbaa !6, !tcg.op !50
; ======== TCG [29] st_vec v128,e8,v9,env:0x470 ========
  %T29.envptr = getelementptr i8, ptr %env, i64 1136, !tcg.op !51
  store <2 x i64> %ymm4_h, ptr %T29.envptr, align 16, !tbaa !6, !tcg.op !51
; ======== TCG [30] st_vec v128,e8,v10,env:0x4a0 ========
  %T30.envptr = getelementptr i8, ptr %env, i64 1184, !tcg.op !52
  store <2 x i64> %xmm5, ptr %T30.envptr, align 16, !tbaa !6, !tcg.op !52
; ======== TCG [31] st_vec v128,e8,v11,env:0x4b0 ========
  %T31.envptr = getelementptr i8, ptr %env, i64 1200, !tcg.op !53
  store <2 x i64> %ymm5_h, ptr %T31.envptr, align 16, !tbaa !6, !tcg.op !53
; ======== TCG [32] st_vec v128,e8,v12,env:0x4e0 ========
  %T32.envptr = getelementptr i8, ptr %env, i64 1248, !tcg.op !54
  store <2 x i64> %xmm6, ptr %T32.envptr, align 16, !tbaa !6, !tcg.op !54
; ======== TCG [33] st_vec v128,e8,v13,env:0x4f0 ========
  %T33.envptr = getelementptr i8, ptr %env, i64 1264, !tcg.op !55
  store <2 x i64> %ymm6_h, ptr %T33.envptr, align 16, !tbaa !6, !tcg.op !55
; ======== TCG [34] st_vec v128,e8,v14,env:0x520 ========
  %T34.envptr = getelementptr i8, ptr %env, i64 1312, !tcg.op !56
  store <2 x i64> %xmm7, ptr %T34.envptr, align 16, !tbaa !6, !tcg.op !56
; ======== TCG [35] st_vec v128,e8,v15,env:0x530 ========
  %T35.envptr = getelementptr i8, ptr %env, i64 1328, !tcg.op !57
  store <2 x i64> %ymm7_h, ptr %T35.envptr, align 16, !tbaa !6, !tcg.op !57
; ======== TCG [36] st_vec v128,e8,v16,env:0x560 ========
  %T36.envptr = getelementptr i8, ptr %env, i64 1376, !tcg.op !58
  store <2 x i64> %xmm8, ptr %T36.envptr, align 16, !tbaa !6, !tcg.op !58
; ======== TCG [37] st_vec v128,e8,v17,env:0x570 ========
  %T37.envptr = getelementptr i8, ptr %env, i64 1392, !tcg.op !59
  store <2 x i64> %ymm8_h, ptr %T37.envptr, align 16, !tbaa !6, !tcg.op !59
; ======== TCG [38] st_vec v128,e8,v18,env:0x5a0 ========
  %T38.envptr = getelementptr i8, ptr %env, i64 1440, !tcg.op !60
  store <2 x i64> %xmm9, ptr %T38.envptr, align 16, !tbaa !6, !tcg.op !60
; ======== TCG [39] st_vec v128,e8,v19,env:0x5b0 ========
  %T39.envptr = getelementptr i8, ptr %env, i64 1456, !tcg.op !61
  store <2 x i64> %ymm9_h, ptr %T39.envptr, align 16, !tbaa !6, !tcg.op !61
; ======== TCG [40] st_vec v128,e8,v20,env:0x5e0 ========
  %T40.envptr = getelementptr i8, ptr %env, i64 1504, !tcg.op !62
  store <2 x i64> %xmm10, ptr %T40.envptr, align 16, !tbaa !6, !tcg.op !62
; ======== TCG [41] st_vec v128,e8,v21,env:0x5f0 ========
  %T41.envptr = getelementptr i8, ptr %env, i64 1520, !tcg.op !63
  store <2 x i64> %ymm10_h, ptr %T41.envptr, align 16, !tbaa !6, !tcg.op !63
; ======== TCG [42] st_vec v128,e8,v22,env:0x620 ========
  %T42.envptr = getelementptr i8, ptr %env, i64 1568, !tcg.op !64
  store <2 x i64> %xmm11, ptr %T42.envptr, align 16, !tbaa !6, !tcg.op !64
; ======== TCG [43] st_vec v128,e8,v23,env:0x630 ========
  %T43.envptr = getelementptr i8, ptr %env, i64 1584, !tcg.op !65
  store <2 x i64> %ymm11_h, ptr %T43.envptr, align 16, !tbaa !6, !tcg.op !65
; ======== TCG [44] st_vec v128,e8,v24,env:0x660 ========
  %T44.envptr = getelementptr i8, ptr %env, i64 1632, !tcg.op !66
  store <2 x i64> %xmm12, ptr %T44.envptr, align 16, !tbaa !6, !tcg.op !66
; ======== TCG [45] st_vec v128,e8,v25,env:0x670 ========
  %T45.envptr = getelementptr i8, ptr %env, i64 1648, !tcg.op !67
  store <2 x i64> %ymm12_h, ptr %T45.envptr, align 16, !tbaa !6, !tcg.op !67
; ======== TCG [46] st_vec v128,e8,v26,env:0x6a0 ========
  %T46.envptr = getelementptr i8, ptr %env, i64 1696, !tcg.op !68
  store <2 x i64> %xmm13, ptr %T46.envptr, align 16, !tbaa !6, !tcg.op !68
; ======== TCG [47] st_vec v128,e8,v27,env:0x6b0 ========
  %T47.envptr = getelementptr i8, ptr %env, i64 1712, !tcg.op !69
  store <2 x i64> %ymm13_h, ptr %T47.envptr, align 16, !tbaa !6, !tcg.op !69
; ======== TCG [48] call_default helper_aot_park,arg0 ========
  %T48.env = ptrtoint ptr %env to i64, !tcg.op !70
  call void asm "mov x16, $0", "r,~{x16}"(i64 %T48.env), !tcg.op !70
  call void @helper_aot_park(i64 %arg0), !tcg.op !70
; ======== TCG [49] ld_i64 [rax],env ========
  %T49.envptr = getelementptr i8, ptr %env, i64 0, !tcg.op !71
  %T49.envval = load i64, ptr %T49.envptr, align 16, !tbaa !6, !tcg.op !71
  store i64 %T49.envval, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !71
; ======== TCG [50] ld_i64 [rcx],env:0x8 ========
  %T50.envptr = getelementptr i8, ptr %env, i64 8, !tcg.op !72
  %T50.envval = load i64, ptr %T50.envptr, align 8, !tbaa !6, !tcg.op !72
  store i64 %T50.envval, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !72
; ======== TCG [51] ld_i64 [rdx],env:0x10 ========
  %T51.envptr = getelementptr i8, ptr %env, i64 16, !tcg.op !73
  %T51.envval = load i64, ptr %T51.envptr, align 16, !tbaa !6, !tcg.op !73
  store i64 %T51.envval, ptr %rdx.stack, align 8, !tbaa !0, !tcg.op !73
; ======== TCG [52] ld_i64 [rbx],env:0x18 ========
  %T52.envptr = getelementptr i8, ptr %env, i64 24, !tcg.op !74
  %T52.envval = load i64, ptr %T52.envptr, align 8, !tbaa !6, !tcg.op !74
  store i64 %T52.envval, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !74
; ======== TCG [53] ld_i64 [rsp],env:0x20 ========
  %T53.envptr = getelementptr i8, ptr %env, i64 32, !tcg.op !75
  %T53.envval = load i64, ptr %T53.envptr, align 16, !tbaa !6, !tcg.op !75
  store i64 %T53.envval, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !75
; ======== TCG [54] ld_i64 [rbp],env:0x28 ========
  %T54.envptr = getelementptr i8, ptr %env, i64 40, !tcg.op !76
  %T54.envval = load i64, ptr %T54.envptr, align 8, !tbaa !6, !tcg.op !76
  store i64 %T54.envval, ptr %rbp.stack, align 8, !tbaa !0, !tcg.op !76
; ======== TCG [55] ld_i64 [rsi],env:0x30 ========
  %T55.envptr = getelementptr i8, ptr %env, i64 48, !tcg.op !77
  %T55.envval = load i64, ptr %T55.envptr, align 16, !tbaa !6, !tcg.op !77
  store i64 %T55.envval, ptr %rsi.stack, align 8, !tbaa !0, !tcg.op !77
; ======== TCG [56] ld_i64 [rdi],env:0x38 ========
  %T56.envptr = getelementptr i8, ptr %env, i64 56, !tcg.op !78
  %T56.envval = load i64, ptr %T56.envptr, align 8, !tbaa !6, !tcg.op !78
  store i64 %T56.envval, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !78
; ======== TCG [57] ld_i64 [r8],env:0x40 ========
  %T57.envptr = getelementptr i8, ptr %env, i64 64, !tcg.op !79
  %T57.envval = load i64, ptr %T57.envptr, align 16, !tbaa !6, !tcg.op !79
  store i64 %T57.envval, ptr %r8.stack, align 8, !tbaa !0, !tcg.op !79
; ======== TCG [58] ld_i64 [r9],env:0x48 ========
  %T58.envptr = getelementptr i8, ptr %env, i64 72, !tcg.op !80
  %T58.envval = load i64, ptr %T58.envptr, align 8, !tbaa !6, !tcg.op !80
  store i64 %T58.envval, ptr %r9.stack, align 8, !tbaa !0, !tcg.op !80
; ======== TCG [59] ld_i64 [r10],env:0x50 ========
  %T59.envptr = getelementptr i8, ptr %env, i64 80, !tcg.op !81
  %T59.envval = load i64, ptr %T59.envptr, align 16, !tbaa !6, !tcg.op !81
  store i64 %T59.envval, ptr %r10.stack, align 8, !tbaa !0, !tcg.op !81
; ======== TCG [60] ld_i64 [r11],env:0x58 ========
  %T60.envptr = getelementptr i8, ptr %env, i64 88, !tcg.op !82
  %T60.envval = load i64, ptr %T60.envptr, align 8, !tbaa !6, !tcg.op !82
  store i64 %T60.envval, ptr %r11.stack, align 8, !tbaa !0, !tcg.op !82
; ======== TCG [61] ld_i64 [r12],env:0x60 ========
  %T61.envptr = getelementptr i8, ptr %env, i64 96, !tcg.op !83
  %T61.envval = load i64, ptr %T61.envptr, align 16, !tbaa !6, !tcg.op !83
  store i64 %T61.envval, ptr %r12.stack, align 8, !tbaa !0, !tcg.op !83
; ======== TCG [62] ld_i64 [r13],env:0x68 ========
  %T62.envptr = getelementptr i8, ptr %env, i64 104, !tcg.op !84
  %T62.envval = load i64, ptr %T62.envptr, align 8, !tbaa !6, !tcg.op !84
  store i64 %T62.envval, ptr %r13.stack, align 8, !tbaa !0, !tcg.op !84
; ======== TCG [63] ld_i64 [r14],env:0x70 ========
  %T63.envptr = getelementptr i8, ptr %env, i64 112, !tcg.op !85
  %T63.envval = load i64, ptr %T63.envptr, align 16, !tbaa !6, !tcg.op !85
  store i64 %T63.envval, ptr %r14.stack, align 8, !tbaa !0, !tcg.op !85
; ======== TCG [64] ld_i64 [r15],env:0x78 ========
  %T64.envptr = getelementptr i8, ptr %env, i64 120, !tcg.op !86
  %T64.envval = load i64, ptr %T64.envptr, align 8, !tbaa !6, !tcg.op !86
  store i64 %T64.envval, ptr %r15.stack, align 8, !tbaa !0, !tcg.op !86
; ======== TCG [65] ld_i64 [cc_src],env:0x98 ========
  %T65.envptr = getelementptr i8, ptr %env, i64 152, !tcg.op !87
  %T65.envval = load i64, ptr %T65.envptr, align 8, !tbaa !6, !tcg.op !87
  store i64 %T65.envval, ptr %cc_src.stack, align 8, !tbaa !0, !tcg.op !87
; ======== TCG [66] ld_i64 [cc_dst],env:0x90 ========
  %T66.envptr = getelementptr i8, ptr %env, i64 144, !tcg.op !88
  %T66.envval = load i64, ptr %T66.envptr, align 16, !tbaa !6, !tcg.op !88
  store i64 %T66.envval, ptr %cc_dst.stack, align 8, !tbaa !0, !tcg.op !88
; ======== TCG [67] ld_i32 [cc_op],env:0xa8 ========
  %T67.envptr = getelementptr i8, ptr %env, i64 168, !tcg.op !89
  %T67.envval = load i32, ptr %T67.envptr, align 8, !tbaa !6, !tcg.op !89
  store i32 %T67.envval, ptr %cc_op.stack, align 8, !tbaa !0, !tcg.op !89
; ======== TCG [68] ld_i64 [rip],env:0x80 ========
  %T68.envptr = getelementptr i8, ptr %env, i64 128, !tcg.op !90
  %T68.envval = load i64, ptr %T68.envptr, align 16, !tbaa !6, !tcg.op !90
  store i64 %T68.envval, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !90
; ======== TCG [69] ld_vec v128,e8,[v0],env:0x360 ========
  %T69.envptr = getelementptr i8, ptr %env, i64 864, !tcg.op !91
  %T69.envval = load <16 x i8>, ptr %T69.envptr, align 16, !tbaa !6, !tcg.op !91
  store <16 x i8> %T69.envval, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !91
; ======== TCG [70] ld_vec v128,e8,[v1],env:0x370 ========
  %T70.envptr = getelementptr i8, ptr %env, i64 880, !tcg.op !92
  %T70.envval = load <16 x i8>, ptr %T70.envptr, align 16, !tbaa !6, !tcg.op !92
  store <16 x i8> %T70.envval, ptr %v1.stack, align 16, !tbaa !0, !tcg.op !92
; ======== TCG [71] ld_vec v128,e8,[v2],env:0x3a0 ========
  %T71.envptr = getelementptr i8, ptr %env, i64 928, !tcg.op !93
  %T71.envval = load <16 x i8>, ptr %T71.envptr, align 16, !tbaa !6, !tcg.op !93
  store <16 x i8> %T71.envval, ptr %v2.stack, align 16, !tbaa !0, !tcg.op !93
; ======== TCG [72] ld_vec v128,e8,[v3],env:0x3b0 ========
  %T72.envptr = getelementptr i8, ptr %env, i64 944, !tcg.op !94
  %T72.envval = load <16 x i8>, ptr %T72.envptr, align 16, !tbaa !6, !tcg.op !94
  store <16 x i8> %T72.envval, ptr %v3.stack, align 16, !tbaa !0, !tcg.op !94
; ======== TCG [73] ld_vec v128,e8,[v4],env:0x3e0 ========
  %T73.envptr = getelementptr i8, ptr %env, i64 992, !tcg.op !95
  %T73.envval = load <16 x i8>, ptr %T73.envptr, align 16, !tbaa !6, !tcg.op !95
  store <16 x i8> %T73.envval, ptr %v4.stack, align 16, !tbaa !0, !tcg.op !95
; ======== TCG [74] ld_vec v128,e8,[v5],env:0x3f0 ========
  %T74.envptr = getelementptr i8, ptr %env, i64 1008, !tcg.op !96
  %T74.envval = load <16 x i8>, ptr %T74.envptr, align 16, !tbaa !6, !tcg.op !96
  store <16 x i8> %T74.envval, ptr %v5.stack, align 16, !tbaa !0, !tcg.op !96
; ======== TCG [75] ld_vec v128,e8,[v6],env:0x420 ========
  %T75.envptr = getelementptr i8, ptr %env, i64 1056, !tcg.op !97
  %T75.envval = load <16 x i8>, ptr %T75.envptr, align 16, !tbaa !6, !tcg.op !97
  store <16 x i8> %T75.envval, ptr %v6.stack, align 16, !tbaa !0, !tcg.op !97
; ======== TCG [76] ld_vec v128,e8,[v7],env:0x430 ========
  %T76.envptr = getelementptr i8, ptr %env, i64 1072, !tcg.op !98
  %T76.envval = load <16 x i8>, ptr %T76.envptr, align 16, !tbaa !6, !tcg.op !98
  store <16 x i8> %T76.envval, ptr %v7.stack, align 16, !tbaa !0, !tcg.op !98
; ======== TCG [77] ld_vec v128,e8,[v8],env:0x460 ========
  %T77.envptr = getelementptr i8, ptr %env, i64 1120, !tcg.op !99
  %T77.envval = load <16 x i8>, ptr %T77.envptr, align 16, !tbaa !6, !tcg.op !99
  store <16 x i8> %T77.envval, ptr %v8.stack, align 16, !tbaa !0, !tcg.op !99
; ======== TCG [78] ld_vec v128,e8,[v9],env:0x470 ========
  %T78.envptr = getelementptr i8, ptr %env, i64 1136, !tcg.op !100
  %T78.envval = load <16 x i8>, ptr %T78.envptr, align 16, !tbaa !6, !tcg.op !100
  store <16 x i8> %T78.envval, ptr %v9.stack, align 16, !tbaa !0, !tcg.op !100
; ======== TCG [79] ld_vec v128,e8,[v10],env:0x4a0 ========
  %T79.envptr = getelementptr i8, ptr %env, i64 1184, !tcg.op !101
  %T79.envval = load <16 x i8>, ptr %T79.envptr, align 16, !tbaa !6, !tcg.op !101
  store <16 x i8> %T79.envval, ptr %v10.stack, align 16, !tbaa !0, !tcg.op !101
; ======== TCG [80] ld_vec v128,e8,[v11],env:0x4b0 ========
  %T80.envptr = getelementptr i8, ptr %env, i64 1200, !tcg.op !102
  %T80.envval = load <16 x i8>, ptr %T80.envptr, align 16, !tbaa !6, !tcg.op !102
  store <16 x i8> %T80.envval, ptr %v11.stack, align 16, !tbaa !0, !tcg.op !102
; ======== TCG [81] ld_vec v128,e8,[v12],env:0x4e0 ========
  %T81.envptr = getelementptr i8, ptr %env, i64 1248, !tcg.op !103
  %T81.envval = load <16 x i8>, ptr %T81.envptr, align 16, !tbaa !6, !tcg.op !103
  store <16 x i8> %T81.envval, ptr %v12.stack, align 16, !tbaa !0, !tcg.op !103
; ======== TCG [82] ld_vec v128,e8,[v13],env:0x4f0 ========
  %T82.envptr = getelementptr i8, ptr %env, i64 1264, !tcg.op !104
  %T82.envval = load <16 x i8>, ptr %T82.envptr, align 16, !tbaa !6, !tcg.op !104
  store <16 x i8> %T82.envval, ptr %v13.stack, align 16, !tbaa !0, !tcg.op !104
; ======== TCG [83] ld_vec v128,e8,[v14],env:0x520 ========
  %T83.envptr = getelementptr i8, ptr %env, i64 1312, !tcg.op !105
  %T83.envval = load <16 x i8>, ptr %T83.envptr, align 16, !tbaa !6, !tcg.op !105
  store <16 x i8> %T83.envval, ptr %v14.stack, align 16, !tbaa !0, !tcg.op !105
; ======== TCG [84] ld_vec v128,e8,[v15],env:0x530 ========
  %T84.envptr = getelementptr i8, ptr %env, i64 1328, !tcg.op !106
  %T84.envval = load <16 x i8>, ptr %T84.envptr, align 16, !tbaa !6, !tcg.op !106
  store <16 x i8> %T84.envval, ptr %v15.stack, align 16, !tbaa !0, !tcg.op !106
; ======== TCG [85] ld_vec v128,e8,[v16],env:0x560 ========
  %T85.envptr = getelementptr i8, ptr %env, i64 1376, !tcg.op !107
  %T85.envval = load <16 x i8>, ptr %T85.envptr, align 16, !tbaa !6, !tcg.op !107
  store <16 x i8> %T85.envval, ptr %v16.stack, align 16, !tbaa !0, !tcg.op !107
; ======== TCG [86] ld_vec v128,e8,[v17],env:0x570 ========
  %T86.envptr = getelementptr i8, ptr %env, i64 1392, !tcg.op !108
  %T86.envval = load <16 x i8>, ptr %T86.envptr, align 16, !tbaa !6, !tcg.op !108
  store <16 x i8> %T86.envval, ptr %v17.stack, align 16, !tbaa !0, !tcg.op !108
; ======== TCG [87] ld_vec v128,e8,[v18],env:0x5a0 ========
  %T87.envptr = getelementptr i8, ptr %env, i64 1440, !tcg.op !109
  %T87.envval = load <16 x i8>, ptr %T87.envptr, align 16, !tbaa !6, !tcg.op !109
  store <16 x i8> %T87.envval, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !109
; ======== TCG [88] ld_vec v128,e8,[v19],env:0x5b0 ========
  %T88.envptr = getelementptr i8, ptr %env, i64 1456, !tcg.op !110
  %T88.envval = load <16 x i8>, ptr %T88.envptr, align 16, !tbaa !6, !tcg.op !110
  store <16 x i8> %T88.envval, ptr %v19.stack, align 16, !tbaa !0, !tcg.op !110
; ======== TCG [89] ld_vec v128,e8,[v20],env:0x5e0 ========
  %T89.envptr = getelementptr i8, ptr %env, i64 1504, !tcg.op !111
  %T89.envval = load <16 x i8>, ptr %T89.envptr, align 16, !tbaa !6, !tcg.op !111
  store <16 x i8> %T89.envval, ptr %v20.stack, align 16, !tbaa !0, !tcg.op !111
; ======== TCG [90] ld_vec v128,e8,[v21],env:0x5f0 ========
  %T90.envptr = getelementptr i8, ptr %env, i64 1520, !tcg.op !112
  %T90.envval = load <16 x i8>, ptr %T90.envptr, align 16, !tbaa !6, !tcg.op !112
  store <16 x i8> %T90.envval, ptr %v21.stack, align 16, !tbaa !0, !tcg.op !112
; ======== TCG [91] ld_vec v128,e8,[v22],env:0x620 ========
  %T91.envptr = getelementptr i8, ptr %env, i64 1568, !tcg.op !113
  %T91.envval = load <16 x i8>, ptr %T91.envptr, align 16, !tbaa !6, !tcg.op !113
  store <16 x i8> %T91.envval, ptr %v22.stack, align 16, !tbaa !0, !tcg.op !113
; ======== TCG [92] ld_vec v128,e8,[v23],env:0x630 ========
  %T92.envptr = getelementptr i8, ptr %env, i64 1584, !tcg.op !114
  %T92.envval = load <16 x i8>, ptr %T92.envptr, align 16, !tbaa !6, !tcg.op !114
  store <16 x i8> %T92.envval, ptr %v23.stack, align 16, !tbaa !0, !tcg.op !114
; ======== TCG [93] ld_vec v128,e8,[v24],env:0x660 ========
  %T93.envptr = getelementptr i8, ptr %env, i64 1632, !tcg.op !115
  %T93.envval = load <16 x i8>, ptr %T93.envptr, align 16, !tbaa !6, !tcg.op !115
  store <16 x i8> %T93.envval, ptr %v24.stack, align 16, !tbaa !0, !tcg.op !115
; ======== TCG [94] ld_vec v128,e8,[v25],env:0x670 ========
  %T94.envptr = getelementptr i8, ptr %env, i64 1648, !tcg.op !116
  %T94.envval = load <16 x i8>, ptr %T94.envptr, align 16, !tbaa !6, !tcg.op !116
  store <16 x i8> %T94.envval, ptr %v25.stack, align 16, !tbaa !0, !tcg.op !116
; ======== TCG [95] ld_vec v128,e8,[v26],env:0x6a0 ========
  %T95.envptr = getelementptr i8, ptr %env, i64 1696, !tcg.op !117
  %T95.envval = load <16 x i8>, ptr %T95.envptr, align 16, !tbaa !6, !tcg.op !117
  store <16 x i8> %T95.envval, ptr %v26.stack, align 16, !tbaa !0, !tcg.op !117
; ======== TCG [96] ld_vec v128,e8,[v27],env:0x6b0 ========
  %T96.envptr = getelementptr i8, ptr %env, i64 1712, !tcg.op !118
  %T96.envval = load <16 x i8>, ptr %T96.envptr, align 16, !tbaa !6, !tcg.op !118
  store <16 x i8> %T96.envval, ptr %v27.stack, align 16, !tbaa !0, !tcg.op !118
; ======== TCG [97] tail_call_qemuaot __last_arg__ VEC_ARGS: ========
  %T97.loaded_fn = inttoptr i64 %nc to ptr, !tcg.op !119
  %T97.rax.stack = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rdx.stack = load i64, ptr %rdx.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rbx.stack = load i64, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rsp.stack = load i64, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rbp.stack = load i64, ptr %rbp.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rsi.stack = load i64, ptr %rsi.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rdi.stack = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r8.stack = load i64, ptr %r8.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r9.stack = load i64, ptr %r9.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r10.stack = load i64, ptr %r10.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r11.stack = load i64, ptr %r11.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r12.stack = load i64, ptr %r12.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r13.stack = load i64, ptr %r13.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r14.stack = load i64, ptr %r14.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.r15.stack = load i64, ptr %r15.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.cc_src.stack = load i64, ptr %cc_src.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.cc_dst.stack = load i64, ptr %cc_dst.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.cc_op.stack = load i32, ptr %cc_op.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !119
  %T97.v0.stack = load <2 x i64>, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v1.stack = load <2 x i64>, ptr %v1.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v2.stack = load <2 x i64>, ptr %v2.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v3.stack = load <2 x i64>, ptr %v3.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v4.stack = load <2 x i64>, ptr %v4.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v5.stack = load <2 x i64>, ptr %v5.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v6.stack = load <2 x i64>, ptr %v6.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v7.stack = load <2 x i64>, ptr %v7.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v8.stack = load <2 x i64>, ptr %v8.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v9.stack = load <2 x i64>, ptr %v9.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v10.stack = load <2 x i64>, ptr %v10.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v11.stack = load <2 x i64>, ptr %v11.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v12.stack = load <2 x i64>, ptr %v12.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v13.stack = load <2 x i64>, ptr %v13.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v14.stack = load <2 x i64>, ptr %v14.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v15.stack = load <2 x i64>, ptr %v15.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v16.stack = load <2 x i64>, ptr %v16.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v17.stack = load <2 x i64>, ptr %v17.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v18.stack = load <2 x i64>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v19.stack = load <2 x i64>, ptr %v19.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v20.stack = load <2 x i64>, ptr %v20.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v21.stack = load <2 x i64>, ptr %v21.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v22.stack = load <2 x i64>, ptr %v22.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v23.stack = load <2 x i64>, ptr %v23.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v24.stack = load <2 x i64>, ptr %v24.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v25.stack = load <2 x i64>, ptr %v25.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v26.stack = load <2 x i64>, ptr %v26.stack, align 16, !tbaa !0, !tcg.op !119
  %T97.v27.stack = load <2 x i64>, ptr %v27.stack, align 16, !tbaa !0, !tcg.op !119
  tail call qemuaot void %T97.loaded_fn(i64 %T97.rax.stack, i64 %T97.rcx.stack, i64 %T97.rdx.stack, i64 %T97.rbx.stack, i64 %T97.rsp.stack, i64 %T97.rbp.stack, i64 %T97.rsi.stack, i64 %T97.rdi.stack, i64 %T97.r8.stack, i64 %T97.r9.stack, i64 %T97.r10.stack, i64 %T97.r11.stack, i64 %T97.r12.stack, i64 %T97.r13.stack, i64 %T97.r14.stack, i64 %T97.r15.stack, i64 %T97.cc_src.stack, i64 %T97.cc_dst.stack, i32 %T97.cc_op.stack, i64 %T97.rip.stack, <2 x i64> %T97.v0.stack, <2 x i64> %T97.v1.stack, <2 x i64> %T97.v2.stack, <2 x i64> %T97.v3.stack, <2 x i64> %T97.v4.stack, <2 x i64> %T97.v5.stack, <2 x i64> %T97.v6.stack, <2 x i64> %T97.v7.stack, <2 x i64> %T97.v8.stack, <2 x i64> %T97.v9.stack, <2 x i64> %T97.v10.stack, <2 x i64> %T97.v11.stack, <2 x i64> %T97.v12.stack, <2 x i64> %T97.v13.stack, <2 x i64> %T97.v14.stack, <2 x i64> %T97.v15.stack, <2 x i64> %T97.v16.stack, <2 x i64> %T97.v17.stack, <2 x i64> %T97.v18.stack, <2 x i64> %T97.v19.stack, <2 x i64> %T97.v20.stack, <2 x i64> %T97.v21.stack, <2 x i64> %T97.v22.stack, <2 x i64> %T97.v23.stack, <2 x i64> %T97.v24.stack, <2 x i64> %T97.v25.stack, <2 x i64> %T97.v26.stack, <2 x i64> %T97.v27.stack, ptr %cpu), !tcg.op !119
  ret void, !tcg.op !119

entry1:                                           ; No predecessors!
  %rcx.stack2 = alloca i64, align 8
  store i64 %rcx, ptr %rcx.stack2, align 8, !tbaa !0
  %rip.stack3 = alloca i64, align 8
  store i64 %rip, ptr %rip.stack3, align 8, !tbaa !0
  %tmp0.stack4 = alloca i64, align 8
  %tmp1.stack5 = alloca i64, align 8
  %env6 = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] st_i64 rax,env ========
  %T0.envptr7 = getelementptr i8, ptr %env6, i64 0, !tcg.op !22
  store i64 %rax, ptr %T0.envptr7, align 16, !tbaa !6, !tcg.op !22
; ======== TCG [1] st_i64 rcx,env:0x8 ========
  %T1.rcx8 = load i64, ptr %rcx.stack2, align 8, !tbaa !0, !tcg.op !23
  %T1.envptr9 = getelementptr i8, ptr %env6, i64 8, !tcg.op !23
  store i64 %T1.rcx8, ptr %T1.envptr9, align 8, !tbaa !6, !tcg.op !23
; ======== TCG [2] st_i64 rdx,env:0x10 ========
  %T2.envptr10 = getelementptr i8, ptr %env6, i64 16, !tcg.op !24
  store i64 %rdx, ptr %T2.envptr10, align 16, !tbaa !6, !tcg.op !24
; ======== TCG [3] st_i64 rbx,env:0x18 ========
  %T3.envptr11 = getelementptr i8, ptr %env6, i64 24, !tcg.op !25
  store i64 %rbx, ptr %T3.envptr11, align 8, !tbaa !6, !tcg.op !25
; ======== TCG [4] st_i64 rsp,env:0x20 ========
  %T4.envptr12 = getelementptr i8, ptr %env6, i64 32, !tcg.op !26
  store i64 %rsp, ptr %T4.envptr12, align 16, !tbaa !6, !tcg.op !26
; ======== TCG [5] st_i64 rbp,env:0x28 ========
  %T5.envptr13 = getelementptr i8, ptr %env6, i64 40, !tcg.op !27
  store i64 %rbp, ptr %T5.envptr13, align 8, !tbaa !6, !tcg.op !27
; ======== TCG [6] st_i64 rsi,env:0x30 ========
  %T6.envptr14 = getelementptr i8, ptr %env6, i64 48, !tcg.op !28
  store i64 %rsi, ptr %T6.envptr14, align 16, !tbaa !6, !tcg.op !28
; ======== TCG [7] st_i64 rdi,env:0x38 ========
  %T7.envptr15 = getelementptr i8, ptr %env6, i64 56, !tcg.op !29
  store i64 %rdi, ptr %T7.envptr15, align 8, !tbaa !6, !tcg.op !29
; ======== TCG [8] st_i64 r8,env:0x40 ========
  %T8.envptr16 = getelementptr i8, ptr %env6, i64 64, !tcg.op !30
  store i64 %r8, ptr %T8.envptr16, align 16, !tbaa !6, !tcg.op !30
; ======== TCG [9] st_i64 r9,env:0x48 ========
  %T9.envptr17 = getelementptr i8, ptr %env6, i64 72, !tcg.op !31
  store i64 %r9, ptr %T9.envptr17, align 8, !tbaa !6, !tcg.op !31
; ======== TCG [10] st_i64 r10,env:0x50 ========
  %T10.envptr18 = getelementptr i8, ptr %env6, i64 80, !tcg.op !32
  store i64 %r10, ptr %T10.envptr18, align 16, !tbaa !6, !tcg.op !32
; ======== TCG [11] st_i64 r11,env:0x58 ========
  %T11.envptr19 = getelementptr i8, ptr %env6, i64 88, !tcg.op !33
  store i64 %r11, ptr %T11.envptr19, align 8, !tbaa !6, !tcg.op !33
; ======== TCG [12] st_i64 r12,env:0x60 ========
  %T12.envptr20 = getelementptr i8, ptr %env6, i64 96, !tcg.op !34
  store i64 %r12, ptr %T12.envptr20, align 16, !tbaa !6, !tcg.op !34
; ======== TCG [13] st_i64 r13,env:0x68 ========
  %T13.envptr21 = getelementptr i8, ptr %env6, i64 104, !tcg.op !35
  store i64 %r13, ptr %T13.envptr21, align 8, !tbaa !6, !tcg.op !35
; ======== TCG [14] st_i64 r14,env:0x70 ========
  %T14.envptr22 = getelementptr i8, ptr %env6, i64 112, !tcg.op !36
  store i64 %r14, ptr %T14.envptr22, align 16, !tbaa !6, !tcg.op !36
; ======== TCG [15] st_i64 r15,env:0x78 ========
  %T15.envptr23 = getelementptr i8, ptr %env6, i64 120, !tcg.op !37
  store i64 %r15, ptr %T15.envptr23, align 8, !tbaa !6, !tcg.op !37
; ======== TCG [16] st_i64 cc_src,env:0x98 ========
  %T16.envptr24 = getelementptr i8, ptr %env6, i64 152, !tcg.op !38
  store i64 %cc_src, ptr %T16.envptr24, align 8, !tbaa !6, !tcg.op !38
; ======== TCG [17] st_i64 cc_dst,env:0x90 ========
  %T17.envptr25 = getelementptr i8, ptr %env6, i64 144, !tcg.op !39
  store i64 %cc_dst, ptr %T17.envptr25, align 16, !tbaa !6, !tcg.op !39
; ======== TCG [18] st_i32 cc_op,env:0xa8 ========
  %T18.envptr26 = getelementptr i8, ptr %env6, i64 168, !tcg.op !40
  store i32 %cc_op, ptr %T18.envptr26, align 8, !tbaa !6, !tcg.op !40
; ======== TCG [19] st_i64 rip,env:0x80 ========
  %T19.rip27 = load i64, ptr %rip.stack3, align 8, !tbaa !0, !tcg.op !41
  %T19.envptr28 = getelementptr i8, ptr %env6, i64 128, !tcg.op !41
  store i64 %T19.rip27, ptr %T19.envptr28, align 16, !tbaa !6, !tcg.op !41
; ======== TCG [20] st_vec v128,e8,v0,env:0x360 ========
  %T20.envptr29 = getelementptr i8, ptr %env6, i64 864, !tcg.op !42
  store <2 x i64> %xmm0, ptr %T20.envptr29, align 16, !tbaa !6, !tcg.op !42
; ======== TCG [21] st_vec v128,e8,v1,env:0x370 ========
  %T21.envptr30 = getelementptr i8, ptr %env6, i64 880, !tcg.op !43
  store <2 x i64> %ymm0_h, ptr %T21.envptr30, align 16, !tbaa !6, !tcg.op !43
; ======== TCG [22] st_vec v128,e8,v2,env:0x3a0 ========
  %T22.envptr31 = getelementptr i8, ptr %env6, i64 928, !tcg.op !44
  store <2 x i64> %xmm1, ptr %T22.envptr31, align 16, !tbaa !6, !tcg.op !44
; ======== TCG [23] st_vec v128,e8,v3,env:0x3b0 ========
  %T23.envptr32 = getelementptr i8, ptr %env6, i64 944, !tcg.op !45
  store <2 x i64> %ymm1_h, ptr %T23.envptr32, align 16, !tbaa !6, !tcg.op !45
; ======== TCG [24] st_vec v128,e8,v4,env:0x3e0 ========
  %T24.envptr33 = getelementptr i8, ptr %env6, i64 992, !tcg.op !46
  store <2 x i64> %xmm2, ptr %T24.envptr33, align 16, !tbaa !6, !tcg.op !46
; ======== TCG [25] st_vec v128,e8,v5,env:0x3f0 ========
  %T25.envptr34 = getelementptr i8, ptr %env6, i64 1008, !tcg.op !47
  store <2 x i64> %ymm2_h, ptr %T25.envptr34, align 16, !tbaa !6, !tcg.op !47
; ======== TCG [26] st_vec v128,e8,v6,env:0x420 ========
  %T26.envptr35 = getelementptr i8, ptr %env6, i64 1056, !tcg.op !48
  store <2 x i64> %xmm3, ptr %T26.envptr35, align 16, !tbaa !6, !tcg.op !48
; ======== TCG [27] st_vec v128,e8,v7,env:0x430 ========
  %T27.envptr36 = getelementptr i8, ptr %env6, i64 1072, !tcg.op !49
  store <2 x i64> %ymm3_h, ptr %T27.envptr36, align 16, !tbaa !6, !tcg.op !49
; ======== TCG [28] st_vec v128,e8,v8,env:0x460 ========
  %T28.envptr37 = getelementptr i8, ptr %env6, i64 1120, !tcg.op !50
  store <2 x i64> %xmm4, ptr %T28.envptr37, align 16, !tbaa !6, !tcg.op !50
; ======== TCG [29] st_vec v128,e8,v9,env:0x470 ========
  %T29.envptr38 = getelementptr i8, ptr %env6, i64 1136, !tcg.op !51
  store <2 x i64> %ymm4_h, ptr %T29.envptr38, align 16, !tbaa !6, !tcg.op !51
; ======== TCG [30] st_vec v128,e8,v10,env:0x4a0 ========
  %T30.envptr39 = getelementptr i8, ptr %env6, i64 1184, !tcg.op !52
  store <2 x i64> %xmm5, ptr %T30.envptr39, align 16, !tbaa !6, !tcg.op !52
; ======== TCG [31] st_vec v128,e8,v11,env:0x4b0 ========
  %T31.envptr40 = getelementptr i8, ptr %env6, i64 1200, !tcg.op !53
  store <2 x i64> %ymm5_h, ptr %T31.envptr40, align 16, !tbaa !6, !tcg.op !53
; ======== TCG [32] st_vec v128,e8,v12,env:0x4e0 ========
  %T32.envptr41 = getelementptr i8, ptr %env6, i64 1248, !tcg.op !54
  store <2 x i64> %xmm6, ptr %T32.envptr41, align 16, !tbaa !6, !tcg.op !54
; ======== TCG [33] st_vec v128,e8,v13,env:0x4f0 ========
  %T33.envptr42 = getelementptr i8, ptr %env6, i64 1264, !tcg.op !55
  store <2 x i64> %ymm6_h, ptr %T33.envptr42, align 16, !tbaa !6, !tcg.op !55
; ======== TCG [34] st_vec v128,e8,v14,env:0x520 ========
  %T34.envptr43 = getelementptr i8, ptr %env6, i64 1312, !tcg.op !56
  store <2 x i64> %xmm7, ptr %T34.envptr43, align 16, !tbaa !6, !tcg.op !56
; ======== TCG [35] st_vec v128,e8,v15,env:0x530 ========
  %T35.envptr44 = getelementptr i8, ptr %env6, i64 1328, !tcg.op !57
  store <2 x i64> %ymm7_h, ptr %T35.envptr44, align 16, !tbaa !6, !tcg.op !57
; ======== TCG [36] st_vec v128,e8,v16,env:0x560 ========
  %T36.envptr45 = getelementptr i8, ptr %env6, i64 1376, !tcg.op !58
  store <2 x i64> %xmm8, ptr %T36.envptr45, align 16, !tbaa !6, !tcg.op !58
; ======== TCG [37] st_vec v128,e8,v17,env:0x570 ========
  %T37.envptr46 = getelementptr i8, ptr %env6, i64 1392, !tcg.op !59
  store <2 x i64> %ymm8_h, ptr %T37.envptr46, align 16, !tbaa !6, !tcg.op !59
; ======== TCG [38] st_vec v128,e8,v18,env:0x5a0 ========
  %T38.envptr47 = getelementptr i8, ptr %env6, i64 1440, !tcg.op !60
  store <2 x i64> %xmm9, ptr %T38.envptr47, align 16, !tbaa !6, !tcg.op !60
; ======== TCG [39] st_vec v128,e8,v19,env:0x5b0 ========
  %T39.envptr48 = getelementptr i8, ptr %env6, i64 1456, !tcg.op !61
  store <2 x i64> %ymm9_h, ptr %T39.envptr48, align 16, !tbaa !6, !tcg.op !61
; ======== TCG [40] st_vec v128,e8,v20,env:0x5e0 ========
  %T40.envptr49 = getelementptr i8, ptr %env6, i64 1504, !tcg.op !62
  store <2 x i64> %xmm10, ptr %T40.envptr49, align 16, !tbaa !6, !tcg.op !62
; ======== TCG [41] st_vec v128,e8,v21,env:0x5f0 ========
  %T41.envptr50 = getelementptr i8, ptr %env6, i64 1520, !tcg.op !63
  store <2 x i64> %ymm10_h, ptr %T41.envptr50, align 16, !tbaa !6, !tcg.op !63
; ======== TCG [42] st_vec v128,e8,v22,env:0x620 ========
  %T42.envptr51 = getelementptr i8, ptr %env6, i64 1568, !tcg.op !64
  store <2 x i64> %xmm11, ptr %T42.envptr51, align 16, !tbaa !6, !tcg.op !64
; ======== TCG [43] st_vec v128,e8,v23,env:0x630 ========
  %T43.envptr52 = getelementptr i8, ptr %env6, i64 1584, !tcg.op !65
  store <2 x i64> %ymm11_h, ptr %T43.envptr52, align 16, !tbaa !6, !tcg.op !65
; ======== TCG [44] st_vec v128,e8,v24,env:0x660 ========
  %T44.envptr53 = getelementptr i8, ptr %env6, i64 1632, !tcg.op !66
  store <2 x i64> %xmm12, ptr %T44.envptr53, align 16, !tbaa !6, !tcg.op !66
; ======== TCG [45] st_vec v128,e8,v25,env:0x670 ========
  %T45.envptr54 = getelementptr i8, ptr %env6, i64 1648, !tcg.op !67
  store <2 x i64> %ymm12_h, ptr %T45.envptr54, align 16, !tbaa !6, !tcg.op !67
; ======== TCG [46] st_vec v128,e8,v26,env:0x6a0 ========
  %T46.envptr55 = getelementptr i8, ptr %env6, i64 1696, !tcg.op !68
  store <2 x i64> %xmm13, ptr %T46.envptr55, align 16, !tbaa !6, !tcg.op !68
; ======== TCG [47] st_vec v128,e8,v27,env:0x6b0 ========
  %T47.envptr56 = getelementptr i8, ptr %env6, i64 1712, !tcg.op !69
  store <2 x i64> %ymm13_h, ptr %T47.envptr56, align 16, !tbaa !6, !tcg.op !69
; ======== TCG [48] call_default helper_aot_park,arg0 ========
  %T48.env57 = ptrtoint ptr %env6 to i64, !tcg.op !70
  call void asm "mov x16, $0", "r,~{x16}"(i64 %T48.env57), !tcg.op !70
  call void @helper_aot_park(i64 %arg0), !tcg.op !70
; ======== TCG [49] ld_i64 [rax],env ========
  %T49.envptr58 = getelementptr i8, ptr %env6, i64 0, !tcg.op !71
  %T49.envval59 = load i64, ptr %T49.envptr58, align 16, !tbaa !6, !tcg.op !71
  store i64 %T49.envval59, ptr %rax.stack60, align 8, !tbaa !0, !tcg.op !71
; ======== TCG [50] ld_i64 [rcx],env:0x8 ========
  %T50.envptr61 = getelementptr i8, ptr %env6, i64 8, !tcg.op !72
  %T50.envval62 = load i64, ptr %T50.envptr61, align 8, !tbaa !6, !tcg.op !72
  store i64 %T50.envval62, ptr %rcx.stack2, align 8, !tbaa !0, !tcg.op !72
; ======== TCG [51] ld_i64 [rdx],env:0x10 ========
  %T51.envptr63 = getelementptr i8, ptr %env6, i64 16, !tcg.op !73
  %T51.envval64 = load i64, ptr %T51.envptr63, align 16, !tbaa !6, !tcg.op !73
  store i64 %T51.envval64, ptr %rdx.stack65, align 8, !tbaa !0, !tcg.op !73
; ======== TCG [52] ld_i64 [rbx],env:0x18 ========
  %T52.envptr66 = getelementptr i8, ptr %env6, i64 24, !tcg.op !74
  %T52.envval67 = load i64, ptr %T52.envptr66, align 8, !tbaa !6, !tcg.op !74
  store i64 %T52.envval67, ptr %rbx.stack68, align 8, !tbaa !0, !tcg.op !74
; ======== TCG [53] ld_i64 [rsp],env:0x20 ========
  %T53.envptr69 = getelementptr i8, ptr %env6, i64 32, !tcg.op !75
  %T53.envval70 = load i64, ptr %T53.envptr69, align 16, !tbaa !6, !tcg.op !75
  store i64 %T53.envval70, ptr %rsp.stack71, align 8, !tbaa !0, !tcg.op !75
; ======== TCG [54] ld_i64 [rbp],env:0x28 ========
  %T54.envptr72 = getelementptr i8, ptr %env6, i64 40, !tcg.op !76
  %T54.envval73 = load i64, ptr %T54.envptr72, align 8, !tbaa !6, !tcg.op !76
  store i64 %T54.envval73, ptr %rbp.stack74, align 8, !tbaa !0, !tcg.op !76
; ======== TCG [55] ld_i64 [rsi],env:0x30 ========
  %T55.envptr75 = getelementptr i8, ptr %env6, i64 48, !tcg.op !77
  %T55.envval76 = load i64, ptr %T55.envptr75, align 16, !tbaa !6, !tcg.op !77
  store i64 %T55.envval76, ptr %rsi.stack77, align 8, !tbaa !0, !tcg.op !77
; ======== TCG [56] ld_i64 [rdi],env:0x38 ========
  %T56.envptr78 = getelementptr i8, ptr %env6, i64 56, !tcg.op !78
  %T56.envval79 = load i64, ptr %T56.envptr78, align 8, !tbaa !6, !tcg.op !78
  store i64 %T56.envval79, ptr %rdi.stack80, align 8, !tbaa !0, !tcg.op !78
; ======== TCG [57] ld_i64 [r8],env:0x40 ========
  %T57.envptr81 = getelementptr i8, ptr %env6, i64 64, !tcg.op !79
  %T57.envval82 = load i64, ptr %T57.envptr81, align 16, !tbaa !6, !tcg.op !79
  store i64 %T57.envval82, ptr %r8.stack83, align 8, !tbaa !0, !tcg.op !79
; ======== TCG [58] ld_i64 [r9],env:0x48 ========
  %T58.envptr84 = getelementptr i8, ptr %env6, i64 72, !tcg.op !80
  %T58.envval85 = load i64, ptr %T58.envptr84, align 8, !tbaa !6, !tcg.op !80
  store i64 %T58.envval85, ptr %r9.stack86, align 8, !tbaa !0, !tcg.op !80
; ======== TCG [59] ld_i64 [r10],env:0x50 ========
  %T59.envptr87 = getelementptr i8, ptr %env6, i64 80, !tcg.op !81
  %T59.envval88 = load i64, ptr %T59.envptr87, align 16, !tbaa !6, !tcg.op !81
  store i64 %T59.envval88, ptr %r10.stack89, align 8, !tbaa !0, !tcg.op !81
; ======== TCG [60] ld_i64 [r11],env:0x58 ========
  %T60.envptr90 = getelementptr i8, ptr %env6, i64 88, !tcg.op !82
  %T60.envval91 = load i64, ptr %T60.envptr90, align 8, !tbaa !6, !tcg.op !82
  store i64 %T60.envval91, ptr %r11.stack92, align 8, !tbaa !0, !tcg.op !82
; ======== TCG [61] ld_i64 [r12],env:0x60 ========
  %T61.envptr93 = getelementptr i8, ptr %env6, i64 96, !tcg.op !83
  %T61.envval94 = load i64, ptr %T61.envptr93, align 16, !tbaa !6, !tcg.op !83
  store i64 %T61.envval94, ptr %r12.stack95, align 8, !tbaa !0, !tcg.op !83
; ======== TCG [62] ld_i64 [r13],env:0x68 ========
  %T62.envptr96 = getelementptr i8, ptr %env6, i64 104, !tcg.op !84
  %T62.envval97 = load i64, ptr %T62.envptr96, align 8, !tbaa !6, !tcg.op !84
  store i64 %T62.envval97, ptr %r13.stack98, align 8, !tbaa !0, !tcg.op !84
; ======== TCG [63] ld_i64 [r14],env:0x70 ========
  %T63.envptr99 = getelementptr i8, ptr %env6, i64 112, !tcg.op !85
  %T63.envval100 = load i64, ptr %T63.envptr99, align 16, !tbaa !6, !tcg.op !85
  store i64 %T63.envval100, ptr %r14.stack101, align 8, !tbaa !0, !tcg.op !85
; ======== TCG [64] ld_i64 [r15],env:0x78 ========
  %T64.envptr102 = getelementptr i8, ptr %env6, i64 120, !tcg.op !86
  %T64.envval103 = load i64, ptr %T64.envptr102, align 8, !tbaa !6, !tcg.op !86
  store i64 %T64.envval103, ptr %r15.stack104, align 8, !tbaa !0, !tcg.op !86
; ======== TCG [65] ld_i64 [cc_src],env:0x98 ========
  %T65.envptr105 = getelementptr i8, ptr %env6, i64 152, !tcg.op !87
  %T65.envval106 = load i64, ptr %T65.envptr105, align 8, !tbaa !6, !tcg.op !87
  store i64 %T65.envval106, ptr %cc_src.stack107, align 8, !tbaa !0, !tcg.op !87
; ======== TCG [66] ld_i64 [cc_dst],env:0x90 ========
  %T66.envptr108 = getelementptr i8, ptr %env6, i64 144, !tcg.op !88
  %T66.envval109 = load i64, ptr %T66.envptr108, align 16, !tbaa !6, !tcg.op !88
  store i64 %T66.envval109, ptr %cc_dst.stack110, align 8, !tbaa !0, !tcg.op !88
; ======== TCG [67] ld_i32 [cc_op],env:0xa8 ========
  %T67.envptr111 = getelementptr i8, ptr %env6, i64 168, !tcg.op !89
  %T67.envval112 = load i32, ptr %T67.envptr111, align 8, !tbaa !6, !tcg.op !89
  store i32 %T67.envval112, ptr %cc_op.stack113, align 8, !tbaa !0, !tcg.op !89
; ======== TCG [68] ld_i64 [rip],env:0x80 ========
  %T68.envptr114 = getelementptr i8, ptr %env6, i64 128, !tcg.op !90
  %T68.envval115 = load i64, ptr %T68.envptr114, align 16, !tbaa !6, !tcg.op !90
  store i64 %T68.envval115, ptr %rip.stack3, align 8, !tbaa !0, !tcg.op !90
; ======== TCG [69] ld_vec v128,e8,[v0],env:0x360 ========
  %T69.envptr116 = getelementptr i8, ptr %env6, i64 864, !tcg.op !91
  %T69.envval117 = load <16 x i8>, ptr %T69.envptr116, align 16, !tbaa !6, !tcg.op !91
  store <16 x i8> %T69.envval117, ptr %v0.stack118, align 16, !tbaa !0, !tcg.op !91
; ======== TCG [70] ld_vec v128,e8,[v1],env:0x370 ========
  %T70.envptr119 = getelementptr i8, ptr %env6, i64 880, !tcg.op !92
  %T70.envval120 = load <16 x i8>, ptr %T70.envptr119, align 16, !tbaa !6, !tcg.op !92
  store <16 x i8> %T70.envval120, ptr %v1.stack121, align 16, !tbaa !0, !tcg.op !92
; ======== TCG [71] ld_vec v128,e8,[v2],env:0x3a0 ========
  %T71.envptr122 = getelementptr i8, ptr %env6, i64 928, !tcg.op !93
  %T71.envval123 = load <16 x i8>, ptr %T71.envptr122, align 16, !tbaa !6, !tcg.op !93
  store <16 x i8> %T71.envval123, ptr %v2.stack124, align 16, !tbaa !0, !tcg.op !93
; ======== TCG [72] ld_vec v128,e8,[v3],env:0x3b0 ========
  %T72.envptr125 = getelementptr i8, ptr %env6, i64 944, !tcg.op !94
  %T72.envval126 = load <16 x i8>, ptr %T72.envptr125, align 16, !tbaa !6, !tcg.op !94
  store <16 x i8> %T72.envval126, ptr %v3.stack127, align 16, !tbaa !0, !tcg.op !94
; ======== TCG [73] ld_vec v128,e8,[v4],env:0x3e0 ========
  %T73.envptr128 = getelementptr i8, ptr %env6, i64 992, !tcg.op !95
  %T73.envval129 = load <16 x i8>, ptr %T73.envptr128, align 16, !tbaa !6, !tcg.op !95
  store <16 x i8> %T73.envval129, ptr %v4.stack130, align 16, !tbaa !0, !tcg.op !95
; ======== TCG [74] ld_vec v128,e8,[v5],env:0x3f0 ========
  %T74.envptr131 = getelementptr i8, ptr %env6, i64 1008, !tcg.op !96
  %T74.envval132 = load <16 x i8>, ptr %T74.envptr131, align 16, !tbaa !6, !tcg.op !96
  store <16 x i8> %T74.envval132, ptr %v5.stack133, align 16, !tbaa !0, !tcg.op !96
; ======== TCG [75] ld_vec v128,e8,[v6],env:0x420 ========
  %T75.envptr134 = getelementptr i8, ptr %env6, i64 1056, !tcg.op !97
  %T75.envval135 = load <16 x i8>, ptr %T75.envptr134, align 16, !tbaa !6, !tcg.op !97
  store <16 x i8> %T75.envval135, ptr %v6.stack136, align 16, !tbaa !0, !tcg.op !97
; ======== TCG [76] ld_vec v128,e8,[v7],env:0x430 ========
  %T76.envptr137 = getelementptr i8, ptr %env6, i64 1072, !tcg.op !98
  %T76.envval138 = load <16 x i8>, ptr %T76.envptr137, align 16, !tbaa !6, !tcg.op !98
  store <16 x i8> %T76.envval138, ptr %v7.stack139, align 16, !tbaa !0, !tcg.op !98
; ======== TCG [77] ld_vec v128,e8,[v8],env:0x460 ========
  %T77.envptr140 = getelementptr i8, ptr %env6, i64 1120, !tcg.op !99
  %T77.envval141 = load <16 x i8>, ptr %T77.envptr140, align 16, !tbaa !6, !tcg.op !99
  store <16 x i8> %T77.envval141, ptr %v8.stack142, align 16, !tbaa !0, !tcg.op !99
; ======== TCG [78] ld_vec v128,e8,[v9],env:0x470 ========
  %T78.envptr143 = getelementptr i8, ptr %env6, i64 1136, !tcg.op !100
  %T78.envval144 = load <16 x i8>, ptr %T78.envptr143, align 16, !tbaa !6, !tcg.op !100
  store <16 x i8> %T78.envval144, ptr %v9.stack145, align 16, !tbaa !0, !tcg.op !100
; ======== TCG [79] ld_vec v128,e8,[v10],env:0x4a0 ========
  %T79.envptr146 = getelementptr i8, ptr %env6, i64 1184, !tcg.op !101
  %T79.envval147 = load <16 x i8>, ptr %T79.envptr146, align 16, !tbaa !6, !tcg.op !101
  store <16 x i8> %T79.envval147, ptr %v10.stack148, align 16, !tbaa !0, !tcg.op !101
; ======== TCG [80] ld_vec v128,e8,[v11],env:0x4b0 ========
  %T80.envptr149 = getelementptr i8, ptr %env6, i64 1200, !tcg.op !102
  %T80.envval150 = load <16 x i8>, ptr %T80.envptr149, align 16, !tbaa !6, !tcg.op !102
  store <16 x i8> %T80.envval150, ptr %v11.stack151, align 16, !tbaa !0, !tcg.op !102
; ======== TCG [81] ld_vec v128,e8,[v12],env:0x4e0 ========
  %T81.envptr152 = getelementptr i8, ptr %env6, i64 1248, !tcg.op !103
  %T81.envval153 = load <16 x i8>, ptr %T81.envptr152, align 16, !tbaa !6, !tcg.op !103
  store <16 x i8> %T81.envval153, ptr %v12.stack154, align 16, !tbaa !0, !tcg.op !103
; ======== TCG [82] ld_vec v128,e8,[v13],env:0x4f0 ========
  %T82.envptr155 = getelementptr i8, ptr %env6, i64 1264, !tcg.op !104
  %T82.envval156 = load <16 x i8>, ptr %T82.envptr155, align 16, !tbaa !6, !tcg.op !104
  store <16 x i8> %T82.envval156, ptr %v13.stack157, align 16, !tbaa !0, !tcg.op !104
; ======== TCG [83] ld_vec v128,e8,[v14],env:0x520 ========
  %T83.envptr158 = getelementptr i8, ptr %env6, i64 1312, !tcg.op !105
  %T83.envval159 = load <16 x i8>, ptr %T83.envptr158, align 16, !tbaa !6, !tcg.op !105
  store <16 x i8> %T83.envval159, ptr %v14.stack160, align 16, !tbaa !0, !tcg.op !105
; ======== TCG [84] ld_vec v128,e8,[v15],env:0x530 ========
  %T84.envptr161 = getelementptr i8, ptr %env6, i64 1328, !tcg.op !106
  %T84.envval162 = load <16 x i8>, ptr %T84.envptr161, align 16, !tbaa !6, !tcg.op !106
  store <16 x i8> %T84.envval162, ptr %v15.stack163, align 16, !tbaa !0, !tcg.op !106
; ======== TCG [85] ld_vec v128,e8,[v16],env:0x560 ========
  %T85.envptr164 = getelementptr i8, ptr %env6, i64 1376, !tcg.op !107
  %T85.envval165 = load <16 x i8>, ptr %T85.envptr164, align 16, !tbaa !6, !tcg.op !107
  store <16 x i8> %T85.envval165, ptr %v16.stack166, align 16, !tbaa !0, !tcg.op !107
; ======== TCG [86] ld_vec v128,e8,[v17],env:0x570 ========
  %T86.envptr167 = getelementptr i8, ptr %env6, i64 1392, !tcg.op !108
  %T86.envval168 = load <16 x i8>, ptr %T86.envptr167, align 16, !tbaa !6, !tcg.op !108
  store <16 x i8> %T86.envval168, ptr %v17.stack169, align 16, !tbaa !0, !tcg.op !108
; ======== TCG [87] ld_vec v128,e8,[v18],env:0x5a0 ========
  %T87.envptr170 = getelementptr i8, ptr %env6, i64 1440, !tcg.op !109
  %T87.envval171 = load <16 x i8>, ptr %T87.envptr170, align 16, !tbaa !6, !tcg.op !109
  store <16 x i8> %T87.envval171, ptr %v18.stack172, align 16, !tbaa !0, !tcg.op !109
; ======== TCG [88] ld_vec v128,e8,[v19],env:0x5b0 ========
  %T88.envptr173 = getelementptr i8, ptr %env6, i64 1456, !tcg.op !110
  %T88.envval174 = load <16 x i8>, ptr %T88.envptr173, align 16, !tbaa !6, !tcg.op !110
  store <16 x i8> %T88.envval174, ptr %v19.stack175, align 16, !tbaa !0, !tcg.op !110
; ======== TCG [89] ld_vec v128,e8,[v20],env:0x5e0 ========
  %T89.envptr176 = getelementptr i8, ptr %env6, i64 1504, !tcg.op !111
  %T89.envval177 = load <16 x i8>, ptr %T89.envptr176, align 16, !tbaa !6, !tcg.op !111
  store <16 x i8> %T89.envval177, ptr %v20.stack178, align 16, !tbaa !0, !tcg.op !111
; ======== TCG [90] ld_vec v128,e8,[v21],env:0x5f0 ========
  %T90.envptr179 = getelementptr i8, ptr %env6, i64 1520, !tcg.op !112
  %T90.envval180 = load <16 x i8>, ptr %T90.envptr179, align 16, !tbaa !6, !tcg.op !112
  store <16 x i8> %T90.envval180, ptr %v21.stack181, align 16, !tbaa !0, !tcg.op !112
; ======== TCG [91] ld_vec v128,e8,[v22],env:0x620 ========
  %T91.envptr182 = getelementptr i8, ptr %env6, i64 1568, !tcg.op !113
  %T91.envval183 = load <16 x i8>, ptr %T91.envptr182, align 16, !tbaa !6, !tcg.op !113
  store <16 x i8> %T91.envval183, ptr %v22.stack184, align 16, !tbaa !0, !tcg.op !113
; ======== TCG [92] ld_vec v128,e8,[v23],env:0x630 ========
  %T92.envptr185 = getelementptr i8, ptr %env6, i64 1584, !tcg.op !114
  %T92.envval186 = load <16 x i8>, ptr %T92.envptr185, align 16, !tbaa !6, !tcg.op !114
  store <16 x i8> %T92.envval186, ptr %v23.stack187, align 16, !tbaa !0, !tcg.op !114
; ======== TCG [93] ld_vec v128,e8,[v24],env:0x660 ========
  %T93.envptr188 = getelementptr i8, ptr %env6, i64 1632, !tcg.op !115
  %T93.envval189 = load <16 x i8>, ptr %T93.envptr188, align 16, !tbaa !6, !tcg.op !115
  store <16 x i8> %T93.envval189, ptr %v24.stack190, align 16, !tbaa !0, !tcg.op !115
; ======== TCG [94] ld_vec v128,e8,[v25],env:0x670 ========
  %T94.envptr191 = getelementptr i8, ptr %env6, i64 1648, !tcg.op !116
  %T94.envval192 = load <16 x i8>, ptr %T94.envptr191, align 16, !tbaa !6, !tcg.op !116
  store <16 x i8> %T94.envval192, ptr %v25.stack193, align 16, !tbaa !0, !tcg.op !116
; ======== TCG [95] ld_vec v128,e8,[v26],env:0x6a0 ========
  %T95.envptr194 = getelementptr i8, ptr %env6, i64 1696, !tcg.op !117
  %T95.envval195 = load <16 x i8>, ptr %T95.envptr194, align 16, !tbaa !6, !tcg.op !117
  store <16 x i8> %T95.envval195, ptr %v26.stack196, align 16, !tbaa !0, !tcg.op !117
; ======== TCG [96] ld_vec v128,e8,[v27],env:0x6b0 ========
  %T96.envptr197 = getelementptr i8, ptr %env6, i64 1712, !tcg.op !118
  %T96.envval198 = load <16 x i8>, ptr %T96.envptr197, align 16, !tbaa !6, !tcg.op !118
  store <16 x i8> %T96.envval198, ptr %v27.stack199, align 16, !tbaa !0, !tcg.op !118
; ======== TCG [97] tail_call_qemuaot __last_arg__ VEC_ARGS: ========
  %T97.loaded_fn200 = inttoptr i64 %nc to ptr, !tcg.op !119
  %T97.rax.stack201 = load i64, ptr %rax.stack60, align 8, !tbaa !0, !tcg.op !119
  %T97.rcx.stack202 = load i64, ptr %rcx.stack2, align 8, !tbaa !0, !tcg.op !119
  %T97.rdx.stack203 = load i64, ptr %rdx.stack65, align 8, !tbaa !0, !tcg.op !119
  %T97.rbx.stack204 = load i64, ptr %rbx.stack68, align 8, !tbaa !0, !tcg.op !119
  %T97.rsp.stack205 = load i64, ptr %rsp.stack71, align 8, !tbaa !0, !tcg.op !119
  %T97.rbp.stack206 = load i64, ptr %rbp.stack74, align 8, !tbaa !0, !tcg.op !119
  %T97.rsi.stack207 = load i64, ptr %rsi.stack77, align 8, !tbaa !0, !tcg.op !119
  %T97.rdi.stack208 = load i64, ptr %rdi.stack80, align 8, !tbaa !0, !tcg.op !119
  %T97.r8.stack209 = load i64, ptr %r8.stack83, align 8, !tbaa !0, !tcg.op !119
  %T97.r9.stack210 = load i64, ptr %r9.stack86, align 8, !tbaa !0, !tcg.op !119
  %T97.r10.stack211 = load i64, ptr %r10.stack89, align 8, !tbaa !0, !tcg.op !119
  %T97.r11.stack212 = load i64, ptr %r11.stack92, align 8, !tbaa !0, !tcg.op !119
  %T97.r12.stack213 = load i64, ptr %r12.stack95, align 8, !tbaa !0, !tcg.op !119
  %T97.r13.stack214 = load i64, ptr %r13.stack98, align 8, !tbaa !0, !tcg.op !119
  %T97.r14.stack215 = load i64, ptr %r14.stack101, align 8, !tbaa !0, !tcg.op !119
  %T97.r15.stack216 = load i64, ptr %r15.stack104, align 8, !tbaa !0, !tcg.op !119
  %T97.cc_src.stack217 = load i64, ptr %cc_src.stack107, align 8, !tbaa !0, !tcg.op !119
  %T97.cc_dst.stack218 = load i64, ptr %cc_dst.stack110, align 8, !tbaa !0, !tcg.op !119
  %T97.cc_op.stack219 = load i32, ptr %cc_op.stack113, align 8, !tbaa !0, !tcg.op !119
  %T97.rip.stack220 = load i64, ptr %rip.stack3, align 8, !tbaa !0, !tcg.op !119
  %T97.v0.stack221 = load <2 x i64>, ptr %v0.stack118, align 16, !tbaa !0, !tcg.op !119
  %T97.v1.stack222 = load <2 x i64>, ptr %v1.stack121, align 16, !tbaa !0, !tcg.op !119
  %T97.v2.stack223 = load <2 x i64>, ptr %v2.stack124, align 16, !tbaa !0, !tcg.op !119
  %T97.v3.stack224 = load <2 x i64>, ptr %v3.stack127, align 16, !tbaa !0, !tcg.op !119
  %T97.v4.stack225 = load <2 x i64>, ptr %v4.stack130, align 16, !tbaa !0, !tcg.op !119
  %T97.v5.stack226 = load <2 x i64>, ptr %v5.stack133, align 16, !tbaa !0, !tcg.op !119
  %T97.v6.stack227 = load <2 x i64>, ptr %v6.stack136, align 16, !tbaa !0, !tcg.op !119
  %T97.v7.stack228 = load <2 x i64>, ptr %v7.stack139, align 16, !tbaa !0, !tcg.op !119
  %T97.v8.stack229 = load <2 x i64>, ptr %v8.stack142, align 16, !tbaa !0, !tcg.op !119
  %T97.v9.stack230 = load <2 x i64>, ptr %v9.stack145, align 16, !tbaa !0, !tcg.op !119
  %T97.v10.stack231 = load <2 x i64>, ptr %v10.stack148, align 16, !tbaa !0, !tcg.op !119
  %T97.v11.stack232 = load <2 x i64>, ptr %v11.stack151, align 16, !tbaa !0, !tcg.op !119
  %T97.v12.stack233 = load <2 x i64>, ptr %v12.stack154, align 16, !tbaa !0, !tcg.op !119
  %T97.v13.stack234 = load <2 x i64>, ptr %v13.stack157, align 16, !tbaa !0, !tcg.op !119
  %T97.v14.stack235 = load <2 x i64>, ptr %v14.stack160, align 16, !tbaa !0, !tcg.op !119
  %T97.v15.stack236 = load <2 x i64>, ptr %v15.stack163, align 16, !tbaa !0, !tcg.op !119
  %T97.v16.stack237 = load <2 x i64>, ptr %v16.stack166, align 16, !tbaa !0, !tcg.op !119
  %T97.v17.stack238 = load <2 x i64>, ptr %v17.stack169, align 16, !tbaa !0, !tcg.op !119
  %T97.v18.stack239 = load <2 x i64>, ptr %v18.stack172, align 16, !tbaa !0, !tcg.op !119
  %T97.v19.stack240 = load <2 x i64>, ptr %v19.stack175, align 16, !tbaa !0, !tcg.op !119
  %T97.v20.stack241 = load <2 x i64>, ptr %v20.stack178, align 16, !tbaa !0, !tcg.op !119
  %T97.v21.stack242 = load <2 x i64>, ptr %v21.stack181, align 16, !tbaa !0, !tcg.op !119
  %T97.v22.stack243 = load <2 x i64>, ptr %v22.stack184, align 16, !tbaa !0, !tcg.op !119
  %T97.v23.stack244 = load <2 x i64>, ptr %v23.stack187, align 16, !tbaa !0, !tcg.op !119
  %T97.v24.stack245 = load <2 x i64>, ptr %v24.stack190, align 16, !tbaa !0, !tcg.op !119
  %T97.v25.stack246 = load <2 x i64>, ptr %v25.stack193, align 16, !tbaa !0, !tcg.op !119
  %T97.v26.stack247 = load <2 x i64>, ptr %v26.stack196, align 16, !tbaa !0, !tcg.op !119
  %T97.v27.stack248 = load <2 x i64>, ptr %v27.stack199, align 16, !tbaa !0, !tcg.op !119
  tail call qemuaot void %T97.loaded_fn200(i64 %T97.rax.stack201, i64 %T97.rcx.stack202, i64 %T97.rdx.stack203, i64 %T97.rbx.stack204, i64 %T97.rsp.stack205, i64 %T97.rbp.stack206, i64 %T97.rsi.stack207, i64 %T97.rdi.stack208, i64 %T97.r8.stack209, i64 %T97.r9.stack210, i64 %T97.r10.stack211, i64 %T97.r11.stack212, i64 %T97.r12.stack213, i64 %T97.r13.stack214, i64 %T97.r14.stack215, i64 %T97.r15.stack216, i64 %T97.cc_src.stack217, i64 %T97.cc_dst.stack218, i32 %T97.cc_op.stack219, i64 %T97.rip.stack220, <2 x i64> %T97.v0.stack221, <2 x i64> %T97.v1.stack222, <2 x i64> %T97.v2.stack223, <2 x i64> %T97.v3.stack224, <2 x i64> %T97.v4.stack225, <2 x i64> %T97.v5.stack226, <2 x i64> %T97.v6.stack227, <2 x i64> %T97.v7.stack228, <2 x i64> %T97.v8.stack229, <2 x i64> %T97.v9.stack230, <2 x i64> %T97.v10.stack231, <2 x i64> %T97.v11.stack232, <2 x i64> %T97.v12.stack233, <2 x i64> %T97.v13.stack234, <2 x i64> %T97.v14.stack235, <2 x i64> %T97.v15.stack236, <2 x i64> %T97.v16.stack237, <2 x i64> %T97.v17.stack238, <2 x i64> %T97.v18.stack239, <2 x i64> %T97.v19.stack240, <2 x i64> %T97.v20.stack241, <2 x i64> %T97.v21.stack242, <2 x i64> %T97.v22.stack243, <2 x i64> %T97.v23.stack244, <2 x i64> %T97.v24.stack245, <2 x i64> %T97.v25.stack246, <2 x i64> %T97.v26.stack247, <2 x i64> %T97.v27.stack248, ptr %cpu), !tcg.op !119
  ret void, !tcg.op !119
}

; Function Attrs: noinline nounwind
define qemuaot void @Fx0_2(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu) #0 section ".text.Fx0_2" {
entry:
  %rcx.stack = alloca i64, align 8
  store i64 %rcx, ptr %rcx.stack, align 8, !tbaa !0
  %rip.stack = alloca i64, align 8
  store i64 %rip, ptr %rip.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca ptr, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] br L1 ========
  br label %bb_L1, !tcg.op !120

bb_L1:                                            ; preds = %entry
; ======== TCG [2] func_addr t2,0xa8d77,0x0 ========
  store ptr @Fxa8d77, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !121
; ======== TCG [3] tail_call_qemuaot t2 VEC_ARGS: ========
  %T3.loaded_fn = load ptr, ptr %tmp2.stack, align 8, !tcg.op !122
  %T3.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !122
  %T3.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !122
  tail call qemuaot void %T3.loaded_fn(i64 %rax, i64 %T3.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T3.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !122
  ret void, !tcg.op !122
}

; Function Attrs: noinline nounwind
define qemuaot void @Fx0_1(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu) #0 section ".text.Fx0_1" {
entry:
  %rcx.stack = alloca i64, align 8
  store i64 %rcx, ptr %rcx.stack, align 8, !tbaa !0
  %rip.stack = alloca i64, align 8
  store i64 %rip, ptr %rip.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp3.stack = alloca ptr, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] br L2 ========
  br label %bb_L2, !tcg.op !123

bb_L2:                                            ; preds = %entry
; ======== TCG [2] func_addr t3,0xa8d7a,0x0 ========
  store ptr @Fxa8d7a, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !124
; ======== TCG [3] tail_call_qemuaot t3 VEC_ARGS: ========
  %T3.loaded_fn = load ptr, ptr %tmp3.stack, align 8, !tcg.op !125
  %T3.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !125
  %T3.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !125
  tail call qemuaot void %T3.loaded_fn(i64 %rax, i64 %T3.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T3.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !125
  ret void, !tcg.op !125
}

; Function Attrs: nounwind
declare qemuaot void @Fxa8d77(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i32, i64, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, ptr align 8 dereferenceable(26480)) #1 section ".text.Fxa8d77"

; Function Attrs: nounwind
declare qemuaot void @Fxa8d7a(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i32, i64, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, ptr align 8 dereferenceable(26480)) #1 section ".text.Fxa8d7a"

declare void @helper_aot_park(i64)

attributes #0 = { noinline nounwind "target-features"="+neon,+crypto,-outline-atomics" }
attributes #1 = { nounwind "target-features"="+neon,+crypto,-outline-atomics" }

!0 = !{!1, !1, i64 0}
!1 = !{!"SpillSlo", !2}
!2 = !{!"Root"}
!3 = !{!"[0] brcond_i64 rcx,0xffffffffffffffff,tsteq,L0"}
!4 = !{!"[1] add_i64 [rip],rip,0x38"}
!5 = !{!"[2] ld8u_i64 [t0],env:0xffffffffffffd427"}
!6 = !{!7, !7, i64 0}
!7 = !{!"CPUState", !2}
!8 = !{!"[3] brcond_i64 t0,0x0,eq,L1"}
!9 = !{!"[8] add_i64 [rip],rip,0x3b"}
!10 = !{!"[9] ld8u_i64 [t1],env:0xffffffffffffd427"}
!11 = !{!"[10] brcond_i64 t1,0x0,eq,L2"}
!12 = !{!"[4] func_addr t4,0x0,0x3"}
!13 = !{!"[5] func_addr t5,0x0,0x2"}
!14 = !{!"[6] tail_call_qemuaot t4,env,t5 VEC_ARGS:"}
!15 = !{!"[15] func_addr t2,0xa8d77,0x0"}
!16 = !{!"[16] tail_call_qemuaot t2 VEC_ARGS:"}
!17 = !{!"[11] func_addr t6,0x0,0x4"}
!18 = !{!"[12] func_addr t7,0x0,0x1"}
!19 = !{!"[13] tail_call_qemuaot t6,env,t7 VEC_ARGS:"}
!20 = !{!"[18] func_addr t3,0xa8d7a,0x0"}
!21 = !{!"[19] tail_call_qemuaot t3 VEC_ARGS:"}
!22 = !{!"[0] st_i64 rax,env"}
!23 = !{!"[1] st_i64 rcx,env:0x8"}
!24 = !{!"[2] st_i64 rdx,env:0x10"}
!25 = !{!"[3] st_i64 rbx,env:0x18"}
!26 = !{!"[4] st_i64 rsp,env:0x20"}
!27 = !{!"[5] st_i64 rbp,env:0x28"}
!28 = !{!"[6] st_i64 rsi,env:0x30"}
!29 = !{!"[7] st_i64 rdi,env:0x38"}
!30 = !{!"[8] st_i64 r8,env:0x40"}
!31 = !{!"[9] st_i64 r9,env:0x48"}
!32 = !{!"[10] st_i64 r10,env:0x50"}
!33 = !{!"[11] st_i64 r11,env:0x58"}
!34 = !{!"[12] st_i64 r12,env:0x60"}
!35 = !{!"[13] st_i64 r13,env:0x68"}
!36 = !{!"[14] st_i64 r14,env:0x70"}
!37 = !{!"[15] st_i64 r15,env:0x78"}
!38 = !{!"[16] st_i64 cc_src,env:0x98"}
!39 = !{!"[17] st_i64 cc_dst,env:0x90"}
!40 = !{!"[18] st_i32 cc_op,env:0xa8"}
!41 = !{!"[19] st_i64 rip,env:0x80"}
!42 = !{!"[20] st_vec v128,e8,v0,env:0x360"}
!43 = !{!"[21] st_vec v128,e8,v1,env:0x370"}
!44 = !{!"[22] st_vec v128,e8,v2,env:0x3a0"}
!45 = !{!"[23] st_vec v128,e8,v3,env:0x3b0"}
!46 = !{!"[24] st_vec v128,e8,v4,env:0x3e0"}
!47 = !{!"[25] st_vec v128,e8,v5,env:0x3f0"}
!48 = !{!"[26] st_vec v128,e8,v6,env:0x420"}
!49 = !{!"[27] st_vec v128,e8,v7,env:0x430"}
!50 = !{!"[28] st_vec v128,e8,v8,env:0x460"}
!51 = !{!"[29] st_vec v128,e8,v9,env:0x470"}
!52 = !{!"[30] st_vec v128,e8,v10,env:0x4a0"}
!53 = !{!"[31] st_vec v128,e8,v11,env:0x4b0"}
!54 = !{!"[32] st_vec v128,e8,v12,env:0x4e0"}
!55 = !{!"[33] st_vec v128,e8,v13,env:0x4f0"}
!56 = !{!"[34] st_vec v128,e8,v14,env:0x520"}
!57 = !{!"[35] st_vec v128,e8,v15,env:0x530"}
!58 = !{!"[36] st_vec v128,e8,v16,env:0x560"}
!59 = !{!"[37] st_vec v128,e8,v17,env:0x570"}
!60 = !{!"[38] st_vec v128,e8,v18,env:0x5a0"}
!61 = !{!"[39] st_vec v128,e8,v19,env:0x5b0"}
!62 = !{!"[40] st_vec v128,e8,v20,env:0x5e0"}
!63 = !{!"[41] st_vec v128,e8,v21,env:0x5f0"}
!64 = !{!"[42] st_vec v128,e8,v22,env:0x620"}
!65 = !{!"[43] st_vec v128,e8,v23,env:0x630"}
!66 = !{!"[44] st_vec v128,e8,v24,env:0x660"}
!67 = !{!"[45] st_vec v128,e8,v25,env:0x670"}
!68 = !{!"[46] st_vec v128,e8,v26,env:0x6a0"}
!69 = !{!"[47] st_vec v128,e8,v27,env:0x6b0"}
!70 = !{!"[48] call_default helper_aot_park,arg0"}
!71 = !{!"[49] ld_i64 [rax],env"}
!72 = !{!"[50] ld_i64 [rcx],env:0x8"}
!73 = !{!"[51] ld_i64 [rdx],env:0x10"}
!74 = !{!"[52] ld_i64 [rbx],env:0x18"}
!75 = !{!"[53] ld_i64 [rsp],env:0x20"}
!76 = !{!"[54] ld_i64 [rbp],env:0x28"}
!77 = !{!"[55] ld_i64 [rsi],env:0x30"}
!78 = !{!"[56] ld_i64 [rdi],env:0x38"}
!79 = !{!"[57] ld_i64 [r8],env:0x40"}
!80 = !{!"[58] ld_i64 [r9],env:0x48"}
!81 = !{!"[59] ld_i64 [r10],env:0x50"}
!82 = !{!"[60] ld_i64 [r11],env:0x58"}
!83 = !{!"[61] ld_i64 [r12],env:0x60"}
!84 = !{!"[62] ld_i64 [r13],env:0x68"}
!85 = !{!"[63] ld_i64 [r14],env:0x70"}
!86 = !{!"[64] ld_i64 [r15],env:0x78"}
!87 = !{!"[65] ld_i64 [cc_src],env:0x98"}
!88 = !{!"[66] ld_i64 [cc_dst],env:0x90"}
!89 = !{!"[67] ld_i32 [cc_op],env:0xa8"}
!90 = !{!"[68] ld_i64 [rip],env:0x80"}
!91 = !{!"[69] ld_vec v128,e8,[v0],env:0x360"}
!92 = !{!"[70] ld_vec v128,e8,[v1],env:0x370"}
!93 = !{!"[71] ld_vec v128,e8,[v2],env:0x3a0"}
!94 = !{!"[72] ld_vec v128,e8,[v3],env:0x3b0"}
!95 = !{!"[73] ld_vec v128,e8,[v4],env:0x3e0"}
!96 = !{!"[74] ld_vec v128,e8,[v5],env:0x3f0"}
!97 = !{!"[75] ld_vec v128,e8,[v6],env:0x420"}
!98 = !{!"[76] ld_vec v128,e8,[v7],env:0x430"}
!99 = !{!"[77] ld_vec v128,e8,[v8],env:0x460"}
!100 = !{!"[78] ld_vec v128,e8,[v9],env:0x470"}
!101 = !{!"[79] ld_vec v128,e8,[v10],env:0x4a0"}
!102 = !{!"[80] ld_vec v128,e8,[v11],env:0x4b0"}
!103 = !{!"[81] ld_vec v128,e8,[v12],env:0x4e0"}
!104 = !{!"[82] ld_vec v128,e8,[v13],env:0x4f0"}
!105 = !{!"[83] ld_vec v128,e8,[v14],env:0x520"}
!106 = !{!"[84] ld_vec v128,e8,[v15],env:0x530"}
!107 = !{!"[85] ld_vec v128,e8,[v16],env:0x560"}
!108 = !{!"[86] ld_vec v128,e8,[v17],env:0x570"}
!109 = !{!"[87] ld_vec v128,e8,[v18],env:0x5a0"}
!110 = !{!"[88] ld_vec v128,e8,[v19],env:0x5b0"}
!111 = !{!"[89] ld_vec v128,e8,[v20],env:0x5e0"}
!112 = !{!"[90] ld_vec v128,e8,[v21],env:0x5f0"}
!113 = !{!"[91] ld_vec v128,e8,[v22],env:0x620"}
!114 = !{!"[92] ld_vec v128,e8,[v23],env:0x630"}
!115 = !{!"[93] ld_vec v128,e8,[v24],env:0x660"}
!116 = !{!"[94] ld_vec v128,e8,[v25],env:0x670"}
!117 = !{!"[95] ld_vec v128,e8,[v26],env:0x6a0"}
!118 = !{!"[96] ld_vec v128,e8,[v27],env:0x6b0"}
!119 = !{!"[97] tail_call_qemuaot __last_arg__ VEC_ARGS:"}
!120 = !{!"[0] br L1"}
!121 = !{!"[2] func_addr t2,0xa8d77,0x0"}
!122 = !{!"[3] tail_call_qemuaot t2 VEC_ARGS:"}
!123 = !{!"[0] br L2"}
!124 = !{!"[2] func_addr t3,0xa8d7a,0x0"}
!125 = !{!"[3] tail_call_qemuaot t3 VEC_ARGS:"}
