; ModuleID = 'qemuaot'
source_filename = "qemuaot"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: noinline nounwind
define qemuaot void @Fx0(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu) #0 section ".text.Fx0" {
entry:
  %v1.stack = alloca <2 x i64>, align 16
  store <2 x i64> %ymm0_h, ptr %v1.stack, align 16, !tbaa !0
  %v19.stack = alloca <2 x i64>, align 16
  store <2 x i64> %ymm9_h, ptr %v19.stack, align 16, !tbaa !0
  %rcx.stack = alloca i64, align 8
  store i64 %rcx, ptr %rcx.stack, align 8, !tbaa !0
  %rax.stack = alloca i64, align 8
  store i64 %rax, ptr %rax.stack, align 8, !tbaa !0
  %rsp.stack = alloca i64, align 8
  store i64 %rsp, ptr %rsp.stack, align 8, !tbaa !0
  %v0.stack = alloca <2 x i64>, align 16
  store <2 x i64> %xmm0, ptr %v0.stack, align 16, !tbaa !0
  %v4.stack = alloca <2 x i64>, align 16
  store <2 x i64> %xmm2, ptr %v4.stack, align 16, !tbaa !0
  %v18.stack = alloca <2 x i64>, align 16
  store <2 x i64> %xmm9, ptr %v18.stack, align 16, !tbaa !0
  %v26.stack = alloca <2 x i64>, align 16
  store <2 x i64> %xmm13, ptr %v26.stack, align 16, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca i64, align 8
  %tmp3.stack = alloca <2 x i64>, align 16
  %tmp4.stack = alloca i32, align 8
  %tmp5.stack = alloca i64, align 8
  %tmp6.stack = alloca i64, align 8
  %tmp7.stack = alloca i64, align 8
  %tmp8.stack = alloca i64, align 8
  %tmp9.stack = alloca i32, align 8
  %tmp10.stack = alloca i64, align 8
  %tmp11.stack = alloca i64, align 8
  %tmp12.stack = alloca <2 x i64>, align 16
  %tmp13.stack = alloca <2 x i64>, align 16
  %tmp14.stack = alloca <2 x i64>, align 16
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] ld8u_i32 [t0],env:0xab ========
  %T0.envptr = getelementptr i8, ptr %env, i64 171, !tcg.op !3
  %T0.envval = load i8, ptr %T0.envptr, align 1, !tbaa !4, !tcg.op !3
  %T0.out = zext i8 %T0.envval to i32, !tcg.op !3
  store i32 %T0.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !3
; ======== TCG [1] ld8u_i64 [t0],env:0xac ========
  %T1.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !6
  %T1.envval = load i8, ptr %T1.envptr, align 4, !tbaa !4, !tcg.op !6
  %T1.out = zext i8 %T1.envval to i64, !tcg.op !6
  store i64 %T1.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !6
; ======== TCG [2] ld16u_i32 [t0],env:0xab ========
  %T2.envptr = getelementptr i8, ptr %env, i64 171, !tcg.op !7
  %T2.envval = load i16, ptr %T2.envptr, align 1, !tbaa !4, !tcg.op !7
  %T2.out = zext i16 %T2.envval to i32, !tcg.op !7
  store i32 %T2.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !7
; ======== TCG [3] ld16u_i64 [t0],env:0xac ========
  %T3.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !8
  %T3.envval = load i16, ptr %T3.envptr, align 4, !tbaa !4, !tcg.op !8
  %T3.out = zext i16 %T3.envval to i64, !tcg.op !8
  store i64 %T3.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !8
; ======== TCG [4] ld32u_i64 [t0],env:0xac ========
  %T4.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !9
  %T4.envval = load i32, ptr %T4.envptr, align 4, !tbaa !4, !tcg.op !9
  %T4.out = zext i32 %T4.envval to i64, !tcg.op !9
  store i64 %T4.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !9
; ======== TCG [5] ld8s_i32 [t0],env:0xab ========
  %T5.envptr = getelementptr i8, ptr %env, i64 171, !tcg.op !10
  %T5.envval = load i8, ptr %T5.envptr, align 1, !tbaa !4, !tcg.op !10
  %T5.out = sext i8 %T5.envval to i32, !tcg.op !10
  store i32 %T5.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !10
; ======== TCG [6] ld8s_i64 [t0],env:0xac ========
  %T6.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !11
  %T6.envval = load i8, ptr %T6.envptr, align 4, !tbaa !4, !tcg.op !11
  %T6.out = sext i8 %T6.envval to i64, !tcg.op !11
  store i64 %T6.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !11
; ======== TCG [7] ld16s_i32 [t0],env:0xac ========
  %T7.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !12
  %T7.envval = load i16, ptr %T7.envptr, align 4, !tbaa !4, !tcg.op !12
  %T7.out = sext i16 %T7.envval to i32, !tcg.op !12
  store i32 %T7.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !12
; ======== TCG [8] ld16s_i64 [t0],env:0xac ========
  %T8.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !13
  %T8.envval = load i16, ptr %T8.envptr, align 4, !tbaa !4, !tcg.op !13
  %T8.out = sext i16 %T8.envval to i64, !tcg.op !13
  store i64 %T8.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !13
; ======== TCG [9] ld32s_i64 [t0],env:0xac ========
  %T9.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !14
  %T9.envval = load i32, ptr %T9.envptr, align 4, !tbaa !4, !tcg.op !14
  %T9.out = sext i32 %T9.envval to i64, !tcg.op !14
  store i64 %T9.out, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !14
; ======== TCG [10] ld32s_i64 [t2],v18,0x4 ========
  %T10.v18 = load <4 x i32>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !15
  %T10.v18.ee = extractelement <4 x i32> %T10.v18, i64 1, !tcg.op !15
  %T10.out = sext i32 %T10.v18.ee to i64, !tcg.op !15
  store i64 %T10.out, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !15
; ======== TCG [11] ld_vec v128,e8,[t3],env:0xb60 ========
  %T11.envptr = getelementptr i8, ptr %env, i64 2912, !tcg.op !16
  %T11.envval = load <16 x i8>, ptr %T11.envptr, align 16, !tbaa !4, !tcg.op !16
  store <16 x i8> %T11.envval, ptr %tmp3.stack, align 16, !tbaa !0, !tcg.op !16
; ======== TCG [12] ld_i32 [t4],env:0xd0 ========
  %T12.envptr = getelementptr i8, ptr %env, i64 208, !tcg.op !17
  %T12.envval = load i32, ptr %T12.envptr, align 16, !tbaa !4, !tcg.op !17
  store i32 %T12.envval, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !17
; ======== TCG [13] ld_i64 [t5],env:0x88 ========
  %T13.envptr = getelementptr i8, ptr %env, i64 136, !tcg.op !18
  %T13.envval = load i64, ptr %T13.envptr, align 8, !tbaa !4, !tcg.op !18
  store i64 %T13.envval, ptr %tmp5.stack, align 8, !tbaa !0, !tcg.op !18
; ======== TCG [14] ld_i64 [t6],v4 ========
  %T14.v4 = load i64, ptr %v4.stack, align 16, !tbaa !0, !tcg.op !19
  store i64 %T14.v4, ptr %tmp6.stack, align 8, !tbaa !0, !tcg.op !19
; ======== TCG [15] ld_i64 [t6],v4:o4 ========
  %T15.v4 = load <2 x i64>, ptr %v4.stack, align 16, !tbaa !0, !tcg.op !20
  %T15.envptr = getelementptr i8, ptr %env, i64 992, !tcg.op !20
  store <2 x i64> %T15.v4, ptr %T15.envptr, align 16, !tbaa !4, !tcg.op !20
  %T15.envptr1 = getelementptr i8, ptr %env, i64 996, !tcg.op !20
  %T15.envval = load i64, ptr %T15.envptr1, align 4, !tbaa !4, !tcg.op !20
  store i64 %T15.envval, ptr %tmp6.stack, align 8, !tbaa !0, !tcg.op !20
; ======== TCG [16] ld_i64 [t6],v4:o8 ========
  %T16.v4 = load <2 x i64>, ptr %v4.stack, align 16, !tbaa !0, !tcg.op !21
  %T16.v4.ee = extractelement <2 x i64> %T16.v4, i64 1, !tcg.op !21
  store i64 %T16.v4.ee, ptr %tmp6.stack, align 8, !tbaa !0, !tcg.op !21
; ======== TCG [17] add_i64 [t7],rsp,0x0 ========
  %T17.rsp = load i64, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !22
  %T17.out = add i64 %T17.rsp, 0, !tcg.op !22
  store i64 %T17.out, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !22
; ======== TCG [18] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2 ========
  %T18.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !23
  %T18.tmp7.ptr = inttoptr i64 %T18.tmp7 to ptr, !tcg.op !23
  %T18.ld = load atomic i8, ptr %T18.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !23
  %T18.ld.zext = zext i8 %T18.ld to i64, !tcg.op !23
  store i64 %T18.ld.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !23
; ======== TCG [19] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:INVALID_ALIGNMENT:ZERO:SRC1B,0x2 ========
  %T19.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.tmp7.ptr = inttoptr i64 %T19.tmp7 to ptr, !tcg.op !26
  %T19.ld = load atomic i8, ptr %T19.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !26
  %T19.ld.zext = zext i8 %T19.ld to i64, !tcg.op !26
  store i64 %T19.ld.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !26
; ======== TCG [20] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2 ========
  %T20.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !27
  %T20.tmp7.ptr = inttoptr i64 %T20.tmp7 to ptr, !tcg.op !27
  %T20.ld = load atomic i8, ptr %T20.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !27
  %T20.ld.sext = sext i8 %T20.ld to i64, !tcg.op !27
  store i64 %T20.ld.sext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !27
; ======== TCG [21] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2 ========
  %T21.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !28
  %T21.tmp7.ptr = inttoptr i64 %T21.tmp7 to ptr, !tcg.op !28
  %T21.tmp7.align_check = and i64 %T21.tmp7, 1, !tcg.op !28
  %T21.addr_al = icmp eq i64 %T21.tmp7.align_check, 0, !tcg.op !28
  br i1 %T21.addr_al, label %T21.al, label %T21.unal, !tcg.op !28

T21.al:                                           ; preds = %entry
  %T21.ld = load atomic i16, ptr %T21.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !28
  br label %T21.merge, !tcg.op !28

T21.unal:                                         ; preds = %entry
  %T21.ld2 = load i16, ptr %T21.tmp7.ptr, align 1, !tbaa !24, !tcg.op !28
  br label %T21.merge, !tcg.op !28

T21.merge:                                        ; preds = %T21.unal, %T21.al
  %T21.phi = phi i16 [ %T21.ld, %T21.al ], [ %T21.ld2, %T21.unal ], !tcg.op !28
  %T21.phi.zext = zext i16 %T21.phi to i64, !tcg.op !28
  store i64 %T21.phi.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !28
; ======== TCG [22] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2 ========
  %T22.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !29
  %T22.tmp7.ptr = inttoptr i64 %T22.tmp7 to ptr, !tcg.op !29
  %T22.tmp7.align_check = and i64 %T22.tmp7, 1, !tcg.op !29
  %T22.addr_al = icmp eq i64 %T22.tmp7.align_check, 0, !tcg.op !29
  br i1 %T22.addr_al, label %T22.al, label %T22.unal, !tcg.op !29

T22.al:                                           ; preds = %T21.merge
  %T22.ld = load atomic i16, ptr %T22.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !29
  br label %T22.merge, !tcg.op !29

T22.unal:                                         ; preds = %T21.merge
  %T22.ld3 = load i16, ptr %T22.tmp7.ptr, align 1, !tbaa !24, !tcg.op !29
  br label %T22.merge, !tcg.op !29

T22.merge:                                        ; preds = %T22.unal, %T22.al
  %T22.phi = phi i16 [ %T22.ld, %T22.al ], [ %T22.ld3, %T22.unal ], !tcg.op !29
  %T22.phi.sext = sext i16 %T22.phi to i64, !tcg.op !29
  store i64 %T22.phi.sext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !29
; ======== TCG [23] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2 ========
  %T23.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !30
  %T23.tmp7.ptr = inttoptr i64 %T23.tmp7 to ptr, !tcg.op !30
  %T23.tmp7.align_check = and i64 %T23.tmp7, 3, !tcg.op !30
  %T23.addr_al = icmp eq i64 %T23.tmp7.align_check, 0, !tcg.op !30
  br i1 %T23.addr_al, label %T23.al, label %T23.unal, !tcg.op !30

T23.al:                                           ; preds = %T22.merge
  %T23.ld = load atomic i32, ptr %T23.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !30
  br label %T23.merge, !tcg.op !30

T23.unal:                                         ; preds = %T22.merge
  %T23.ld4 = load i32, ptr %T23.tmp7.ptr, align 1, !tbaa !24, !tcg.op !30
  br label %T23.merge, !tcg.op !30

