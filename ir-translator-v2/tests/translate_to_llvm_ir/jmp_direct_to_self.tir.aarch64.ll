; ModuleID = 'qemuaot'
source_filename = "qemuaot"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: noinline nounwind
define qemuaot void @Fx379(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu) #0 section ".text.Fx379" {
entry:
  %rax.stack = alloca i64, align 8
  store i64 %rax, ptr %rax.stack, align 8, !tbaa !0
  %rcx.stack = alloca i64, align 8
  store i64 %rcx, ptr %rcx.stack, align 8, !tbaa !0
  %rdi.stack = alloca i64, align 8
  store i64 %rdi, ptr %rdi.stack, align 8, !tbaa !0
  %rip.stack = alloca i64, align 8
  store i64 %rip, ptr %rip.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca i64, align 8
  %tmp3.stack = alloca i64, align 8
  %tmp4.stack = alloca i64, align 8
  %tmp5.stack = alloca ptr, align 8
  %tmp6.stack = alloca ptr, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [1] mov_i64 [t0],rax ========
  %T1.rax = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !3
  store i64 %T1.rax, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !3
; ======== TCG [2] ld32s_i64 [t1],env:0xac ========
  %T2.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !4
  %T2.envval = load i32, ptr %T2.envptr, align 4, !tbaa !5, !tcg.op !4
  %T2.out = sext i32 %T2.envval to i64, !tcg.op !4
  store i64 %T2.out, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !4
; ======== TCG [3] shl_i64 [t1],t1,0x2 ========
  %T3.tmp1 = load i64, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !7
  %T3.out = shl i64 %T3.tmp1, 2, !tcg.op !7
  store i64 %T3.out, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !7
; ======== TCG [4] brcond_i64 rcx,0xffffffffffffffff,tsteq,L2 ========
  %T4.rcx = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !8
  %T4.and_a_b = and i64 %T4.rcx, -1, !tcg.op !8
  %T4.bool = icmp eq i64 %T4.and_a_b, 0, !tcg.op !8
  br i1 %T4.bool, label %bb_L2, label %bb_false, !tcg.op !8

bb_false:                                         ; preds = %entry
; ======== TCG [5] add_i64 [t2],rcx,0xffffffffffffffff ========
  %T5.rcx = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !9
  %T5.out = add i64 %T5.rcx, -1, !tcg.op !9
  store i64 %T5.out, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !9
; ======== TCG [6] brcond_i64 t2,0xffffffffffffffff,tsteq,L0 ========
  %T6.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !10
  %T6.and_a_b = and i64 %T6.tmp2, -1, !tcg.op !10
  %T6.bool = icmp eq i64 %T6.and_a_b, 0, !tcg.op !10
  br i1 %T6.bool, label %bb_L0, label %bb_false1, !tcg.op !10

bb_L2:                                            ; preds = %T26.merge, %entry
; ======== TCG [21] add_i64 [rip],rip,0x2 ========
  %T21.rip = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !11
  %T21.out = add i64 %T21.rip, 2, !tcg.op !11
  store i64 %T21.out, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !11
; ======== TCG [22] func_addr t6,0x37b,0x0 ========
  store ptr @Fx37b, ptr %tmp6.stack, align 8, !tbaa !0, !tcg.op !12
