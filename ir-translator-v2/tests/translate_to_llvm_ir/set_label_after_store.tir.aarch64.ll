; ModuleID = 'qemuaot'
source_filename = "qemuaot"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: noinline nounwind
define qemuaot void @Fx0(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu) #0 section ".text.Fx0" {
entry:
  %rax.stack = alloca i64, align 8
  store i64 %rax, ptr %rax.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] mov_i64 [t0],0x0 ========
  store i64 0, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !3
; ======== TCG [1] mov_i64 [t1],rax ========
  %T1.rax = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !4
  store i64 %T1.rax, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !4
; ======== TCG [2] qemu_st_i64 t0,t1,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T2.tmp1 = load i64, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !5
  %T2.tmp1.ptr = inttoptr i64 %T2.tmp1 to ptr, !tcg.op !5
  %T2.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !5
  %T2.tmp1.align_check = and i64 %T2.tmp1, 7, !tcg.op !5
  %T2.addr_al = icmp eq i64 %T2.tmp1.align_check, 0, !tcg.op !5
  br i1 %T2.addr_al, label %T2.al, label %T2.unal, !tcg.op !5

T2.al:                                            ; preds = %entry
  store atomic i64 %T2.tmp0, ptr %T2.tmp1.ptr monotonic, align 8, !tbaa !6, !tcg.op !5
  br label %T2.merge, !tcg.op !5

T2.unal:                                          ; preds = %entry
  store i64 %T2.tmp0, ptr %T2.tmp1.ptr, align 1, !tbaa !6, !tcg.op !5
  br label %T2.merge, !tcg.op !5

T2.merge:                                         ; preds = %T2.unal, %T2.al
; ======== TCG [3] br L0 ========
  br label %bb_L0, !tcg.op !8

bb_L0:                                            ; preds = %T2.merge
}

attributes #0 = { noinline nounwind "target-features"="+neon,+crypto,-outline-atomics" }

!0 = !{!1, !1, i64 0}
!1 = !{!"SpillSlo", !2}
!2 = !{!"Root"}
!3 = !{!"[0] mov_i64 [t0],0x0"}
!4 = !{!"[1] mov_i64 [t1],rax"}
!5 = !{!"[2] qemu_st_i64 t0,t1,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2"}
!6 = !{!7, !7, i64 0}
!7 = !{!"GuestMem", !2}
!8 = !{!"[3] br L0"}