T23.merge:                                        ; preds = %T23.unal, %T23.al
  %T23.phi = phi i32 [ %T23.ld, %T23.al ], [ %T23.ld4, %T23.unal ], !tcg.op !30
  %T23.phi.zext = zext i32 %T23.phi to i64, !tcg.op !30
  store i64 %T23.phi.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !30
; ======== TCG [24] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2 ========
  %T24.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !31
  %T24.tmp7.ptr = inttoptr i64 %T24.tmp7 to ptr, !tcg.op !31
  %T24.tmp7.align_check = and i64 %T24.tmp7, 3, !tcg.op !31
  %T24.addr_al = icmp eq i64 %T24.tmp7.align_check, 0, !tcg.op !31
  br i1 %T24.addr_al, label %T24.al, label %T24.unal, !tcg.op !31

T24.al:                                           ; preds = %T23.merge
  %T24.ld = load atomic i32, ptr %T24.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !31
  br label %T24.merge, !tcg.op !31

T24.unal:                                         ; preds = %T23.merge
  %T24.ld5 = load i32, ptr %T24.tmp7.ptr, align 1, !tbaa !24, !tcg.op !31
  br label %T24.merge, !tcg.op !31

T24.merge:                                        ; preds = %T24.unal, %T24.al
  %T24.phi = phi i32 [ %T24.ld, %T24.al ], [ %T24.ld5, %T24.unal ], !tcg.op !31
  %T24.phi.sext = sext i32 %T24.phi to i64, !tcg.op !31
  store i64 %T24.phi.sext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !31
; ======== TCG [25] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T25.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !32
  %T25.tmp7.ptr = inttoptr i64 %T25.tmp7 to ptr, !tcg.op !32
  %T25.tmp7.align_check = and i64 %T25.tmp7, 7, !tcg.op !32
  %T25.addr_al = icmp eq i64 %T25.tmp7.align_check, 0, !tcg.op !32
  br i1 %T25.addr_al, label %T25.al, label %T25.unal, !tcg.op !32

T25.al:                                           ; preds = %T24.merge
  %T25.ld = load atomic i64, ptr %T25.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !32
  br label %T25.merge, !tcg.op !32

T25.unal:                                         ; preds = %T24.merge
  %T25.ld6 = load i64, ptr %T25.tmp7.ptr, align 1, !tbaa !24, !tcg.op !32
  br label %T25.merge, !tcg.op !32

T25.merge:                                        ; preds = %T25.unal, %T25.al
  %T25.phi = phi i64 [ %T25.ld, %T25.al ], [ %T25.ld6, %T25.unal ], !tcg.op !32
  store i64 %T25.phi, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !32
; ======== TCG [26] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC1B,0x2 ========
  %T26.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !33
  %T26.tmp7.ptr = inttoptr i64 %T26.tmp7 to ptr, !tcg.op !33
  %T26.ld = load atomic i8, ptr %T26.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !33
  %T26.ld.zext = zext i8 %T26.ld to i64, !tcg.op !33
  store i64 %T26.ld.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !33
; ======== TCG [27] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC1B,0x2 ========
  %T27.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !34
  %T27.tmp7.ptr = inttoptr i64 %T27.tmp7 to ptr, !tcg.op !34
  %T27.ld = load atomic i8, ptr %T27.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !34
  %T27.ld.sext = sext i8 %T27.ld to i64, !tcg.op !34
  store i64 %T27.ld.sext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !34
; ======== TCG [28] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC2B,0x2 ========
  %T28.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !35
  %T28.tmp7.ptr = inttoptr i64 %T28.tmp7 to ptr, !tcg.op !35
  %T28.ld = load atomic i16, ptr %T28.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !35
  %T28.ld.zext = zext i16 %T28.ld to i64, !tcg.op !35
  store i64 %T28.ld.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !35
; ======== TCG [29] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC2B,0x2 ========
  %T29.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !36
  %T29.tmp7.ptr = inttoptr i64 %T29.tmp7 to ptr, !tcg.op !36
  %T29.ld = load atomic i16, ptr %T29.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !36
  %T29.ld.sext = sext i16 %T29.ld to i64, !tcg.op !36
  store i64 %T29.ld.sext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !36
; ======== TCG [30] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2 ========
  %T30.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !37
  %T30.tmp7.ptr = inttoptr i64 %T30.tmp7 to ptr, !tcg.op !37
  %T30.ld = load atomic i32, ptr %T30.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !37
  %T30.ld.zext = zext i32 %T30.ld to i64, !tcg.op !37
  store i64 %T30.ld.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !37
; ======== TCG [31] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC4B,0x2 ========
  %T31.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !38
  %T31.tmp7.ptr = inttoptr i64 %T31.tmp7 to ptr, !tcg.op !38
  %T31.ld = load atomic i32, ptr %T31.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !38
  %T31.ld.sext = sext i32 %T31.ld to i64, !tcg.op !38
  store i64 %T31.ld.sext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !38
; ======== TCG [32] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T32.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !39
  %T32.tmp7.ptr = inttoptr i64 %T32.tmp7 to ptr, !tcg.op !39
  %T32.ld = load atomic i64, ptr %T32.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !39
  store i64 %T32.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !39
; ======== TCG [33] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_2:ZERO:SRC8B,0x2 ========
  %T33.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !40
  %T33.tmp7.ptr = inttoptr i64 %T33.tmp7 to ptr, !tcg.op !40
  %T33.tmp7.align_check = and i64 %T33.tmp7, 7, !tcg.op !40
  %T33.addr_al = icmp eq i64 %T33.tmp7.align_check, 0, !tcg.op !40
  br i1 %T33.addr_al, label %T33.al, label %T33.unal, !tcg.op !40

T33.al:                                           ; preds = %T25.merge
  %T33.ld = load atomic i64, ptr %T33.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !40
  br label %T33.merge, !tcg.op !40

T33.unal:                                         ; preds = %T25.merge
  %T33.ld7 = load i64, ptr %T33.tmp7.ptr, align 1, !tbaa !24, !tcg.op !40
  br label %T33.merge, !tcg.op !40

T33.merge:                                        ; preds = %T33.unal, %T33.al
  %T33.phi = phi i64 [ %T33.ld, %T33.al ], [ %T33.ld7, %T33.unal ], !tcg.op !40
  store i64 %T33.phi, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !40
; ======== TCG [34] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_4:ZERO:SRC8B,0x2 ========
  %T34.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !41
  %T34.tmp7.ptr = inttoptr i64 %T34.tmp7 to ptr, !tcg.op !41
  %T34.tmp7.align_check = and i64 %T34.tmp7, 7, !tcg.op !41
  %T34.addr_al = icmp eq i64 %T34.tmp7.align_check, 0, !tcg.op !41
  br i1 %T34.addr_al, label %T34.al, label %T34.unal, !tcg.op !41

T34.al:                                           ; preds = %T33.merge
  %T34.ld = load atomic i64, ptr %T34.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !41
  br label %T34.merge, !tcg.op !41

T34.unal:                                         ; preds = %T33.merge
  %T34.ld8 = load i64, ptr %T34.tmp7.ptr, align 1, !tbaa !24, !tcg.op !41
  br label %T34.merge, !tcg.op !41

T34.merge:                                        ; preds = %T34.unal, %T34.al
  %T34.phi = phi i64 [ %T34.ld, %T34.al ], [ %T34.ld8, %T34.unal ], !tcg.op !41
  store i64 %T34.phi, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !41
; ======== TCG [35] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B,0x2 ========
  %T35.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !42
  %T35.tmp7.ptr = inttoptr i64 %T35.tmp7 to ptr, !tcg.op !42
  %T35.ld = load atomic i64, ptr %T35.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !42
  store i64 %T35.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !42
; ======== TCG [36] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B,0x2 ========
  %T36.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !43
  %T36.tmp7.ptr = inttoptr i64 %T36.tmp7 to ptr, !tcg.op !43
  %T36.ld = load atomic i64, ptr %T36.tmp7.ptr monotonic, align 16, !tbaa !24, !tcg.op !43
  store i64 %T36.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !43
; ======== TCG [37] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_32:ZERO:SRC8B,0x2 ========
  %T37.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !44
  %T37.tmp7.ptr = inttoptr i64 %T37.tmp7 to ptr, !tcg.op !44
  %T37.ld = load atomic i64, ptr %T37.tmp7.ptr monotonic, align 32, !tbaa !24, !tcg.op !44
  store i64 %T37.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !44
; ======== TCG [38] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_64:ZERO:SRC8B,0x2 ========
  %T38.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !45
  %T38.tmp7.ptr = inttoptr i64 %T38.tmp7 to ptr, !tcg.op !45
  %T38.ld = load atomic i64, ptr %T38.tmp7.ptr monotonic, align 64, !tbaa !24, !tcg.op !45
  store i64 %T38.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !45
; ======== TCG [39] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2 ========
  %T39.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !46
  %T39.tmp7.ptr = inttoptr i64 %T39.tmp7 to ptr, !tcg.op !46
  %T39.ld = load atomic i8, ptr %T39.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !46
  %T39.ld.zext = zext i8 %T39.ld to i32, !tcg.op !46
  store i32 %T39.ld.zext, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !46
; ======== TCG [40] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2 ========
  %T40.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !47
  %T40.tmp7.ptr = inttoptr i64 %T40.tmp7 to ptr, !tcg.op !47
  %T40.ld = load atomic i8, ptr %T40.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !47
  %T40.ld.sext = sext i8 %T40.ld to i32, !tcg.op !47
  store i32 %T40.ld.sext, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !47
; ======== TCG [41] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2 ========
  %T41.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !48
  %T41.tmp7.ptr = inttoptr i64 %T41.tmp7 to ptr, !tcg.op !48
  %T41.tmp7.align_check = and i64 %T41.tmp7, 1, !tcg.op !48
  %T41.addr_al = icmp eq i64 %T41.tmp7.align_check, 0, !tcg.op !48
  br i1 %T41.addr_al, label %T41.al, label %T41.unal, !tcg.op !48

T41.al:                                           ; preds = %T34.merge
  %T41.ld = load atomic i16, ptr %T41.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !48
  br label %T41.merge, !tcg.op !48

T41.unal:                                         ; preds = %T34.merge
  %T41.ld9 = load i16, ptr %T41.tmp7.ptr, align 1, !tbaa !24, !tcg.op !48
  br label %T41.merge, !tcg.op !48

T41.merge:                                        ; preds = %T41.unal, %T41.al
  %T41.phi = phi i16 [ %T41.ld, %T41.al ], [ %T41.ld9, %T41.unal ], !tcg.op !48
  %T41.phi.zext = zext i16 %T41.phi to i32, !tcg.op !48
  store i32 %T41.phi.zext, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !48
; ======== TCG [42] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2 ========
  %T42.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !49
  %T42.tmp7.ptr = inttoptr i64 %T42.tmp7 to ptr, !tcg.op !49
  %T42.tmp7.align_check = and i64 %T42.tmp7, 1, !tcg.op !49
  %T42.addr_al = icmp eq i64 %T42.tmp7.align_check, 0, !tcg.op !49
  br i1 %T42.addr_al, label %T42.al, label %T42.unal, !tcg.op !49

T42.al:                                           ; preds = %T41.merge
  %T42.ld = load atomic i16, ptr %T42.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !49
  br label %T42.merge, !tcg.op !49

T42.unal:                                         ; preds = %T41.merge
  %T42.ld10 = load i16, ptr %T42.tmp7.ptr, align 1, !tbaa !24, !tcg.op !49
  br label %T42.merge, !tcg.op !49

T42.merge:                                        ; preds = %T42.unal, %T42.al
  %T42.phi = phi i16 [ %T42.ld, %T42.al ], [ %T42.ld10, %T42.unal ], !tcg.op !49
  %T42.phi.sext = sext i16 %T42.phi to i32, !tcg.op !49
  store i32 %T42.phi.sext, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !49
; ======== TCG [43] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2 ========
  %T43.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !50
  %T43.tmp7.ptr = inttoptr i64 %T43.tmp7 to ptr, !tcg.op !50
  %T43.tmp7.align_check = and i64 %T43.tmp7, 3, !tcg.op !50
  %T43.addr_al = icmp eq i64 %T43.tmp7.align_check, 0, !tcg.op !50
  br i1 %T43.addr_al, label %T43.al, label %T43.unal, !tcg.op !50

T43.al:                                           ; preds = %T42.merge
  %T43.ld = load atomic i32, ptr %T43.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !50
  br label %T43.merge, !tcg.op !50

T43.unal:                                         ; preds = %T42.merge
  %T43.ld11 = load i32, ptr %T43.tmp7.ptr, align 1, !tbaa !24, !tcg.op !50
  br label %T43.merge, !tcg.op !50