; ======== TCG [23] tail_call_qemuaot t6 VEC_ARGS: ========
  %T23.loaded_fn = load ptr, ptr %tmp6.stack, align 8, !tcg.op !13
  %T23.rax.stack = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !13
  %T23.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !13
  %T23.rdi.stack = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !13
  %T23.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !13
  tail call qemuaot void %T23.loaded_fn(i64 %T23.rax.stack, i64 %T23.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %T23.rdi.stack, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T23.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !13
  ret void, !tcg.op !13

bb_false1:                                        ; preds = %bb_false
; ======== TCG [7] set_label L1 ========
  br label %bb_L1, !tcg.op !14

bb_L0:                                            ; preds = %bb_false2, %bb_false
; ======== TCG [25] mov_i64 [t3],rdi ========
  %T25.rdi = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !15
  store i64 %T25.rdi, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !15
; ======== TCG [26] qemu_st_i64 t0,t3,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2 ========
  %T26.tmp3 = load i64, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !16
  %T26.tmp3.ptr = inttoptr i64 %T26.tmp3 to ptr, !tcg.op !16
  %T26.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !16
  %T26.tmp0.trunc = trunc i64 %T26.tmp0 to i32, !tcg.op !16
  %T26.tmp3.align_check = and i64 %T26.tmp3, 3, !tcg.op !16
  %T26.addr_al = icmp eq i64 %T26.tmp3.align_check, 0, !tcg.op !16
  br i1 %T26.addr_al, label %T26.al, label %T26.unal, !tcg.op !16

bb_L1:                                            ; preds = %T9.merge, %bb_false1
; ======== TCG [8] mov_i64 [t3],rdi ========
  %T8.rdi = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !17
  store i64 %T8.rdi, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !17
; ======== TCG [9] qemu_st_i64 t0,t3,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2 ========
  %T9.tmp3 = load i64, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !18
  %T9.tmp3.ptr = inttoptr i64 %T9.tmp3 to ptr, !tcg.op !18
  %T9.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !18
  %T9.tmp0.trunc = trunc i64 %T9.tmp0 to i32, !tcg.op !18
  %T9.tmp3.align_check = and i64 %T9.tmp3, 3, !tcg.op !18
  %T9.addr_al = icmp eq i64 %T9.tmp3.align_check, 0, !tcg.op !18
  br i1 %T9.addr_al, label %T9.al, label %T9.unal, !tcg.op !18

T9.al:                                            ; preds = %bb_L1
  store atomic i32 %T9.tmp0.trunc, ptr %T9.tmp3.ptr monotonic, align 4, !tbaa !19, !tcg.op !18
  br label %T9.merge, !tcg.op !18

T9.unal:                                          ; preds = %bb_L1
  store i32 %T9.tmp0.trunc, ptr %T9.tmp3.ptr, align 1, !tbaa !19, !tcg.op !18
  br label %T9.merge, !tcg.op !18

T9.merge:                                         ; preds = %T9.unal, %T9.al
; ======== TCG [10] add_i64 [rdi],rdi,t1 ========
  %T10.rdi = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !21
  %T10.tmp1 = load i64, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !21
  %T10.out = add i64 %T10.rdi, %T10.tmp1, !tcg.op !21
  store i64 %T10.out, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !21
; ======== TCG [11] mov_i64 [rcx],t2 ========
  %T11.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !22
  store i64 %T11.tmp2, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !22
; ======== TCG [12] add_i64 [t2],t2,0xffffffffffffffff ========
  %T12.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !23
  %T12.out = add i64 %T12.tmp2, -1, !tcg.op !23
  store i64 %T12.out, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !23
; ======== TCG [13] brcond_i64 t2,0xffff,tstne,L1 ========
  %T13.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !24
  %T13.and_a_b = and i64 %T13.tmp2, 65535, !tcg.op !24
  %T13.bool = icmp ne i64 %T13.and_a_b, 0, !tcg.op !24
  br i1 %T13.bool, label %bb_L1, label %bb_false2, !tcg.op !24

bb_false2:                                        ; preds = %T9.merge
; ======== TCG [14] brcond_i64 t2,0xffffffffffffffff,tsteq,L0 ========
  %T14.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !25
  %T14.and_a_b = and i64 %T14.tmp2, -1, !tcg.op !25
  %T14.bool = icmp eq i64 %T14.and_a_b, 0, !tcg.op !25
  br i1 %T14.bool, label %bb_L0, label %bb_false3, !tcg.op !25

bb_false3:                                        ; preds = %bb_false2
; ======== TCG [15] ld_i64 [t4],env:0x88 ========
  %T15.envptr = getelementptr i8, ptr %env, i64 136, !tcg.op !26
  %T15.envval = load i64, ptr %T15.envptr, align 8, !tbaa !5, !tcg.op !26
  store i64 %T15.envval, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !26
; ======== TCG [16] or_i64 [t4],t4,0x10000 ========
  %T16.tmp4 = load i64, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !27
  %T16.out = or i64 %T16.tmp4, 65536, !tcg.op !27
  store i64 %T16.out, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !27
; ======== TCG [17] st_i64 t4,env:0x88 ========
  %T17.tmp4 = load i64, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !28
  %T17.envptr = getelementptr i8, ptr %env, i64 136, !tcg.op !28
  store i64 %T17.tmp4, ptr %T17.envptr, align 8, !tbaa !5, !tcg.op !28
; ======== TCG [18] func_addr t5,0x379,0x0 ========
  store ptr @Fx379, ptr %tmp5.stack, align 8, !tbaa !0, !tcg.op !29
; ======== TCG [19] tail_call_qemuaot t5 VEC_ARGS: ========
  %T19.loaded_fn = load ptr, ptr %tmp5.stack, align 8, !tcg.op !30
  %T19.rax.stack = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !30
  %T19.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !30
  %T19.rdi.stack = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !30
  %T19.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !30
  tail call qemuaot void %T19.loaded_fn(i64 %T19.rax.stack, i64 %T19.rcx.stack, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %T19.rdi.stack, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T19.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !30
  ret void, !tcg.op !30

T26.al:                                           ; preds = %bb_L0
; ======== TCG [26] qemu_st_i64 t0,t3,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2 ========
  store atomic i32 %T26.tmp0.trunc, ptr %T26.tmp3.ptr monotonic, align 4, !tbaa !19, !tcg.op !16
  br label %T26.merge, !tcg.op !16

T26.unal:                                         ; preds = %bb_L0
  store i32 %T26.tmp0.trunc, ptr %T26.tmp3.ptr, align 1, !tbaa !19, !tcg.op !16
  br label %T26.merge, !tcg.op !16

T26.merge:                                        ; preds = %T26.unal, %T26.al
; ======== TCG [27] add_i64 [rdi],rdi,t1 ========
  %T27.rdi = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !31
  %T27.tmp1 = load i64, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !31
  %T27.out = add i64 %T27.rdi, %T27.tmp1, !tcg.op !31
  store i64 %T27.out, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !31
; ======== TCG [28] mov_i64 [rcx],t2 ========
  %T28.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !32
  store i64 %T28.tmp2, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !32
; ======== TCG [29] br L2 ========
  br label %bb_L2, !tcg.op !33
}

; Function Attrs: nounwind
declare qemuaot void @Fx37b(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i32, i64, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, ptr align 8 dereferenceable(26480)) #1 section ".text.Fx37b"

attributes #0 = { noinline nounwind "target-features"="+neon,+crypto,-outline-atomics" }
attributes #1 = { nounwind "target-features"="+neon,+crypto,-outline-atomics" }

!0 = !{!1, !1, i64 0}
!1 = !{!"SpillSlo", !2}
!2 = !{!"Root"}
!3 = !{!"[1] mov_i64 [t0],rax"}
!4 = !{!"[2] ld32s_i64 [t1],env:0xac"}
!5 = !{!6, !6, i64 0}
!6 = !{!"CPUState", !2}
!7 = !{!"[3] shl_i64 [t1],t1,0x2"}
!8 = !{!"[4] brcond_i64 rcx,0xffffffffffffffff,tsteq,L2"}
!9 = !{!"[5] add_i64 [t2],rcx,0xffffffffffffffff"}
!10 = !{!"[6] brcond_i64 t2,0xffffffffffffffff,tsteq,L0"}
!11 = !{!"[21] add_i64 [rip],rip,0x2"}
!12 = !{!"[22] func_addr t6,0x37b,0x0"}
!13 = !{!"[23] tail_call_qemuaot t6 VEC_ARGS:"}
!14 = !{!"[7] set_label L1"}
!15 = !{!"[25] mov_i64 [t3],rdi"}
!16 = !{!"[26] qemu_st_i64 t0,t3,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2"}
!17 = !{!"[8] mov_i64 [t3],rdi"}
!18 = !{!"[9] qemu_st_i64 t0,t3,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2"}
!19 = !{!20, !20, i64 0}
!20 = !{!"GuestMem", !2}
!21 = !{!"[10] add_i64 [rdi],rdi,t1"}
!22 = !{!"[11] mov_i64 [rcx],t2"}
!23 = !{!"[12] add_i64 [t2],t2,0xffffffffffffffff"}
!24 = !{!"[13] brcond_i64 t2,0xffff,tstne,L1"}
!25 = !{!"[14] brcond_i64 t2,0xffffffffffffffff,tsteq,L0"}
!26 = !{!"[15] ld_i64 [t4],env:0x88"}
!27 = !{!"[16] or_i64 [t4],t4,0x10000"}
!28 = !{!"[17] st_i64 t4,env:0x88"}
!29 = !{!"[18] func_addr t5,0x379,0x0"}
!30 = !{!"[19] tail_call_qemuaot t5 VEC_ARGS:"}
!31 = !{!"[27] add_i64 [rdi],rdi,t1"}
!32 = !{!"[28] mov_i64 [rcx],t2"}
!33 = !{!"[29] br L2"}