T43.merge:                                        ; preds = %T43.unal, %T43.al
  %T43.phi = phi i32 [ %T43.ld, %T43.al ], [ %T43.ld11, %T43.unal ], !tcg.op !50
  store i32 %T43.phi, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !50
; ======== TCG [44] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2 ========
  %T44.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !51
  %T44.tmp7.ptr = inttoptr i64 %T44.tmp7 to ptr, !tcg.op !51
  %T44.tmp7.align_check = and i64 %T44.tmp7, 3, !tcg.op !51
  %T44.addr_al = icmp eq i64 %T44.tmp7.align_check, 0, !tcg.op !51
  br i1 %T44.addr_al, label %T44.al, label %T44.unal, !tcg.op !51

T44.al:                                           ; preds = %T43.merge
  %T44.ld = load atomic i32, ptr %T44.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !51
  br label %T44.merge, !tcg.op !51

T44.unal:                                         ; preds = %T43.merge
  %T44.ld12 = load i32, ptr %T44.tmp7.ptr, align 1, !tbaa !24, !tcg.op !51
  br label %T44.merge, !tcg.op !51

T44.merge:                                        ; preds = %T44.unal, %T44.al
  %T44.phi = phi i32 [ %T44.ld, %T44.al ], [ %T44.ld12, %T44.unal ], !tcg.op !51
  store i32 %T44.phi, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !51
; ======== TCG [45] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T45.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !52
  %T45.tmp7.ptr = inttoptr i64 %T45.tmp7 to ptr, !tcg.op !52
  %T45.tmp7.align_check = and i64 %T45.tmp7, 7, !tcg.op !52
  %T45.addr_al = icmp eq i64 %T45.tmp7.align_check, 0, !tcg.op !52
  br i1 %T45.addr_al, label %T45.al, label %T45.unal, !tcg.op !52

T45.al:                                           ; preds = %T44.merge
  %T45.ld = load atomic i64, ptr %T45.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !52
  br label %T45.merge, !tcg.op !52

T45.unal:                                         ; preds = %T44.merge
  %T45.ld13 = load i64, ptr %T45.tmp7.ptr, align 1, !tbaa !24, !tcg.op !52
  br label %T45.merge, !tcg.op !52

T45.merge:                                        ; preds = %T45.unal, %T45.al
  %T45.phi = phi i64 [ %T45.ld, %T45.al ], [ %T45.ld13, %T45.unal ], !tcg.op !52
  %T45.phi.tr = trunc i64 %T45.phi to i32, !tcg.op !52
  store i32 %T45.phi.tr, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !52
; ======== TCG [46] qemu_ld_i64 [t8],t7,attr-stg:ATOM_NONE:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T46.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !53
  %T46.tmp7.ptr = inttoptr i64 %T46.tmp7 to ptr, !tcg.op !53
  %T46.ld = load i64, ptr %T46.tmp7.ptr, align 8, !tbaa !24, !tcg.op !53
  store i64 %T46.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !53
; ======== TCG [47] qemu_ld_i64 [t8],t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T47.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !54
  %T47.tmp7.ptr = inttoptr i64 %T47.tmp7 to ptr, !tcg.op !54
  %T47.ld = load i64, ptr %T47.tmp7.ptr, align 1, !tbaa !24, !tcg.op !54
  store i64 %T47.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !54
; ======== TCG [48] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T48.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !55
  %T48.tmp7.ptr = inttoptr i64 %T48.tmp7 to ptr, !tcg.op !55
  %T48.ld = load atomic i64, ptr %T48.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !55
  store i64 %T48.ld, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !55
; ======== TCG [49] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T49.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !56
  %T49.tmp7.ptr = inttoptr i64 %T49.tmp7 to ptr, !tcg.op !56
  %T49.tmp7.align_check = and i64 %T49.tmp7, 7, !tcg.op !56
  %T49.addr_al = icmp eq i64 %T49.tmp7.align_check, 0, !tcg.op !56
  br i1 %T49.addr_al, label %T49.al, label %T49.unal, !tcg.op !56

T49.al:                                           ; preds = %T45.merge
  %T49.ld = load atomic i64, ptr %T49.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !56
  br label %T49.merge, !tcg.op !56

T49.unal:                                         ; preds = %T45.merge
  %T49.ld14 = load i64, ptr %T49.tmp7.ptr, align 1, !tbaa !24, !tcg.op !56
  br label %T49.merge, !tcg.op !56

T49.merge:                                        ; preds = %T49.unal, %T49.al
  %T49.phi = phi i64 [ %T49.ld, %T49.al ], [ %T49.ld14, %T49.unal ], !tcg.op !56
  store i64 %T49.phi, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !56
; ======== TCG [50] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T50.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !57
  %T50.tmp7.ptr = inttoptr i64 %T50.tmp7 to ptr, !tcg.op !57
  %T50.tmp7.ptr_half_0 = inttoptr i64 %T50.tmp7 to ptr, !tcg.op !57
  %T50.tmp7.addr_half_1_val = add i64 %T50.tmp7, 4, !tcg.op !57
  %T50.tmp7.ptr_half_1 = inttoptr i64 %T50.tmp7.addr_half_1_val to ptr, !tcg.op !57
  %T50.ld_lo = load atomic i32, ptr %T50.tmp7.ptr_half_0 monotonic, align 8, !tbaa !24, !tcg.op !57
  %T50.ld_hi = load atomic i32, ptr %T50.tmp7.ptr_half_1 monotonic, align 4, !tbaa !24, !tcg.op !57
  %T50.lo_zext = zext i32 %T50.ld_lo to i64, !tcg.op !57
  %T50.hi_zext = zext i32 %T50.ld_hi to i64, !tcg.op !57
  %T50.hi_shift = shl i64 %T50.hi_zext, 32, !tcg.op !57
  %T50.val = or i64 %T50.lo_zext, %T50.hi_shift, !tcg.op !57
  store i64 %T50.val, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !57
; ======== TCG [51] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T51.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !58
  %T51.tmp7.ptr = inttoptr i64 %T51.tmp7 to ptr, !tcg.op !58
  %T51.tmp7.ptr_half_0 = inttoptr i64 %T51.tmp7 to ptr, !tcg.op !58
  %T51.tmp7.addr_half_1_val = add i64 %T51.tmp7, 4, !tcg.op !58
  %T51.tmp7.ptr_half_1 = inttoptr i64 %T51.tmp7.addr_half_1_val to ptr, !tcg.op !58
  %T51.tmp7.align_check = and i64 %T51.tmp7, 3, !tcg.op !58
  %T51.addr_al = icmp eq i64 %T51.tmp7.align_check, 0, !tcg.op !58
  br i1 %T51.addr_al, label %T51.al, label %T51.unal, !tcg.op !58

T51.al:                                           ; preds = %T49.merge
  %T51.ld_lo = load atomic i32, ptr %T51.tmp7.ptr_half_0 monotonic, align 4, !tbaa !24, !tcg.op !58
  %T51.ld_hi = load atomic i32, ptr %T51.tmp7.ptr_half_1 monotonic, align 4, !tbaa !24, !tcg.op !58
  %T51.lo_zext = zext i32 %T51.ld_lo to i64, !tcg.op !58
  %T51.hi_zext = zext i32 %T51.ld_hi to i64, !tcg.op !58
  %T51.hi_shift = shl i64 %T51.hi_zext, 32, !tcg.op !58
  %T51.val = or i64 %T51.lo_zext, %T51.hi_shift, !tcg.op !58
  br label %T51.merge, !tcg.op !58

T51.unal:                                         ; preds = %T49.merge
  %T51.ld = load i64, ptr %T51.tmp7.ptr, align 1, !tbaa !24, !tcg.op !58
  br label %T51.merge, !tcg.op !58

T51.merge:                                        ; preds = %T51.unal, %T51.al
  %T51.phi = phi i64 [ %T51.val, %T51.al ], [ %T51.ld, %T51.unal ], !tcg.op !58
  store i64 %T51.phi, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !58
; ======== TCG [52] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2 ========
  %T52.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !59
  %T52.tmp7.ptr = inttoptr i64 %T52.tmp7 to ptr, !tcg.op !59
  %T52.tmp7.ptr_half_0 = inttoptr i64 %T52.tmp7 to ptr, !tcg.op !59
  %T52.tmp7.addr_half_1_val = add i64 %T52.tmp7, 2, !tcg.op !59
  %T52.tmp7.ptr_half_1 = inttoptr i64 %T52.tmp7.addr_half_1_val to ptr, !tcg.op !59
  %T52.ld_lo = load atomic i16, ptr %T52.tmp7.ptr_half_0 monotonic, align 4, !tbaa !24, !tcg.op !59
  %T52.ld_hi = load atomic i16, ptr %T52.tmp7.ptr_half_1 monotonic, align 2, !tbaa !24, !tcg.op !59
  %T52.lo_zext = zext i16 %T52.ld_lo to i32, !tcg.op !59
  %T52.hi_zext = zext i16 %T52.ld_hi to i32, !tcg.op !59
  %T52.hi_shift = shl i32 %T52.hi_zext, 16, !tcg.op !59
  %T52.val = or i32 %T52.lo_zext, %T52.hi_shift, !tcg.op !59
  %T52.val.zext = zext i32 %T52.val to i64, !tcg.op !59
  store i64 %T52.val.zext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !59
; ======== TCG [53] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:SIGN:SRC4B,0x2 ========
  %T53.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !60
  %T53.tmp7.ptr = inttoptr i64 %T53.tmp7 to ptr, !tcg.op !60
  %T53.tmp7.ptr_half_0 = inttoptr i64 %T53.tmp7 to ptr, !tcg.op !60
  %T53.tmp7.addr_half_1_val = add i64 %T53.tmp7, 2, !tcg.op !60
  %T53.tmp7.ptr_half_1 = inttoptr i64 %T53.tmp7.addr_half_1_val to ptr, !tcg.op !60
  %T53.tmp7.align_check = and i64 %T53.tmp7, 1, !tcg.op !60
  %T53.addr_al = icmp eq i64 %T53.tmp7.align_check, 0, !tcg.op !60
  br i1 %T53.addr_al, label %T53.al, label %T53.unal, !tcg.op !60

T53.al:                                           ; preds = %T51.merge
  %T53.ld_lo = load atomic i16, ptr %T53.tmp7.ptr_half_0 monotonic, align 2, !tbaa !24, !tcg.op !60
  %T53.ld_hi = load atomic i16, ptr %T53.tmp7.ptr_half_1 monotonic, align 2, !tbaa !24, !tcg.op !60
  %T53.lo_zext = zext i16 %T53.ld_lo to i32, !tcg.op !60
  %T53.hi_zext = zext i16 %T53.ld_hi to i32, !tcg.op !60
  %T53.hi_shift = shl i32 %T53.hi_zext, 16, !tcg.op !60
  %T53.val = or i32 %T53.lo_zext, %T53.hi_shift, !tcg.op !60
  br label %T53.merge, !tcg.op !60

T53.unal:                                         ; preds = %T51.merge
  %T53.ld = load i32, ptr %T53.tmp7.ptr, align 1, !tbaa !24, !tcg.op !60
  br label %T53.merge, !tcg.op !60

T53.merge:                                        ; preds = %T53.unal, %T53.al
  %T53.phi = phi i32 [ %T53.val, %T53.al ], [ %T53.ld, %T53.unal ], !tcg.op !60
  %T53.phi.sext = sext i32 %T53.phi to i64, !tcg.op !60
  store i64 %T53.phi.sext, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !60
; ======== TCG [54] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC16B,0x2 ========
  %T54.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !61
  %T54.tmp7.ptr = inttoptr i64 %T54.tmp7 to ptr, !tcg.op !61
  %T54.ld = load i128, ptr %T54.tmp7.ptr, align 1, !tbaa !24, !tcg.op !61
  %T54.ld.lo = trunc i128 %T54.ld to i64, !tcg.op !61
  %T54.ld.sh = lshr i128 %T54.ld, 64, !tcg.op !61
  %T54.ld.hi = trunc i128 %T54.ld.sh to i64, !tcg.op !61
  store i64 %T54.ld.lo, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !61
  store i64 %T54.ld.hi, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !61
; ======== TCG [55] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_NONE:ALIGN_16:ZERO:SRC16B,0x2 ========
  %T55.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !62
  %T55.tmp7.ptr = inttoptr i64 %T55.tmp7 to ptr, !tcg.op !62
  %T55.ld = load i128, ptr %T55.tmp7.ptr, align 16, !tbaa !24, !tcg.op !62
  %T55.ld.lo = trunc i128 %T55.ld to i64, !tcg.op !62
  %T55.ld.sh = lshr i128 %T55.ld, 64, !tcg.op !62
  %T55.ld.hi = trunc i128 %T55.ld.sh to i64, !tcg.op !62
  store i64 %T55.ld.lo, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !62
  store i64 %T55.ld.hi, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !62
; ======== TCG [56] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC16B,0x2 ========
  %T56.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !63
  %T56.tmp7.ptr = inttoptr i64 %T56.tmp7 to ptr, !tcg.op !63
  %T56.tmp7.align_check = and i64 %T56.tmp7, 15, !tcg.op !63
  %T56.addr_al16 = icmp eq i64 %T56.tmp7.align_check, 0, !tcg.op !63
  br i1 %T56.addr_al16, label %T56.al16, label %T56.unal, !tcg.op !63

T56.al16:                                         ; preds = %T53.merge
  %T56.ldp = call { i64, i64 } asm sideeffect "ldp $0, $1, [$2]", "=r,=r,r,~{memory}"(ptr %T56.tmp7.ptr), !tcg.op !63
  %T56.ldp_lo = extractvalue { i64, i64 } %T56.ldp, 0, !tcg.op !63
  %T56.ldp_hi = extractvalue { i64, i64 } %T56.ldp, 1, !tcg.op !63
  br label %T56.merge, !tcg.op !63

T56.unal:                                         ; preds = %T53.merge
  %T56.ld = load i128, ptr %T56.tmp7.ptr, align 1, !tbaa !24, !tcg.op !63
  %T56.ld.lo = trunc i128 %T56.ld to i64, !tcg.op !63
  %T56.ld.sh = lshr i128 %T56.ld, 64, !tcg.op !63
  %T56.ld.hi = trunc i128 %T56.ld.sh to i64, !tcg.op !63
  br label %T56.merge, !tcg.op !63

T56.merge:                                        ; preds = %T56.unal, %T56.al16
  %T56.phi_lo = phi i64 [ %T56.ldp_lo, %T56.al16 ], [ %T56.ld.lo, %T56.unal ], !tcg.op !63
  %T56.phi_hi = phi i64 [ %T56.ldp_hi, %T56.al16 ], [ %T56.ld.hi, %T56.unal ], !tcg.op !63
  store i64 %T56.phi_lo, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !63
  store i64 %T56.phi_hi, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !63
; ======== TCG [57] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC16B,0x2 ========
  %T57.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !64
  %T57.tmp7.ptr = inttoptr i64 %T57.tmp7 to ptr, !tcg.op !64
  %T57.ldp = call { i64, i64 } asm sideeffect "ldp $0, $1, [$2]", "=r,=r,r,~{memory}"(ptr %T57.tmp7.ptr), !tcg.op !64
  %T57.ldp_lo = extractvalue { i64, i64 } %T57.ldp, 0, !tcg.op !64
  %T57.ldp_hi = extractvalue { i64, i64 } %T57.ldp, 1, !tcg.op !64
  store i64 %T57.ldp_lo, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !64
  store i64 %T57.ldp_hi, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !64
; ======== TCG [58] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC16B,0x2 ========
  %T58.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !65
  %T58.tmp7.ptr = inttoptr i64 %T58.tmp7 to ptr, !tcg.op !65
  %T58.tmp7.ptr_half_0 = inttoptr i64 %T58.tmp7 to ptr, !tcg.op !65
  %T58.tmp7.addr_half_1_val = add i64 %T58.tmp7, 8, !tcg.op !65
  %T58.tmp7.ptr_half_1 = inttoptr i64 %T58.tmp7.addr_half_1_val to ptr, !tcg.op !65
  %T58.tmp7.align_check = and i64 %T58.tmp7, 7, !tcg.op !65
  %T58.addr_al = icmp eq i64 %T58.tmp7.align_check, 0, !tcg.op !65
  br i1 %T58.addr_al, label %T58.al, label %T58.unal, !tcg.op !65

T58.al:                                           ; preds = %T56.merge
  %T58.ld_lo = load atomic i64, ptr %T58.tmp7.ptr_half_0 monotonic, align 8, !tbaa !24, !tcg.op !65
  %T58.ld_hi = load atomic i64, ptr %T58.tmp7.ptr_half_1 monotonic, align 8, !tbaa !24, !tcg.op !65
  br label %T58.merge, !tcg.op !65

T58.unal:                                         ; preds = %T56.merge
  %T58.ld = load i128, ptr %T58.tmp7.ptr, align 1, !tbaa !24, !tcg.op !65
  %T58.ld.lo = trunc i128 %T58.ld to i64, !tcg.op !65
  %T58.ld.sh = lshr i128 %T58.ld, 64, !tcg.op !65
  %T58.ld.hi = trunc i128 %T58.ld.sh to i64, !tcg.op !65
  br label %T58.merge, !tcg.op !65

T58.merge:                                        ; preds = %T58.unal, %T58.al
  %T58.phi_lo = phi i64 [ %T58.ld_lo, %T58.al ], [ %T58.ld.lo, %T58.unal ], !tcg.op !65
  %T58.phi_hi = phi i64 [ %T58.ld_hi, %T58.al ], [ %T58.ld.hi, %T58.unal ], !tcg.op !65
  store i64 %T58.phi_lo, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !65
  store i64 %T58.phi_hi, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !65
; ======== TCG [59] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_16:ZERO:SRC16B,0x2 ========
  %T59.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !66
  %T59.tmp7.ptr = inttoptr i64 %T59.tmp7 to ptr, !tcg.op !66
  %T59.tmp7.ptr_half_0 = inttoptr i64 %T59.tmp7 to ptr, !tcg.op !66
  %T59.tmp7.addr_half_1_val = add i64 %T59.tmp7, 8, !tcg.op !66
  %T59.tmp7.ptr_half_1 = inttoptr i64 %T59.tmp7.addr_half_1_val to ptr, !tcg.op !66
  %T59.ld_lo = load atomic i64, ptr %T59.tmp7.ptr_half_0 monotonic, align 16, !tbaa !24, !tcg.op !66
  %T59.ld_hi = load atomic i64, ptr %T59.tmp7.ptr_half_1 monotonic, align 8, !tbaa !24, !tcg.op !66
  store i64 %T59.ld_lo, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !66
  store i64 %T59.ld_hi, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !66
; ======== TCG [60] st8_i32 t0,env:0xac ========
  %T60.tmp0 = load i32, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !67
  %T60.tmp0.tr = trunc i32 %T60.tmp0 to i8, !tcg.op !67
  %T60.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !67
  store i8 %T60.tmp0.tr, ptr %T60.envptr, align 4, !tbaa !4, !tcg.op !67
; ======== TCG [61] st8_i64 t0,env:0xac ========
  %T61.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !68
  %T61.tmp0.tr = trunc i64 %T61.tmp0 to i8, !tcg.op !68
  %T61.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !68
  store i8 %T61.tmp0.tr, ptr %T61.envptr, align 4, !tbaa !4, !tcg.op !68
; ======== TCG [62] st16_i32 t0,env:0xac ========
  %T62.tmp0 = load i32, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !69
  %T62.tmp0.tr = trunc i32 %T62.tmp0 to i16, !tcg.op !69
  %T62.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !69
  store i16 %T62.tmp0.tr, ptr %T62.envptr, align 4, !tbaa !4, !tcg.op !69
; ======== TCG [63] st16_i64 t0,env:0xac ========
  %T63.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !70
  %T63.tmp0.tr = trunc i64 %T63.tmp0 to i16, !tcg.op !70
  %T63.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !70
  store i16 %T63.tmp0.tr, ptr %T63.envptr, align 4, !tbaa !4, !tcg.op !70
; ======== TCG [64] st32_i64 t0,env:0xac ========
  %T64.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !71
  %T64.tmp0.tr = trunc i64 %T64.tmp0 to i32, !tcg.op !71
  %T64.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !71
  store i32 %T64.tmp0.tr, ptr %T64.envptr, align 4, !tbaa !4, !tcg.op !71
; ======== TCG [65] st_i32 t0,env:0xac ========
  %T65.tmp0 = load i32, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !72
  %T65.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !72
  store i32 %T65.tmp0, ptr %T65.envptr, align 4, !tbaa !4, !tcg.op !72
; ======== TCG [66] st_i64 t0,env:0xac ========
  %T66.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !73
  %T66.envptr = getelementptr i8, ptr %env, i64 172, !tcg.op !73
  store i64 %T66.tmp0, ptr %T66.envptr, align 4, !tbaa !4, !tcg.op !73
; ======== TCG [67] st32_i64 t2,v18,0x4 ========
  %T67.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !74
  %T67.tmp2.tr = trunc i64 %T67.tmp2 to i32, !tcg.op !74
  %T67.v18 = load <4 x i32>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !74
  %T67.tmp2.tr.ie = insertelement <4 x i32> %T67.v18, i32 %T67.tmp2.tr, i64 1, !tcg.op !74
  store <4 x i32> %T67.tmp2.tr.ie, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !74
; ======== TCG [68] st32_i64 t2,v18,0x2 ========
  %T68.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !75
  %T68.tmp2.tr = trunc i64 %T68.tmp2 to i32, !tcg.op !75
  %T68.envptr = getelementptr i8, ptr %env, i64 1442, !tcg.op !75
  %T68.envptr15 = getelementptr i8, ptr %env, i64 1440, !tcg.op !75
  %T68.v18 = load <2 x i64>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !75
  store <2 x i64> %T68.v18, ptr %T68.envptr15, align 16, !tbaa !4, !tcg.op !75
  store i32 %T68.tmp2.tr, ptr %T68.envptr, align 2, !tbaa !4, !tcg.op !75
  %T68.envptr16 = getelementptr i8, ptr %env, i64 1440, !tcg.op !75
  %T68.envval = load <2 x i64>, ptr %T68.envptr16, align 16, !tbaa !4, !tcg.op !75
  store <2 x i64> %T68.envval, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !75
; ======== TCG [69] add_vec v128,e64,[t12],v18,v18 ========
  %T69.v18 = load <2 x i64>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !76
  %T69.v1817 = load <2 x i64>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !76
  %T69.out = add <2 x i64> %T69.v18, %T69.v1817, !tcg.op !76
  store <2 x i64> %T69.out, ptr %tmp12.stack, align 16, !tbaa !0, !tcg.op !76
; ======== TCG [70] st_i64 t0,env ========
  %T70.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !77
  %T70.envptr = getelementptr i8, ptr %env, i64 0, !tcg.op !77
  %T70.envptr18 = getelementptr i8, ptr %env, i64 0, !tcg.op !77
  %T70.rax = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !77
  store i64 %T70.rax, ptr %T70.envptr18, align 16, !tbaa !4, !tcg.op !77
  store i64 %T70.tmp0, ptr %T70.envptr, align 16, !tbaa !4, !tcg.op !77
  %T70.envptr19 = getelementptr i8, ptr %env, i64 0, !tcg.op !77
  %T70.envval = load i64, ptr %T70.envptr19, align 16, !tbaa !4, !tcg.op !77
  store i64 %T70.envval, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !77
; ======== TCG [71] st_i64 t0,env:0x1 ========
  %T71.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !78
  %T71.envptr = getelementptr i8, ptr %env, i64 1, !tcg.op !78
  %T71.envptr20 = getelementptr i8, ptr %env, i64 0, !tcg.op !78
  %T71.rax = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !78
  store i64 %T71.rax, ptr %T71.envptr20, align 16, !tbaa !4, !tcg.op !78
  %T71.envptr21 = getelementptr i8, ptr %env, i64 8, !tcg.op !78
  %T71.rcx = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !78
  store i64 %T71.rcx, ptr %T71.envptr21, align 8, !tbaa !4, !tcg.op !78
  store i64 %T71.tmp0, ptr %T71.envptr, align 1, !tbaa !4, !tcg.op !78
  %T71.envptr22 = getelementptr i8, ptr %env, i64 0, !tcg.op !78
  %T71.envval = load i64, ptr %T71.envptr22, align 16, !tbaa !4, !tcg.op !78
  store i64 %T71.envval, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !78
  %T71.envptr23 = getelementptr i8, ptr %env, i64 8, !tcg.op !78
  %T71.envval24 = load i64, ptr %T71.envptr23, align 8, !tbaa !4, !tcg.op !78
  store i64 %T71.envval24, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !78
; ======== TCG [72] st_i32 t0,env ========
  %T72.tmp0 = load i32, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !79
  %T72.envptr = getelementptr i8, ptr %env, i64 0, !tcg.op !79
  %T72.envptr25 = getelementptr i8, ptr %env, i64 0, !tcg.op !79
  %T72.rax = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !79
  store i64 %T72.rax, ptr %T72.envptr25, align 16, !tbaa !4, !tcg.op !79
  store i32 %T72.tmp0, ptr %T72.envptr, align 16, !tbaa !4, !tcg.op !79
  %T72.envptr26 = getelementptr i8, ptr %env, i64 0, !tcg.op !79
  %T72.envval = load i64, ptr %T72.envptr26, align 16, !tbaa !4, !tcg.op !79
  store i64 %T72.envval, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !79
; ======== TCG [73] st_i32 t0,env:0x5 ========
  %T73.tmp0 = load i32, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !80
  %T73.envptr = getelementptr i8, ptr %env, i64 5, !tcg.op !80
  %T73.envptr27 = getelementptr i8, ptr %env, i64 0, !tcg.op !80
  %T73.rax = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !80
  store i64 %T73.rax, ptr %T73.envptr27, align 16, !tbaa !4, !tcg.op !80
  %T73.envptr28 = getelementptr i8, ptr %env, i64 8, !tcg.op !80
  %T73.rcx = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !80
  store i64 %T73.rcx, ptr %T73.envptr28, align 8, !tbaa !4, !tcg.op !80
  store i32 %T73.tmp0, ptr %T73.envptr, align 1, !tbaa !4, !tcg.op !80
  %T73.envptr29 = getelementptr i8, ptr %env, i64 0, !tcg.op !80
  %T73.envval = load i64, ptr %T73.envptr29, align 16, !tbaa !4, !tcg.op !80
  store i64 %T73.envval, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !80
  %T73.envptr30 = getelementptr i8, ptr %env, i64 8, !tcg.op !80
  %T73.envval31 = load i64, ptr %T73.envptr30, align 8, !tbaa !4, !tcg.op !80
  store i64 %T73.envval31, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !80
; ======== TCG [74] st32_i64 t2,v18 ========
  %T74.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !81
  %T74.tmp2.tr = trunc i64 %T74.tmp2 to i32, !tcg.op !81
  store i32 %T74.tmp2.tr, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !81
; ======== TCG [75] st32_i64 t2,v18,0x1 ========
  %T75.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !82
  %T75.tmp2.tr = trunc i64 %T75.tmp2 to i32, !tcg.op !82
  %T75.envptr = getelementptr i8, ptr %env, i64 1441, !tcg.op !82
  %T75.envptr32 = getelementptr i8, ptr %env, i64 1440, !tcg.op !82
  %T75.v18 = load <2 x i64>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !82
  store <2 x i64> %T75.v18, ptr %T75.envptr32, align 16, !tbaa !4, !tcg.op !82
  store i32 %T75.tmp2.tr, ptr %T75.envptr, align 1, !tbaa !4, !tcg.op !82
  %T75.envptr33 = getelementptr i8, ptr %env, i64 1440, !tcg.op !82
  %T75.envval = load <2 x i64>, ptr %T75.envptr33, align 16, !tbaa !4, !tcg.op !82
  store <2 x i64> %T75.envval, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !82
; ======== TCG [76] st32_i64 t2,v18,0x4 ========
  %T76.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !83
  %T76.tmp2.tr = trunc i64 %T76.tmp2 to i32, !tcg.op !83
  %T76.v18 = load <4 x i32>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !83
  %T76.tmp2.tr.ie = insertelement <4 x i32> %T76.v18, i32 %T76.tmp2.tr, i64 1, !tcg.op !83
  store <4 x i32> %T76.tmp2.tr.ie, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !83
; ======== TCG [77] st32_i64 t2,v18,0xd ========
  %T77.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !84
  %T77.tmp2.tr = trunc i64 %T77.tmp2 to i32, !tcg.op !84
  %T77.envptr = getelementptr i8, ptr %env, i64 1453, !tcg.op !84
  %T77.envptr34 = getelementptr i8, ptr %env, i64 1440, !tcg.op !84
  %T77.v18 = load <2 x i64>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !84
  store <2 x i64> %T77.v18, ptr %T77.envptr34, align 16, !tbaa !4, !tcg.op !84
  %T77.envptr35 = getelementptr i8, ptr %env, i64 1456, !tcg.op !84
  %T77.v19 = load <2 x i64>, ptr %v19.stack, align 16, !tbaa !0, !tcg.op !84
  store <2 x i64> %T77.v19, ptr %T77.envptr35, align 16, !tbaa !4, !tcg.op !84
  store i32 %T77.tmp2.tr, ptr %T77.envptr, align 1, !tbaa !4, !tcg.op !84
  %T77.envptr36 = getelementptr i8, ptr %env, i64 1440, !tcg.op !84
  %T77.envval = load <2 x i64>, ptr %T77.envptr36, align 16, !tbaa !4, !tcg.op !84
  store <2 x i64> %T77.envval, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !84
  %T77.envptr37 = getelementptr i8, ptr %env, i64 1456, !tcg.op !84
  %T77.envval38 = load <2 x i64>, ptr %T77.envptr37, align 16, !tbaa !4, !tcg.op !84
  store <2 x i64> %T77.envval38, ptr %v19.stack, align 16, !tbaa !0, !tcg.op !84
; ======== TCG [78] ld_vec v64,e32,[t13],v26 ========
  %T78.v26 = load <2 x i32>, ptr %v26.stack, align 16, !tbaa !0, !tcg.op !85
  store <2 x i32> %T78.v26, ptr %tmp13.stack, align 16, !tbaa !0, !tcg.op !85
; ======== TCG [79] ld_vec v128,e32,[t13],v26 ========
  %T79.v26 = load <4 x i32>, ptr %v26.stack, align 16, !tbaa !0, !tcg.op !86
  store <4 x i32> %T79.v26, ptr %tmp13.stack, align 16, !tbaa !0, !tcg.op !86
; ======== TCG [80] st_vec v64,e8,t13,v0 ========
  %T80.tmp13 = load <8 x i8>, ptr %tmp13.stack, align 16, !tbaa !0, !tcg.op !87
  store <8 x i8> %T80.tmp13, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !87
; ======== TCG [81] ld_vec v128,e16,[t14],v26 ========
  %T81.v26 = load <8 x i16>, ptr %v26.stack, align 16, !tbaa !0, !tcg.op !88
  store <8 x i16> %T81.v26, ptr %tmp14.stack, align 16, !tbaa !0, !tcg.op !88
; ======== TCG [82] st_vec v64,e32,t14,v0 ========
  %T82.tmp14 = load <2 x i32>, ptr %tmp14.stack, align 16, !tbaa !0, !tcg.op !89
  store <2 x i32> %T82.tmp14, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !89
; ======== TCG [83] st_vec v64,e8,t13,v0:o1 ========
  %T83.tmp13 = load <8 x i8>, ptr %tmp13.stack, align 16, !tbaa !0, !tcg.op !90
  %T83.envptr = getelementptr i8, ptr %env, i64 865, !tcg.op !90
  %T83.envptr39 = getelementptr i8, ptr %env, i64 864, !tcg.op !90
  %T83.v0 = load <2 x i64>, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !90
  store <2 x i64> %T83.v0, ptr %T83.envptr39, align 16, !tbaa !4, !tcg.op !90
  store <8 x i8> %T83.tmp13, ptr %T83.envptr, align 1, !tbaa !4, !tcg.op !90
  %T83.envptr40 = getelementptr i8, ptr %env, i64 864, !tcg.op !90
  %T83.envval = load <2 x i64>, ptr %T83.envptr40, align 16, !tbaa !4, !tcg.op !90
  store <2 x i64> %T83.envval, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !90
; ======== TCG [84] st_vec v64,e8,t13,v0:o9 ========
  %T84.tmp13 = load <8 x i8>, ptr %tmp13.stack, align 16, !tbaa !0, !tcg.op !91
  %T84.envptr = getelementptr i8, ptr %env, i64 873, !tcg.op !91
  %T84.envptr41 = getelementptr i8, ptr %env, i64 864, !tcg.op !91
  %T84.v0 = load <2 x i64>, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !91
  store <2 x i64> %T84.v0, ptr %T84.envptr41, align 16, !tbaa !4, !tcg.op !91
  %T84.envptr42 = getelementptr i8, ptr %env, i64 880, !tcg.op !91
  %T84.v1 = load <2 x i64>, ptr %v1.stack, align 16, !tbaa !0, !tcg.op !91
  store <2 x i64> %T84.v1, ptr %T84.envptr42, align 16, !tbaa !4, !tcg.op !91
  store <8 x i8> %T84.tmp13, ptr %T84.envptr, align 1, !tbaa !4, !tcg.op !91
  %T84.envptr43 = getelementptr i8, ptr %env, i64 864, !tcg.op !91
  %T84.envval = load <2 x i64>, ptr %T84.envptr43, align 16, !tbaa !4, !tcg.op !91
  store <2 x i64> %T84.envval, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !91
  %T84.envptr44 = getelementptr i8, ptr %env, i64 880, !tcg.op !91
  %T84.envval45 = load <2 x i64>, ptr %T84.envptr44, align 16, !tbaa !4, !tcg.op !91
  store <2 x i64> %T84.envval45, ptr %v1.stack, align 16, !tbaa !0, !tcg.op !91
; ======== TCG [85] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2 ========
  %T85.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !92
  %T85.tmp7.ptr = inttoptr i64 %T85.tmp7 to ptr, !tcg.op !92
  %T85.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !92
  %T85.tmp8.trunc = trunc i64 %T85.tmp8 to i8, !tcg.op !92
  store atomic i8 %T85.tmp8.trunc, ptr %T85.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !92
; ======== TCG [86] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2 ========
  %T86.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !93
  %T86.tmp7.ptr = inttoptr i64 %T86.tmp7 to ptr, !tcg.op !93
  %T86.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !93
  %T86.tmp8.trunc = trunc i64 %T86.tmp8 to i8, !tcg.op !93
  store atomic i8 %T86.tmp8.trunc, ptr %T86.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !93
; ======== TCG [87] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2 ========
  %T87.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !94
  %T87.tmp7.ptr = inttoptr i64 %T87.tmp7 to ptr, !tcg.op !94
  %T87.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !94
  %T87.tmp8.trunc = trunc i64 %T87.tmp8 to i16, !tcg.op !94
  %T87.tmp7.align_check = and i64 %T87.tmp7, 1, !tcg.op !94
  %T87.addr_al = icmp eq i64 %T87.tmp7.align_check, 0, !tcg.op !94
  br i1 %T87.addr_al, label %T87.al, label %T87.unal, !tcg.op !94

T87.al:                                           ; preds = %T58.merge
  store atomic i16 %T87.tmp8.trunc, ptr %T87.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !94
  br label %T87.merge, !tcg.op !94

T87.unal:                                         ; preds = %T58.merge
  store i16 %T87.tmp8.trunc, ptr %T87.tmp7.ptr, align 1, !tbaa !24, !tcg.op !94
  br label %T87.merge, !tcg.op !94

T87.merge:                                        ; preds = %T87.unal, %T87.al
; ======== TCG [88] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2 ========
  %T88.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !95
  %T88.tmp7.ptr = inttoptr i64 %T88.tmp7 to ptr, !tcg.op !95
  %T88.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !95
  %T88.tmp8.trunc = trunc i64 %T88.tmp8 to i16, !tcg.op !95
  %T88.tmp7.align_check = and i64 %T88.tmp7, 1, !tcg.op !95
  %T88.addr_al = icmp eq i64 %T88.tmp7.align_check, 0, !tcg.op !95
  br i1 %T88.addr_al, label %T88.al, label %T88.unal, !tcg.op !95

T88.al:                                           ; preds = %T87.merge
  store atomic i16 %T88.tmp8.trunc, ptr %T88.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !95
  br label %T88.merge, !tcg.op !95

T88.unal:                                         ; preds = %T87.merge
  store i16 %T88.tmp8.trunc, ptr %T88.tmp7.ptr, align 1, !tbaa !24, !tcg.op !95
  br label %T88.merge, !tcg.op !95

T88.merge:                                        ; preds = %T88.unal, %T88.al
; ======== TCG [89] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2 ========
  %T89.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !96
  %T89.tmp7.ptr = inttoptr i64 %T89.tmp7 to ptr, !tcg.op !96
  %T89.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !96
  %T89.tmp8.trunc = trunc i64 %T89.tmp8 to i32, !tcg.op !96
  %T89.tmp7.align_check = and i64 %T89.tmp7, 3, !tcg.op !96
  %T89.addr_al = icmp eq i64 %T89.tmp7.align_check, 0, !tcg.op !96
  br i1 %T89.addr_al, label %T89.al, label %T89.unal, !tcg.op !96

T89.al:                                           ; preds = %T88.merge
  store atomic i32 %T89.tmp8.trunc, ptr %T89.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !96
  br label %T89.merge, !tcg.op !96

T89.unal:                                         ; preds = %T88.merge
  store i32 %T89.tmp8.trunc, ptr %T89.tmp7.ptr, align 1, !tbaa !24, !tcg.op !96
  br label %T89.merge, !tcg.op !96

T89.merge:                                        ; preds = %T89.unal, %T89.al
; ======== TCG [90] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2 ========
  %T90.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !97
  %T90.tmp7.ptr = inttoptr i64 %T90.tmp7 to ptr, !tcg.op !97
  %T90.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !97
  %T90.tmp8.trunc = trunc i64 %T90.tmp8 to i32, !tcg.op !97
  %T90.tmp7.align_check = and i64 %T90.tmp7, 3, !tcg.op !97
  %T90.addr_al = icmp eq i64 %T90.tmp7.align_check, 0, !tcg.op !97
  br i1 %T90.addr_al, label %T90.al, label %T90.unal, !tcg.op !97

T90.al:                                           ; preds = %T89.merge
  store atomic i32 %T90.tmp8.trunc, ptr %T90.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !97
  br label %T90.merge, !tcg.op !97

T90.unal:                                         ; preds = %T89.merge
  store i32 %T90.tmp8.trunc, ptr %T90.tmp7.ptr, align 1, !tbaa !24, !tcg.op !97
  br label %T90.merge, !tcg.op !97

T90.merge:                                        ; preds = %T90.unal, %T90.al
; ======== TCG [91] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T91.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !98
  %T91.tmp7.ptr = inttoptr i64 %T91.tmp7 to ptr, !tcg.op !98
  %T91.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !98
  %T91.tmp7.align_check = and i64 %T91.tmp7, 7, !tcg.op !98
  %T91.addr_al = icmp eq i64 %T91.tmp7.align_check, 0, !tcg.op !98
  br i1 %T91.addr_al, label %T91.al, label %T91.unal, !tcg.op !98

T91.al:                                           ; preds = %T90.merge
  store atomic i64 %T91.tmp8, ptr %T91.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !98
  br label %T91.merge, !tcg.op !98

T91.unal:                                         ; preds = %T90.merge
  store i64 %T91.tmp8, ptr %T91.tmp7.ptr, align 1, !tbaa !24, !tcg.op !98
  br label %T91.merge, !tcg.op !98

T91.merge:                                        ; preds = %T91.unal, %T91.al
; ======== TCG [92] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC1B,0x2 ========
  %T92.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !99
  %T92.tmp7.ptr = inttoptr i64 %T92.tmp7 to ptr, !tcg.op !99
  %T92.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !99
  %T92.tmp8.trunc = trunc i64 %T92.tmp8 to i8, !tcg.op !99
  store atomic i8 %T92.tmp8.trunc, ptr %T92.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !99
; ======== TCG [93] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC1B,0x2 ========
  %T93.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !100
  %T93.tmp7.ptr = inttoptr i64 %T93.tmp7 to ptr, !tcg.op !100
  %T93.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !100
  %T93.tmp8.trunc = trunc i64 %T93.tmp8 to i8, !tcg.op !100
  store atomic i8 %T93.tmp8.trunc, ptr %T93.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !100
; ======== TCG [94] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC2B,0x2 ========
  %T94.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !101
  %T94.tmp7.ptr = inttoptr i64 %T94.tmp7 to ptr, !tcg.op !101
  %T94.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !101
  %T94.tmp8.trunc = trunc i64 %T94.tmp8 to i16, !tcg.op !101
  store atomic i16 %T94.tmp8.trunc, ptr %T94.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !101
; ======== TCG [95] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC2B,0x2 ========
  %T95.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !102
  %T95.tmp7.ptr = inttoptr i64 %T95.tmp7 to ptr, !tcg.op !102
  %T95.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !102
  %T95.tmp8.trunc = trunc i64 %T95.tmp8 to i16, !tcg.op !102
  store atomic i16 %T95.tmp8.trunc, ptr %T95.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !102
; ======== TCG [96] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2 ========
  %T96.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !103
  %T96.tmp7.ptr = inttoptr i64 %T96.tmp7 to ptr, !tcg.op !103
  %T96.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !103
  %T96.tmp8.trunc = trunc i64 %T96.tmp8 to i32, !tcg.op !103
  store atomic i32 %T96.tmp8.trunc, ptr %T96.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !103
; ======== TCG [97] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC4B,0x2 ========
  %T97.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !104
  %T97.tmp7.ptr = inttoptr i64 %T97.tmp7 to ptr, !tcg.op !104
  %T97.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !104
  %T97.tmp8.trunc = trunc i64 %T97.tmp8 to i32, !tcg.op !104
  store atomic i32 %T97.tmp8.trunc, ptr %T97.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !104
; ======== TCG [98] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T98.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !105
  %T98.tmp7.ptr = inttoptr i64 %T98.tmp7 to ptr, !tcg.op !105
  %T98.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !105
  store atomic i64 %T98.tmp8, ptr %T98.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !105
; ======== TCG [99] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_2:ZERO:SRC8B,0x2 ========
  %T99.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !106
  %T99.tmp7.ptr = inttoptr i64 %T99.tmp7 to ptr, !tcg.op !106
  %T99.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !106
  %T99.tmp7.align_check = and i64 %T99.tmp7, 7, !tcg.op !106
  %T99.addr_al = icmp eq i64 %T99.tmp7.align_check, 0, !tcg.op !106
  br i1 %T99.addr_al, label %T99.al, label %T99.unal, !tcg.op !106

T99.al:                                           ; preds = %T91.merge
  store atomic i64 %T99.tmp8, ptr %T99.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !106
  br label %T99.merge, !tcg.op !106

T99.unal:                                         ; preds = %T91.merge
  store i64 %T99.tmp8, ptr %T99.tmp7.ptr, align 1, !tbaa !24, !tcg.op !106
  br label %T99.merge, !tcg.op !106

T99.merge:                                        ; preds = %T99.unal, %T99.al
; ======== TCG [100] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_4:ZERO:SRC8B,0x2 ========
  %T100.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !107
  %T100.tmp7.ptr = inttoptr i64 %T100.tmp7 to ptr, !tcg.op !107
  %T100.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !107
  %T100.tmp7.align_check = and i64 %T100.tmp7, 7, !tcg.op !107
  %T100.addr_al = icmp eq i64 %T100.tmp7.align_check, 0, !tcg.op !107
  br i1 %T100.addr_al, label %T100.al, label %T100.unal, !tcg.op !107

T100.al:                                          ; preds = %T99.merge
  store atomic i64 %T100.tmp8, ptr %T100.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !107
  br label %T100.merge, !tcg.op !107

T100.unal:                                        ; preds = %T99.merge
  store i64 %T100.tmp8, ptr %T100.tmp7.ptr, align 1, !tbaa !24, !tcg.op !107
  br label %T100.merge, !tcg.op !107

T100.merge:                                       ; preds = %T100.unal, %T100.al
; ======== TCG [101] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B,0x2 ========
  %T101.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !108
  %T101.tmp7.ptr = inttoptr i64 %T101.tmp7 to ptr, !tcg.op !108
  %T101.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !108
  store atomic i64 %T101.tmp8, ptr %T101.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !108
; ======== TCG [102] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B,0x2 ========
  %T102.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !109
  %T102.tmp7.ptr = inttoptr i64 %T102.tmp7 to ptr, !tcg.op !109
  %T102.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !109
  store atomic i64 %T102.tmp8, ptr %T102.tmp7.ptr monotonic, align 16, !tbaa !24, !tcg.op !109
; ======== TCG [103] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_32:ZERO:SRC8B,0x2 ========
  %T103.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !110
  %T103.tmp7.ptr = inttoptr i64 %T103.tmp7 to ptr, !tcg.op !110
  %T103.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !110
  store atomic i64 %T103.tmp8, ptr %T103.tmp7.ptr monotonic, align 32, !tbaa !24, !tcg.op !110
; ======== TCG [104] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_64:ZERO:SRC8B,0x2 ========
  %T104.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !111
  %T104.tmp7.ptr = inttoptr i64 %T104.tmp7 to ptr, !tcg.op !111
  %T104.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !111
  store atomic i64 %T104.tmp8, ptr %T104.tmp7.ptr monotonic, align 64, !tbaa !24, !tcg.op !111
; ======== TCG [105] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2 ========
  %T105.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !112
  %T105.tmp7.ptr = inttoptr i64 %T105.tmp7 to ptr, !tcg.op !112
  %T105.tmp9 = load i32, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !112
  %T105.tmp9.trunc = trunc i32 %T105.tmp9 to i8, !tcg.op !112
  store atomic i8 %T105.tmp9.trunc, ptr %T105.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !112
; ======== TCG [106] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2 ========
  %T106.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !113
  %T106.tmp7.ptr = inttoptr i64 %T106.tmp7 to ptr, !tcg.op !113
  %T106.tmp9 = load i32, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !113
  %T106.tmp9.trunc = trunc i32 %T106.tmp9 to i8, !tcg.op !113
  store atomic i8 %T106.tmp9.trunc, ptr %T106.tmp7.ptr monotonic, align 1, !tbaa !24, !tcg.op !113
; ======== TCG [107] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2 ========
  %T107.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !114
  %T107.tmp7.ptr = inttoptr i64 %T107.tmp7 to ptr, !tcg.op !114
  %T107.tmp9 = load i32, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !114
  %T107.tmp9.trunc = trunc i32 %T107.tmp9 to i16, !tcg.op !114
  %T107.tmp7.align_check = and i64 %T107.tmp7, 1, !tcg.op !114
  %T107.addr_al = icmp eq i64 %T107.tmp7.align_check, 0, !tcg.op !114
  br i1 %T107.addr_al, label %T107.al, label %T107.unal, !tcg.op !114

T107.al:                                          ; preds = %T100.merge
  store atomic i16 %T107.tmp9.trunc, ptr %T107.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !114
  br label %T107.merge, !tcg.op !114

T107.unal:                                        ; preds = %T100.merge
  store i16 %T107.tmp9.trunc, ptr %T107.tmp7.ptr, align 1, !tbaa !24, !tcg.op !114
  br label %T107.merge, !tcg.op !114

T107.merge:                                       ; preds = %T107.unal, %T107.al
; ======== TCG [108] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2 ========
  %T108.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !115
  %T108.tmp7.ptr = inttoptr i64 %T108.tmp7 to ptr, !tcg.op !115
  %T108.tmp9 = load i32, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !115
  %T108.tmp9.trunc = trunc i32 %T108.tmp9 to i16, !tcg.op !115
  %T108.tmp7.align_check = and i64 %T108.tmp7, 1, !tcg.op !115
  %T108.addr_al = icmp eq i64 %T108.tmp7.align_check, 0, !tcg.op !115
  br i1 %T108.addr_al, label %T108.al, label %T108.unal, !tcg.op !115

T108.al:                                          ; preds = %T107.merge
  store atomic i16 %T108.tmp9.trunc, ptr %T108.tmp7.ptr monotonic, align 2, !tbaa !24, !tcg.op !115
  br label %T108.merge, !tcg.op !115

T108.unal:                                        ; preds = %T107.merge
  store i16 %T108.tmp9.trunc, ptr %T108.tmp7.ptr, align 1, !tbaa !24, !tcg.op !115
  br label %T108.merge, !tcg.op !115

T108.merge:                                       ; preds = %T108.unal, %T108.al
; ======== TCG [109] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2 ========
  %T109.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !116
  %T109.tmp7.ptr = inttoptr i64 %T109.tmp7 to ptr, !tcg.op !116
  %T109.tmp9 = load i32, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !116
  %T109.tmp7.align_check = and i64 %T109.tmp7, 3, !tcg.op !116
  %T109.addr_al = icmp eq i64 %T109.tmp7.align_check, 0, !tcg.op !116
  br i1 %T109.addr_al, label %T109.al, label %T109.unal, !tcg.op !116

T109.al:                                          ; preds = %T108.merge
  store atomic i32 %T109.tmp9, ptr %T109.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !116
  br label %T109.merge, !tcg.op !116

T109.unal:                                        ; preds = %T108.merge
  store i32 %T109.tmp9, ptr %T109.tmp7.ptr, align 1, !tbaa !24, !tcg.op !116
  br label %T109.merge, !tcg.op !116

T109.merge:                                       ; preds = %T109.unal, %T109.al
; ======== TCG [110] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2 ========
  %T110.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !117
  %T110.tmp7.ptr = inttoptr i64 %T110.tmp7 to ptr, !tcg.op !117
  %T110.tmp9 = load i32, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !117
  %T110.tmp7.align_check = and i64 %T110.tmp7, 3, !tcg.op !117
  %T110.addr_al = icmp eq i64 %T110.tmp7.align_check, 0, !tcg.op !117
  br i1 %T110.addr_al, label %T110.al, label %T110.unal, !tcg.op !117

T110.al:                                          ; preds = %T109.merge
  store atomic i32 %T110.tmp9, ptr %T110.tmp7.ptr monotonic, align 4, !tbaa !24, !tcg.op !117
  br label %T110.merge, !tcg.op !117

T110.unal:                                        ; preds = %T109.merge
  store i32 %T110.tmp9, ptr %T110.tmp7.ptr, align 1, !tbaa !24, !tcg.op !117
  br label %T110.merge, !tcg.op !117

T110.merge:                                       ; preds = %T110.unal, %T110.al
; ======== TCG [111] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T111.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !118
  %T111.tmp7.ptr = inttoptr i64 %T111.tmp7 to ptr, !tcg.op !118
  %T111.tmp9 = load i32, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !118
  %T111.tmp9.zext = zext i32 %T111.tmp9 to i64, !tcg.op !118
  %T111.tmp7.align_check = and i64 %T111.tmp7, 7, !tcg.op !118
  %T111.addr_al = icmp eq i64 %T111.tmp7.align_check, 0, !tcg.op !118
  br i1 %T111.addr_al, label %T111.al, label %T111.unal, !tcg.op !118

T111.al:                                          ; preds = %T110.merge
  store atomic i64 %T111.tmp9.zext, ptr %T111.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !118
  br label %T111.merge, !tcg.op !118

T111.unal:                                        ; preds = %T110.merge
  store i64 %T111.tmp9.zext, ptr %T111.tmp7.ptr, align 1, !tbaa !24, !tcg.op !118
  br label %T111.merge, !tcg.op !118

T111.merge:                                       ; preds = %T111.unal, %T111.al
; ======== TCG [112] qemu_st_i64 t8,t7,attr-stg:ATOM_NONE:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T112.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !119
  %T112.tmp7.ptr = inttoptr i64 %T112.tmp7 to ptr, !tcg.op !119
  %T112.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !119
  store i64 %T112.tmp8, ptr %T112.tmp7.ptr, align 8, !tbaa !24, !tcg.op !119
; ======== TCG [113] qemu_st_i64 t8,t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T113.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !120
  %T113.tmp7.ptr = inttoptr i64 %T113.tmp7 to ptr, !tcg.op !120
  %T113.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !120
  store i64 %T113.tmp8, ptr %T113.tmp7.ptr, align 1, !tbaa !24, !tcg.op !120
; ======== TCG [114] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T114.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !121
  %T114.tmp7.ptr = inttoptr i64 %T114.tmp7 to ptr, !tcg.op !121
  %T114.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !121
  store atomic i64 %T114.tmp8, ptr %T114.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !121
; ======== TCG [115] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T115.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !122
  %T115.tmp7.ptr = inttoptr i64 %T115.tmp7 to ptr, !tcg.op !122
  %T115.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !122
  %T115.tmp7.align_check = and i64 %T115.tmp7, 7, !tcg.op !122
  %T115.addr_al = icmp eq i64 %T115.tmp7.align_check, 0, !tcg.op !122
  br i1 %T115.addr_al, label %T115.al, label %T115.unal, !tcg.op !122

T115.al:                                          ; preds = %T111.merge
  store atomic i64 %T115.tmp8, ptr %T115.tmp7.ptr monotonic, align 8, !tbaa !24, !tcg.op !122
  br label %T115.merge, !tcg.op !122

T115.unal:                                        ; preds = %T111.merge
  store i64 %T115.tmp8, ptr %T115.tmp7.ptr, align 1, !tbaa !24, !tcg.op !122
  br label %T115.merge, !tcg.op !122

T115.merge:                                       ; preds = %T115.unal, %T115.al
; ======== TCG [116] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2 ========
  %T116.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !123
  %T116.tmp7.ptr = inttoptr i64 %T116.tmp7 to ptr, !tcg.op !123
  %T116.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !123
  %T116.tmp7.ptr_half_0 = inttoptr i64 %T116.tmp7 to ptr, !tcg.op !123
  %T116.tmp7.addr_half_1_val = add i64 %T116.tmp7, 4, !tcg.op !123
  %T116.tmp7.ptr_half_1 = inttoptr i64 %T116.tmp7.addr_half_1_val to ptr, !tcg.op !123
  %T116.tmp8.lo = trunc i64 %T116.tmp8 to i32, !tcg.op !123
  %T116.tmp8.sh = lshr i64 %T116.tmp8, 32, !tcg.op !123
  %T116.tmp8.hi = trunc i64 %T116.tmp8.sh to i32, !tcg.op !123
  store atomic i32 %T116.tmp8.lo, ptr %T116.tmp7.ptr_half_0 monotonic, align 8, !tbaa !24, !tcg.op !123
  store atomic i32 %T116.tmp8.hi, ptr %T116.tmp7.ptr_half_1 monotonic, align 4, !tbaa !24, !tcg.op !123
; ======== TCG [117] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC8B,0x2 ========
  %T117.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !124
  %T117.tmp7.ptr = inttoptr i64 %T117.tmp7 to ptr, !tcg.op !124
  %T117.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !124
  %T117.tmp7.ptr_half_0 = inttoptr i64 %T117.tmp7 to ptr, !tcg.op !124
  %T117.tmp7.addr_half_1_val = add i64 %T117.tmp7, 4, !tcg.op !124
  %T117.tmp7.ptr_half_1 = inttoptr i64 %T117.tmp7.addr_half_1_val to ptr, !tcg.op !124
  %T117.tmp7.align_check = and i64 %T117.tmp7, 3, !tcg.op !124
  %T117.addr_al = icmp eq i64 %T117.tmp7.align_check, 0, !tcg.op !124
  br i1 %T117.addr_al, label %T117.al, label %T117.unal, !tcg.op !124

T117.al:                                          ; preds = %T115.merge
  %T117.tmp8.lo = trunc i64 %T117.tmp8 to i32, !tcg.op !124
  %T117.tmp8.sh = lshr i64 %T117.tmp8, 32, !tcg.op !124
  %T117.tmp8.hi = trunc i64 %T117.tmp8.sh to i32, !tcg.op !124
  store atomic i32 %T117.tmp8.lo, ptr %T117.tmp7.ptr_half_0 monotonic, align 4, !tbaa !24, !tcg.op !124
  store atomic i32 %T117.tmp8.hi, ptr %T117.tmp7.ptr_half_1 monotonic, align 4, !tbaa !24, !tcg.op !124
  br label %T117.merge, !tcg.op !124

T117.unal:                                        ; preds = %T115.merge
  store i64 %T117.tmp8, ptr %T117.tmp7.ptr, align 1, !tbaa !24, !tcg.op !124
  br label %T117.merge, !tcg.op !124

T117.merge:                                       ; preds = %T117.unal, %T117.al
; ======== TCG [118] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2 ========
  %T118.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !125
  %T118.tmp7.ptr = inttoptr i64 %T118.tmp7 to ptr, !tcg.op !125
  %T118.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !125
  %T118.tmp8.trunc = trunc i64 %T118.tmp8 to i32, !tcg.op !125
  %T118.tmp7.ptr_half_0 = inttoptr i64 %T118.tmp7 to ptr, !tcg.op !125
  %T118.tmp7.addr_half_1_val = add i64 %T118.tmp7, 2, !tcg.op !125
  %T118.tmp7.ptr_half_1 = inttoptr i64 %T118.tmp7.addr_half_1_val to ptr, !tcg.op !125
  %T118.tmp8.trunc.lo = trunc i32 %T118.tmp8.trunc to i16, !tcg.op !125
  %T118.tmp8.trunc.sh = lshr i32 %T118.tmp8.trunc, 16, !tcg.op !125
  %T118.tmp8.trunc.hi = trunc i32 %T118.tmp8.trunc.sh to i16, !tcg.op !125
  store atomic i16 %T118.tmp8.trunc.lo, ptr %T118.tmp7.ptr_half_0 monotonic, align 4, !tbaa !24, !tcg.op !125
  store atomic i16 %T118.tmp8.trunc.hi, ptr %T118.tmp7.ptr_half_1 monotonic, align 2, !tbaa !24, !tcg.op !125
; ======== TCG [119] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:SIGN:SRC4B,0x2 ========
  %T119.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !126
  %T119.tmp7.ptr = inttoptr i64 %T119.tmp7 to ptr, !tcg.op !126
  %T119.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !126
  %T119.tmp8.trunc = trunc i64 %T119.tmp8 to i32, !tcg.op !126
  %T119.tmp7.ptr_half_0 = inttoptr i64 %T119.tmp7 to ptr, !tcg.op !126
  %T119.tmp7.addr_half_1_val = add i64 %T119.tmp7, 2, !tcg.op !126
  %T119.tmp7.ptr_half_1 = inttoptr i64 %T119.tmp7.addr_half_1_val to ptr, !tcg.op !126
  %T119.tmp7.align_check = and i64 %T119.tmp7, 1, !tcg.op !126
  %T119.addr_al = icmp eq i64 %T119.tmp7.align_check, 0, !tcg.op !126
  br i1 %T119.addr_al, label %T119.al, label %T119.unal, !tcg.op !126

T119.al:                                          ; preds = %T117.merge
  %T119.tmp8.trunc.lo = trunc i32 %T119.tmp8.trunc to i16, !tcg.op !126
  %T119.tmp8.trunc.sh = lshr i32 %T119.tmp8.trunc, 16, !tcg.op !126
  %T119.tmp8.trunc.hi = trunc i32 %T119.tmp8.trunc.sh to i16, !tcg.op !126
  store atomic i16 %T119.tmp8.trunc.lo, ptr %T119.tmp7.ptr_half_0 monotonic, align 2, !tbaa !24, !tcg.op !126
  store atomic i16 %T119.tmp8.trunc.hi, ptr %T119.tmp7.ptr_half_1 monotonic, align 2, !tbaa !24, !tcg.op !126
  br label %T119.merge, !tcg.op !126

T119.unal:                                        ; preds = %T117.merge
  store i32 %T119.tmp8.trunc, ptr %T119.tmp7.ptr, align 1, !tbaa !24, !tcg.op !126
  br label %T119.merge, !tcg.op !126

T119.merge:                                       ; preds = %T119.unal, %T119.al
; ======== TCG [120] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC16B,0x2 ========
  %T120.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !127
  %T120.tmp7.ptr = inttoptr i64 %T120.tmp7 to ptr, !tcg.op !127
  %T120.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !127
  %T120.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !127
  %T120.val_lo = zext i64 %T120.tmp10 to i128, !tcg.op !127
  %T120.val_hi = zext i64 %T120.tmp11 to i128, !tcg.op !127
  %T120.hi_shift = shl i128 %T120.val_hi, 64, !tcg.op !127
  %T120.val = or i128 %T120.val_lo, %T120.hi_shift, !tcg.op !127
  store i128 %T120.val, ptr %T120.tmp7.ptr, align 1, !tbaa !24, !tcg.op !127
; ======== TCG [121] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_NONE:ALIGN_16:ZERO:SRC16B,0x2 ========
  %T121.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !128
  %T121.tmp7.ptr = inttoptr i64 %T121.tmp7 to ptr, !tcg.op !128
  %T121.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !128
  %T121.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !128
  %T121.val_lo = zext i64 %T121.tmp10 to i128, !tcg.op !128
  %T121.val_hi = zext i64 %T121.tmp11 to i128, !tcg.op !128
  %T121.hi_shift = shl i128 %T121.val_hi, 64, !tcg.op !128
  %T121.val = or i128 %T121.val_lo, %T121.hi_shift, !tcg.op !128
  store i128 %T121.val, ptr %T121.tmp7.ptr, align 16, !tbaa !24, !tcg.op !128
; ======== TCG [122] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC16B,0x2 ========
  %T122.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !129
  %T122.tmp7.ptr = inttoptr i64 %T122.tmp7 to ptr, !tcg.op !129
  %T122.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !129
  %T122.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !129
  %T122.tmp7.align_check = and i64 %T122.tmp7, 15, !tcg.op !129
  %T122.addr_al16 = icmp eq i64 %T122.tmp7.align_check, 0, !tcg.op !129
  br i1 %T122.addr_al16, label %T122.al16, label %T122.unal, !tcg.op !129

T122.al16:                                        ; preds = %T119.merge
  %T122.val_lo = zext i64 %T122.tmp10 to i128, !tcg.op !129
  %T122.val_hi = zext i64 %T122.tmp11 to i128, !tcg.op !129
  %T122.hi_shift = shl i128 %T122.val_hi, 64, !tcg.op !129
  %T122.val = or i128 %T122.val_lo, %T122.hi_shift, !tcg.op !129
  store atomic i128 %T122.val, ptr %T122.tmp7.ptr monotonic, align 16, !tbaa !24, !tcg.op !129
  br label %T122.merge, !tcg.op !129

T122.unal:                                        ; preds = %T119.merge
  %T122.val_lo46 = zext i64 %T122.tmp10 to i128, !tcg.op !129
  %T122.val_hi47 = zext i64 %T122.tmp11 to i128, !tcg.op !129
  %T122.hi_shift48 = shl i128 %T122.val_hi47, 64, !tcg.op !129
  %T122.val49 = or i128 %T122.val_lo46, %T122.hi_shift48, !tcg.op !129
  store i128 %T122.val49, ptr %T122.tmp7.ptr, align 1, !tbaa !24, !tcg.op !129
  br label %T122.merge, !tcg.op !129

T122.merge:                                       ; preds = %T122.unal, %T122.al16
; ======== TCG [123] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC16B,0x2 ========
  %T123.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !130
  %T123.tmp7.ptr = inttoptr i64 %T123.tmp7 to ptr, !tcg.op !130
  %T123.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !130
  %T123.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !130
  %T123.val_lo = zext i64 %T123.tmp10 to i128, !tcg.op !130
  %T123.val_hi = zext i64 %T123.tmp11 to i128, !tcg.op !130
  %T123.hi_shift = shl i128 %T123.val_hi, 64, !tcg.op !130
  %T123.val = or i128 %T123.val_lo, %T123.hi_shift, !tcg.op !130
  store atomic i128 %T123.val, ptr %T123.tmp7.ptr monotonic, align 16, !tbaa !24, !tcg.op !130
; ======== TCG [124] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC16B,0x2 ========
  %T124.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !131
  %T124.tmp7.ptr = inttoptr i64 %T124.tmp7 to ptr, !tcg.op !131
  %T124.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !131
  %T124.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !131
  %T124.tmp7.ptr_half_0 = inttoptr i64 %T124.tmp7 to ptr, !tcg.op !131
  %T124.tmp7.addr_half_1_val = add i64 %T124.tmp7, 8, !tcg.op !131
  %T124.tmp7.ptr_half_1 = inttoptr i64 %T124.tmp7.addr_half_1_val to ptr, !tcg.op !131
  %T124.tmp7.align_check = and i64 %T124.tmp7, 7, !tcg.op !131
  %T124.addr_al = icmp eq i64 %T124.tmp7.align_check, 0, !tcg.op !131
  br i1 %T124.addr_al, label %T124.al, label %T124.unal, !tcg.op !131

T124.al:                                          ; preds = %T122.merge
  store atomic i64 %T124.tmp10, ptr %T124.tmp7.ptr_half_0 monotonic, align 8, !tbaa !24, !tcg.op !131
  store atomic i64 %T124.tmp11, ptr %T124.tmp7.ptr_half_1 monotonic, align 8, !tbaa !24, !tcg.op !131
  br label %T124.merge, !tcg.op !131

T124.unal:                                        ; preds = %T122.merge
  %T124.val_lo = zext i64 %T124.tmp10 to i128, !tcg.op !131
  %T124.val_hi = zext i64 %T124.tmp11 to i128, !tcg.op !131
  %T124.hi_shift = shl i128 %T124.val_hi, 64, !tcg.op !131
  %T124.val = or i128 %T124.val_lo, %T124.hi_shift, !tcg.op !131
  store i128 %T124.val, ptr %T124.tmp7.ptr, align 1, !tbaa !24, !tcg.op !131
  br label %T124.merge, !tcg.op !131

T124.merge:                                       ; preds = %T124.unal, %T124.al
; ======== TCG [125] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_16:ZERO:SRC16B,0x2 ========
  %T125.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !132
  %T125.tmp7.ptr = inttoptr i64 %T125.tmp7 to ptr, !tcg.op !132
  %T125.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !132
  %T125.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !132
  %T125.tmp7.ptr_half_0 = inttoptr i64 %T125.tmp7 to ptr, !tcg.op !132
  %T125.tmp7.addr_half_1_val = add i64 %T125.tmp7, 8, !tcg.op !132
  %T125.tmp7.ptr_half_1 = inttoptr i64 %T125.tmp7.addr_half_1_val to ptr, !tcg.op !132
  store atomic i64 %T125.tmp10, ptr %T125.tmp7.ptr_half_0 monotonic, align 16, !tbaa !24, !tcg.op !132
  store atomic i64 %T125.tmp11, ptr %T125.tmp7.ptr_half_1 monotonic, align 8, !tbaa !24, !tcg.op !132
}

attributes #0 = { noinline nounwind "target-features"="+neon,+crypto,-outline-atomics" }

!0 = !{!1, !1, i64 0}
!1 = !{!"SpillSlo", !2}
!2 = !{!"Root"}
!3 = !{!"[0] ld8u_i32 [t0],env:0xab"}
!4 = !{!5, !5, i64 0}
!5 = !{!"CPUState", !2}
!6 = !{!"[1] ld8u_i64 [t0],env:0xac"}
!7 = !{!"[2] ld16u_i32 [t0],env:0xab"}
!8 = !{!"[3] ld16u_i64 [t0],env:0xac"}
!9 = !{!"[4] ld32u_i64 [t0],env:0xac"}
!10 = !{!"[5] ld8s_i32 [t0],env:0xab"}
!11 = !{!"[6] ld8s_i64 [t0],env:0xac"}
!12 = !{!"[7] ld16s_i32 [t0],env:0xac"}
!13 = !{!"[8] ld16s_i64 [t0],env:0xac"}
!14 = !{!"[9] ld32s_i64 [t0],env:0xac"}
!15 = !{!"[10] ld32s_i64 [t2],v18,0x4"}
!16 = !{!"[11] ld_vec v128,e8,[t3],env:0xb60"}
!17 = !{!"[12] ld_i32 [t4],env:0xd0"}
!18 = !{!"[13] ld_i64 [t5],env:0x88"}
!19 = !{!"[14] ld_i64 [t6],v4"}
!20 = !{!"[15] ld_i64 [t6],v4:o4"}
!21 = !{!"[16] ld_i64 [t6],v4:o8"}
!22 = !{!"[17] add_i64 [t7],rsp,0x0"}
!23 = !{!"[18] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2"}
!24 = !{!25, !25, i64 0}
!25 = !{!"GuestMem", !2}
!26 = !{!"[19] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:INVALID_ALIGNMENT:ZERO:SRC1B,0x2"}
!27 = !{!"[20] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2"}
!28 = !{!"[21] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2"}
!29 = !{!"[22] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2"}
!30 = !{!"[23] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2"}
!31 = !{!"[24] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2"}
!32 = !{!"[25] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2"}
!33 = !{!"[26] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC1B,0x2"}
!34 = !{!"[27] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC1B,0x2"}
!35 = !{!"[28] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC2B,0x2"}
!36 = !{!"[29] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC2B,0x2"}
!37 = !{!"[30] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2"}
!38 = !{!"[31] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC4B,0x2"}
!39 = !{!"[32] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!40 = !{!"[33] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_2:ZERO:SRC8B,0x2"}
!41 = !{!"[34] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_4:ZERO:SRC8B,0x2"}
!42 = !{!"[35] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B,0x2"}
!43 = !{!"[36] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B,0x2"}
!44 = !{!"[37] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_32:ZERO:SRC8B,0x2"}
!45 = !{!"[38] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_64:ZERO:SRC8B,0x2"}
!46 = !{!"[39] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2"}
!47 = !{!"[40] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2"}
!48 = !{!"[41] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2"}
!49 = !{!"[42] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2"}
!50 = !{!"[43] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2"}
!51 = !{!"[44] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2"}
!52 = !{!"[45] qemu_ld_i32 [t9],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2"}
!53 = !{!"[46] qemu_ld_i64 [t8],t7,attr-stg:ATOM_NONE:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!54 = !{!"[47] qemu_ld_i64 [t8],t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC8B,0x2"}
!55 = !{!"[48] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!56 = !{!"[49] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2"}
!57 = !{!"[50] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!58 = !{!"[51] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC8B,0x2"}
!59 = !{!"[52] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2"}
!60 = !{!"[53] qemu_ld_i64 [t8],t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:SIGN:SRC4B,0x2"}
!61 = !{!"[54] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC16B,0x2"}
!62 = !{!"[55] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_NONE:ALIGN_16:ZERO:SRC16B,0x2"}
!63 = !{!"[56] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC16B,0x2"}
!64 = !{!"[57] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC16B,0x2"}
!65 = !{!"[58] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC16B,0x2"}
!66 = !{!"[59] qemu_ld2_i128 [t10],[t11],t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_16:ZERO:SRC16B,0x2"}
!67 = !{!"[60] st8_i32 t0,env:0xac"}
!68 = !{!"[61] st8_i64 t0,env:0xac"}
!69 = !{!"[62] st16_i32 t0,env:0xac"}
!70 = !{!"[63] st16_i64 t0,env:0xac"}
!71 = !{!"[64] st32_i64 t0,env:0xac"}
!72 = !{!"[65] st_i32 t0,env:0xac"}
!73 = !{!"[66] st_i64 t0,env:0xac"}
!74 = !{!"[67] st32_i64 t2,v18,0x4"}
!75 = !{!"[68] st32_i64 t2,v18,0x2"}
!76 = !{!"[69] add_vec v128,e64,[t12],v18,v18"}
!77 = !{!"[70] st_i64 t0,env"}
!78 = !{!"[71] st_i64 t0,env:0x1"}
!79 = !{!"[72] st_i32 t0,env"}
!80 = !{!"[73] st_i32 t0,env:0x5"}
!81 = !{!"[74] st32_i64 t2,v18"}
!82 = !{!"[75] st32_i64 t2,v18,0x1"}
!83 = !{!"[76] st32_i64 t2,v18,0x4"}
!84 = !{!"[77] st32_i64 t2,v18,0xd"}
!85 = !{!"[78] ld_vec v64,e32,[t13],v26"}
!86 = !{!"[79] ld_vec v128,e32,[t13],v26"}
!87 = !{!"[80] st_vec v64,e8,t13,v0"}
!88 = !{!"[81] ld_vec v128,e16,[t14],v26"}
!89 = !{!"[82] st_vec v64,e32,t14,v0"}
!90 = !{!"[83] st_vec v64,e8,t13,v0:o1"}
!91 = !{!"[84] st_vec v64,e8,t13,v0:o9"}
!92 = !{!"[85] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2"}
!93 = !{!"[86] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2"}
!94 = !{!"[87] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2"}
!95 = !{!"[88] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2"}
!96 = !{!"[89] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2"}
!97 = !{!"[90] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2"}
!98 = !{!"[91] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2"}
!99 = !{!"[92] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC1B,0x2"}
!100 = !{!"[93] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC1B,0x2"}
!101 = !{!"[94] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC2B,0x2"}
!102 = !{!"[95] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC2B,0x2"}
!103 = !{!"[96] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2"}
!104 = !{!"[97] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:SIGN:SRC4B,0x2"}
!105 = !{!"[98] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!106 = !{!"[99] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_2:ZERO:SRC8B,0x2"}
!107 = !{!"[100] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_4:ZERO:SRC8B,0x2"}
!108 = !{!"[101] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B,0x2"}
!109 = !{!"[102] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B,0x2"}
!110 = !{!"[103] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_32:ZERO:SRC8B,0x2"}
!111 = !{!"[104] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_64:ZERO:SRC8B,0x2"}
!112 = !{!"[105] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC1B,0x2"}
!113 = !{!"[106] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC1B,0x2"}
!114 = !{!"[107] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC2B,0x2"}
!115 = !{!"[108] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC2B,0x2"}
!116 = !{!"[109] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC4B,0x2"}
!117 = !{!"[110] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:SIGN:SRC4B,0x2"}
!118 = !{!"[111] qemu_st_i32 t9,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2"}
!119 = !{!"[112] qemu_st_i64 t8,t7,attr-stg:ATOM_NONE:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!120 = !{!"[113] qemu_st_i64 t8,t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC8B,0x2"}
!121 = !{!"[114] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!122 = !{!"[115] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC8B,0x2"}
!123 = !{!"[116] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC8B,0x2"}
!124 = !{!"[117] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC8B,0x2"}
!125 = !{!"[118] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_MEM_SIZE:ZERO:SRC4B,0x2"}
!126 = !{!"[119] qemu_st_i64 t8,t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:SIGN:SRC4B,0x2"}
!127 = !{!"[120] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_NONE:UNALIGNED:ZERO:SRC16B,0x2"}
!128 = !{!"[121] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_NONE:ALIGN_16:ZERO:SRC16B,0x2"}
!129 = !{!"[122] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN:UNALIGNED:ZERO:SRC16B,0x2"}
!130 = !{!"[123] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC16B,0x2"}
!131 = !{!"[124] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN_PAIR:UNALIGNED:ZERO:SRC16B,0x2"}
!132 = !{!"[125] qemu_st2_i128 t10,t11,t7,attr-stg:ATOM_IFALIGN_PAIR:ALIGN_16:ZERO:SRC16B,0x2"}
