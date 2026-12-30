; ModuleID = 'qemuaot'
source_filename = "qemuaot"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: noinline nounwind
define qemuaot void @Fx0(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu) #0 section ".text.Fx0" {
entry:
  %rax.stack = alloca i64, align 8
  store i64 %rax, ptr %rax.stack, align 8, !tbaa !0
  %rbx.stack = alloca i64, align 8
  store i64 %rbx, ptr %rbx.stack, align 8, !tbaa !0
  %rsp.stack = alloca i64, align 8
  store i64 %rsp, ptr %rsp.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca i64, align 8
  %tmp3.stack = alloca i64, align 8
  %tmp4.stack = alloca i64, align 8
  %tmp5.stack = alloca i64, align 8
  %tmp6.stack = alloca i64, align 8
  %tmp7.stack = alloca i64, align 8
  %tmp8.stack = alloca i64, align 8
  %tmp9.stack = alloca i64, align 8
  %tmp10.stack = alloca i64, align 8
  %tmp11.stack = alloca i64, align 8
  %tmp12.stack = alloca i64, align 8
  %tmp14.stack = alloca ptr, align 8
  %tmp15.stack = alloca i64, align 8
  %tmp16.stack = alloca i64, align 8
  %tmp17.stack = alloca i64, align 8
  %tmp18.stack = alloca i64, align 8
  %tmp19.stack = alloca ptr, align 8
  %tmp20.stack = alloca i64, align 8
  %tmp21.stack = alloca i64, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] mov_i64 [t0],0x42 ========
  store i64 66, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !3
; ======== TCG [1] mov_i64 [t1],0x42 ========
  store i64 66, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !4
; ======== TCG [2] add_i64 [t2],rsp,0xffffffffffffffc0 ========
  %T2.rsp = load i64, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !5
  %T2.out = add i64 %T2.rsp, -64, !tcg.op !5
  store i64 %T2.out, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !5
; ======== TCG [3] mov_i64 [t3],0x706050403020100 ========
  store i64 506097522914230528, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !6
; ======== TCG [4] mov_i64 [t4],0xf0e0d0c0b0a0908 ========
  store i64 1084818905618843912, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !7
; ======== TCG [5] mov_i64 [t5],0x1122334455667788 ========
  store i64 1234605616436508552, ptr %tmp5.stack, align 8, !tbaa !0, !tcg.op !8
; ======== TCG [6] mov_i64 [t6],0x99aabbccddeeff00 ========
  store i64 -7373874951294615808, ptr %tmp6.stack, align 8, !tbaa !0, !tcg.op !9
; ======== TCG [7] ld_i64 [t9],env:0xfffffffffffffff8 ========
  %T7.envptr = getelementptr i8, ptr %env, i64 -8, !tcg.op !10
  %T7.envval = load i64, ptr %T7.envptr, align 8, !tbaa !11, !tcg.op !10
  store i64 %T7.envval, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !10
; ======== TCG [8] sub_i64 [t10],t9,0x30 ========
  %T8.tmp9 = load i64, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !13
  %T8.out = sub i64 %T8.tmp9, 48, !tcg.op !13
  store i64 %T8.out, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !13
; ======== TCG [9] qemu_st_i64 t0,t10,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B ========
  %T9.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !14
  %T9.tmp10.ptr = inttoptr i64 %T9.tmp10 to ptr, !tcg.op !14
  %T9.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !14
  store atomic i64 %T9.tmp0, ptr %T9.tmp10.ptr monotonic, align 16, !tbaa !15, !tcg.op !14
; ======== TCG [10] sub_i64 [t10],t9,0x40 ========
  %T10.tmp9 = load i64, ptr %tmp9.stack, align 8, !tbaa !0, !tcg.op !17
  %T10.out = sub i64 %T10.tmp9, 64, !tcg.op !17
  store i64 %T10.out, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !17
; ======== TCG [11] qemu_st_i64 t1,t10,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B ========
  %T11.tmp10 = load i64, ptr %tmp10.stack, align 8, !tbaa !0, !tcg.op !18
  %T11.tmp10.ptr = inttoptr i64 %T11.tmp10 to ptr, !tcg.op !18
  %T11.tmp1 = load i64, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !18
  store atomic i64 %T11.tmp1, ptr %T11.tmp10.ptr monotonic, align 16, !tbaa !15, !tcg.op !18
; ======== TCG [12] func_addr t14,0x0,0x2 ========
  store ptr @trampoline_helper_atomic_cmpxchgo_le, ptr %tmp14.stack, align 8, !tbaa !0, !tcg.op !19
; ======== TCG [13] func_addr t19,0x0,0x1 ========
  store ptr @Fx0_1, ptr %tmp19.stack, align 8, !tbaa !0, !tcg.op !20
; ======== TCG [14] ld_i64 [t20],env:0xfffffffffffffff8 ========
  %T14.envptr = getelementptr i8, ptr %env, i64 -8, !tcg.op !21
  %T14.envval = load i64, ptr %T14.envptr, align 8, !tbaa !11, !tcg.op !21
  store i64 %T14.envval, ptr %tmp20.stack, align 8, !tbaa !0, !tcg.op !21
; ======== TCG [15] sub_i64 [t21],t20,0x10 ========
  %T15.tmp20 = load i64, ptr %tmp20.stack, align 8, !tbaa !0, !tcg.op !22
  %T15.out = sub i64 %T15.tmp20, 16, !tcg.op !22
  store i64 %T15.out, ptr %tmp21.stack, align 8, !tbaa !0, !tcg.op !22
; ======== TCG [16] qemu_st_i64 t6,t21,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B ========
  %T16.tmp21 = load i64, ptr %tmp21.stack, align 8, !tbaa !0, !tcg.op !23
  %T16.tmp21.ptr = inttoptr i64 %T16.tmp21 to ptr, !tcg.op !23
  %T16.tmp6 = load i64, ptr %tmp6.stack, align 8, !tbaa !0, !tcg.op !23
  store atomic i64 %T16.tmp6, ptr %T16.tmp21.ptr monotonic, align 16, !tbaa !15, !tcg.op !23
; ======== TCG [17] sub_i64 [t21],t20,0x20 ========
  %T17.tmp20 = load i64, ptr %tmp20.stack, align 8, !tbaa !0, !tcg.op !24
  %T17.out = sub i64 %T17.tmp20, 32, !tcg.op !24
  store i64 %T17.out, ptr %tmp21.stack, align 8, !tbaa !0, !tcg.op !24
; ======== TCG [18] qemu_st_i64 0x42,t21,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC4B ========
  %T18.tmp21 = load i64, ptr %tmp21.stack, align 8, !tbaa !0, !tcg.op !25
  %T18.tmp21.ptr = inttoptr i64 %T18.tmp21 to ptr, !tcg.op !25
  store atomic i32 66, ptr %T18.tmp21.ptr monotonic, align 16, !tbaa !15, !tcg.op !25
; ======== TCG [19] tail_call_qemuaot t14,env,t2,t3,t4,t5,t19 VEC_ARGS: ========
  %T19.loaded_fn = load ptr, ptr %tmp14.stack, align 8, !tcg.op !26
  %T19.rax.stack = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.rbx.stack = load i64, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.rsp.stack = load i64, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.env_val = ptrtoint ptr %env to i64, !tcg.op !26
  %T19.env_pointer = add i64 %T19.env_val, 0, !tcg.op !26
  %T19.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.tmp3 = load i64, ptr %tmp3.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.tmp4 = load i64, ptr %tmp4.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.tmp5 = load i64, ptr %tmp5.stack, align 8, !tbaa !0, !tcg.op !26
  %T19.tmp19 = load i64, ptr %tmp19.stack, align 8, !tbaa !0, !tcg.op !26
  tail call qemuaot void %T19.loaded_fn(i64 %T19.rax.stack, i64 %rcx, i64 %rdx, i64 %T19.rbx.stack, i64 %T19.rsp.stack, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu, i64 %T19.env_pointer, i64 %T19.tmp2, i64 %T19.tmp3, i64 %T19.tmp4, i64 %T19.tmp5, i64 %T19.tmp19), !tcg.op !26
  ret void, !tcg.op !26
}

; Function Attrs: noinline nounwind
define qemuaot void @trampoline_helper_atomic_cmpxchgo_le(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu, i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %nc) #0 section ".text.trampoline" {
entry:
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
  %rip.stack = alloca i64, align 8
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
  %rdx.stack = alloca i64, align 8
  %rcx.stack = alloca i64, align 8
  %rax.stack = alloca i64, align 8
  store i64 %rax, ptr %rax.stack, align 8, !tbaa !0
  %rbx.stack = alloca i64, align 8
  store i64 %rbx, ptr %rbx.stack, align 8, !tbaa !0
  %rsp.stack = alloca i64, align 8
  store i64 %rsp, ptr %rsp.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca i64, align 8
  %tmp3.stack = alloca i64, align 8
  %tmp4.stack = alloca i64, align 8
  %tmp5.stack = alloca i64, align 8
  %tmp6.stack = alloca i64, align 8
  %tmp7.stack = alloca i64, align 8
  %tmp8.stack = alloca i64, align 8
  %tmp9.stack = alloca i64, align 8
  %tmp10.stack = alloca i64, align 8
  %tmp11.stack = alloca i64, align 8
  %tmp12.stack = alloca i64, align 8
  %tmp15.stack = alloca i64, align 8
  %tmp16.stack = alloca i64, align 8
  %tmp17.stack = alloca i64, align 8
  %tmp18.stack = alloca i64, align 8
  %tmp20.stack = alloca i64, align 8
  %tmp21.stack = alloca i64, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] st_i64 rax,env ========
  %T0.rax = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !27
  %T0.envptr = getelementptr i8, ptr %env, i64 0, !tcg.op !27
  store i64 %T0.rax, ptr %T0.envptr, align 16, !tbaa !11, !tcg.op !27
; ======== TCG [1] st_i64 rcx,env:0x8 ========
  %T1.envptr = getelementptr i8, ptr %env, i64 8, !tcg.op !28
  store i64 %rcx, ptr %T1.envptr, align 8, !tbaa !11, !tcg.op !28
; ======== TCG [2] st_i64 rdx,env:0x10 ========
  %T2.envptr = getelementptr i8, ptr %env, i64 16, !tcg.op !29
  store i64 %rdx, ptr %T2.envptr, align 16, !tbaa !11, !tcg.op !29
; ======== TCG [3] st_i64 rbx,env:0x18 ========
  %T3.rbx = load i64, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !30
  %T3.envptr = getelementptr i8, ptr %env, i64 24, !tcg.op !30
  store i64 %T3.rbx, ptr %T3.envptr, align 8, !tbaa !11, !tcg.op !30
; ======== TCG [4] st_i64 rsp,env:0x20 ========
  %T4.rsp = load i64, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !31
  %T4.envptr = getelementptr i8, ptr %env, i64 32, !tcg.op !31
  store i64 %T4.rsp, ptr %T4.envptr, align 16, !tbaa !11, !tcg.op !31
; ======== TCG [5] st_i64 rbp,env:0x28 ========
  %T5.envptr = getelementptr i8, ptr %env, i64 40, !tcg.op !32
  store i64 %rbp, ptr %T5.envptr, align 8, !tbaa !11, !tcg.op !32
; ======== TCG [6] st_i64 rsi,env:0x30 ========
  %T6.envptr = getelementptr i8, ptr %env, i64 48, !tcg.op !33
  store i64 %rsi, ptr %T6.envptr, align 16, !tbaa !11, !tcg.op !33
; ======== TCG [7] st_i64 rdi,env:0x38 ========
  %T7.envptr = getelementptr i8, ptr %env, i64 56, !tcg.op !34
  store i64 %rdi, ptr %T7.envptr, align 8, !tbaa !11, !tcg.op !34
; ======== TCG [8] st_i64 r8,env:0x40 ========
  %T8.envptr = getelementptr i8, ptr %env, i64 64, !tcg.op !35
  store i64 %r8, ptr %T8.envptr, align 16, !tbaa !11, !tcg.op !35
; ======== TCG [9] st_i64 r9,env:0x48 ========
  %T9.envptr = getelementptr i8, ptr %env, i64 72, !tcg.op !36
  store i64 %r9, ptr %T9.envptr, align 8, !tbaa !11, !tcg.op !36
; ======== TCG [10] st_i64 r10,env:0x50 ========
  %T10.envptr = getelementptr i8, ptr %env, i64 80, !tcg.op !37
  store i64 %r10, ptr %T10.envptr, align 16, !tbaa !11, !tcg.op !37
; ======== TCG [11] st_i64 r11,env:0x58 ========
  %T11.envptr = getelementptr i8, ptr %env, i64 88, !tcg.op !38
  store i64 %r11, ptr %T11.envptr, align 8, !tbaa !11, !tcg.op !38
; ======== TCG [12] st_i64 r12,env:0x60 ========
  %T12.envptr = getelementptr i8, ptr %env, i64 96, !tcg.op !39
  store i64 %r12, ptr %T12.envptr, align 16, !tbaa !11, !tcg.op !39
; ======== TCG [13] st_i64 r13,env:0x68 ========
  %T13.envptr = getelementptr i8, ptr %env, i64 104, !tcg.op !40
  store i64 %r13, ptr %T13.envptr, align 8, !tbaa !11, !tcg.op !40
; ======== TCG [14] st_i64 r14,env:0x70 ========
  %T14.envptr = getelementptr i8, ptr %env, i64 112, !tcg.op !41
  store i64 %r14, ptr %T14.envptr, align 16, !tbaa !11, !tcg.op !41
; ======== TCG [15] st_i64 r15,env:0x78 ========
  %T15.envptr = getelementptr i8, ptr %env, i64 120, !tcg.op !42
  store i64 %r15, ptr %T15.envptr, align 8, !tbaa !11, !tcg.op !42
; ======== TCG [16] st_i64 cc_src,env:0x98 ========
  %T16.envptr = getelementptr i8, ptr %env, i64 152, !tcg.op !43
  store i64 %cc_src, ptr %T16.envptr, align 8, !tbaa !11, !tcg.op !43
; ======== TCG [17] st_i64 cc_dst,env:0x90 ========
  %T17.envptr = getelementptr i8, ptr %env, i64 144, !tcg.op !44
  store i64 %cc_dst, ptr %T17.envptr, align 16, !tbaa !11, !tcg.op !44
; ======== TCG [18] st_i32 cc_op,env:0xa8 ========
  %T18.envptr = getelementptr i8, ptr %env, i64 168, !tcg.op !45
  store i32 %cc_op, ptr %T18.envptr, align 8, !tbaa !11, !tcg.op !45
; ======== TCG [19] st_i64 rip,env:0x80 ========
  %T19.envptr = getelementptr i8, ptr %env, i64 128, !tcg.op !46
  store i64 %rip, ptr %T19.envptr, align 16, !tbaa !11, !tcg.op !46
; ======== TCG [20] st_vec v128,e8,v0,env:0x360 ========
  %T20.envptr = getelementptr i8, ptr %env, i64 864, !tcg.op !47
  store <2 x i64> %xmm0, ptr %T20.envptr, align 16, !tbaa !11, !tcg.op !47
; ======== TCG [21] st_vec v128,e8,v1,env:0x370 ========
  %T21.envptr = getelementptr i8, ptr %env, i64 880, !tcg.op !48
  store <2 x i64> %ymm0_h, ptr %T21.envptr, align 16, !tbaa !11, !tcg.op !48
; ======== TCG [22] st_vec v128,e8,v2,env:0x3a0 ========
  %T22.envptr = getelementptr i8, ptr %env, i64 928, !tcg.op !49
  store <2 x i64> %xmm1, ptr %T22.envptr, align 16, !tbaa !11, !tcg.op !49
; ======== TCG [23] st_vec v128,e8,v3,env:0x3b0 ========
  %T23.envptr = getelementptr i8, ptr %env, i64 944, !tcg.op !50
  store <2 x i64> %ymm1_h, ptr %T23.envptr, align 16, !tbaa !11, !tcg.op !50
; ======== TCG [24] st_vec v128,e8,v4,env:0x3e0 ========
  %T24.envptr = getelementptr i8, ptr %env, i64 992, !tcg.op !51
  store <2 x i64> %xmm2, ptr %T24.envptr, align 16, !tbaa !11, !tcg.op !51
; ======== TCG [25] st_vec v128,e8,v5,env:0x3f0 ========
  %T25.envptr = getelementptr i8, ptr %env, i64 1008, !tcg.op !52
  store <2 x i64> %ymm2_h, ptr %T25.envptr, align 16, !tbaa !11, !tcg.op !52
; ======== TCG [26] st_vec v128,e8,v6,env:0x420 ========
  %T26.envptr = getelementptr i8, ptr %env, i64 1056, !tcg.op !53
  store <2 x i64> %xmm3, ptr %T26.envptr, align 16, !tbaa !11, !tcg.op !53
; ======== TCG [27] st_vec v128,e8,v7,env:0x430 ========
  %T27.envptr = getelementptr i8, ptr %env, i64 1072, !tcg.op !54
  store <2 x i64> %ymm3_h, ptr %T27.envptr, align 16, !tbaa !11, !tcg.op !54
; ======== TCG [28] st_vec v128,e8,v8,env:0x460 ========
  %T28.envptr = getelementptr i8, ptr %env, i64 1120, !tcg.op !55
  store <2 x i64> %xmm4, ptr %T28.envptr, align 16, !tbaa !11, !tcg.op !55
; ======== TCG [29] st_vec v128,e8,v9,env:0x470 ========
  %T29.envptr = getelementptr i8, ptr %env, i64 1136, !tcg.op !56
  store <2 x i64> %ymm4_h, ptr %T29.envptr, align 16, !tbaa !11, !tcg.op !56
; ======== TCG [30] st_vec v128,e8,v10,env:0x4a0 ========
  %T30.envptr = getelementptr i8, ptr %env, i64 1184, !tcg.op !57
  store <2 x i64> %xmm5, ptr %T30.envptr, align 16, !tbaa !11, !tcg.op !57
; ======== TCG [31] st_vec v128,e8,v11,env:0x4b0 ========
  %T31.envptr = getelementptr i8, ptr %env, i64 1200, !tcg.op !58
  store <2 x i64> %ymm5_h, ptr %T31.envptr, align 16, !tbaa !11, !tcg.op !58
; ======== TCG [32] st_vec v128,e8,v12,env:0x4e0 ========
  %T32.envptr = getelementptr i8, ptr %env, i64 1248, !tcg.op !59
  store <2 x i64> %xmm6, ptr %T32.envptr, align 16, !tbaa !11, !tcg.op !59
; ======== TCG [33] st_vec v128,e8,v13,env:0x4f0 ========
  %T33.envptr = getelementptr i8, ptr %env, i64 1264, !tcg.op !60
  store <2 x i64> %ymm6_h, ptr %T33.envptr, align 16, !tbaa !11, !tcg.op !60
; ======== TCG [34] st_vec v128,e8,v14,env:0x520 ========
  %T34.envptr = getelementptr i8, ptr %env, i64 1312, !tcg.op !61
  store <2 x i64> %xmm7, ptr %T34.envptr, align 16, !tbaa !11, !tcg.op !61
; ======== TCG [35] st_vec v128,e8,v15,env:0x530 ========
  %T35.envptr = getelementptr i8, ptr %env, i64 1328, !tcg.op !62
  store <2 x i64> %ymm7_h, ptr %T35.envptr, align 16, !tbaa !11, !tcg.op !62
; ======== TCG [36] st_vec v128,e8,v16,env:0x560 ========
  %T36.envptr = getelementptr i8, ptr %env, i64 1376, !tcg.op !63
  store <2 x i64> %xmm8, ptr %T36.envptr, align 16, !tbaa !11, !tcg.op !63
; ======== TCG [37] st_vec v128,e8,v17,env:0x570 ========
  %T37.envptr = getelementptr i8, ptr %env, i64 1392, !tcg.op !64
  store <2 x i64> %ymm8_h, ptr %T37.envptr, align 16, !tbaa !11, !tcg.op !64
; ======== TCG [38] st_vec v128,e8,v18,env:0x5a0 ========
  %T38.envptr = getelementptr i8, ptr %env, i64 1440, !tcg.op !65
  store <2 x i64> %xmm9, ptr %T38.envptr, align 16, !tbaa !11, !tcg.op !65
; ======== TCG [39] st_vec v128,e8,v19,env:0x5b0 ========
  %T39.envptr = getelementptr i8, ptr %env, i64 1456, !tcg.op !66
  store <2 x i64> %ymm9_h, ptr %T39.envptr, align 16, !tbaa !11, !tcg.op !66
; ======== TCG [40] st_vec v128,e8,v20,env:0x5e0 ========
  %T40.envptr = getelementptr i8, ptr %env, i64 1504, !tcg.op !67
  store <2 x i64> %xmm10, ptr %T40.envptr, align 16, !tbaa !11, !tcg.op !67
; ======== TCG [41] st_vec v128,e8,v21,env:0x5f0 ========
  %T41.envptr = getelementptr i8, ptr %env, i64 1520, !tcg.op !68
  store <2 x i64> %ymm10_h, ptr %T41.envptr, align 16, !tbaa !11, !tcg.op !68
; ======== TCG [42] st_vec v128,e8,v22,env:0x620 ========
  %T42.envptr = getelementptr i8, ptr %env, i64 1568, !tcg.op !69
  store <2 x i64> %xmm11, ptr %T42.envptr, align 16, !tbaa !11, !tcg.op !69
; ======== TCG [43] st_vec v128,e8,v23,env:0x630 ========
  %T43.envptr = getelementptr i8, ptr %env, i64 1584, !tcg.op !70
  store <2 x i64> %ymm11_h, ptr %T43.envptr, align 16, !tbaa !11, !tcg.op !70
; ======== TCG [44] st_vec v128,e8,v24,env:0x660 ========
  %T44.envptr = getelementptr i8, ptr %env, i64 1632, !tcg.op !71
  store <2 x i64> %xmm12, ptr %T44.envptr, align 16, !tbaa !11, !tcg.op !71
; ======== TCG [45] st_vec v128,e8,v25,env:0x670 ========
  %T45.envptr = getelementptr i8, ptr %env, i64 1648, !tcg.op !72
  store <2 x i64> %ymm12_h, ptr %T45.envptr, align 16, !tbaa !11, !tcg.op !72
; ======== TCG [46] st_vec v128,e8,v26,env:0x6a0 ========
  %T46.envptr = getelementptr i8, ptr %env, i64 1696, !tcg.op !73
  store <2 x i64> %xmm13, ptr %T46.envptr, align 16, !tbaa !11, !tcg.op !73
; ======== TCG [47] st_vec v128,e8,v27,env:0x6b0 ========
  %T47.envptr = getelementptr i8, ptr %env, i64 1712, !tcg.op !74
  store <2 x i64> %ymm13_h, ptr %T47.envptr, align 16, !tbaa !11, !tcg.op !74
; ======== TCG [48] ld_i64 [t15],env:0xfffffffffffffff8 ========
  %T48.envptr = getelementptr i8, ptr %env, i64 -8, !tcg.op !75
  %T48.envval = load i64, ptr %T48.envptr, align 8, !tbaa !11, !tcg.op !75
  store i64 %T48.envval, ptr %tmp15.stack, align 8, !tbaa !0, !tcg.op !75
; ======== TCG [49] sub_i64 [t16],t15,0x10 ========
  %T49.tmp15 = load i64, ptr %tmp15.stack, align 8, !tbaa !0, !tcg.op !76
  %T49.out = sub i64 %T49.tmp15, 16, !tcg.op !76
  store i64 %T49.out, ptr %tmp16.stack, align 8, !tbaa !0, !tcg.op !76
; ======== TCG [50] qemu_ld_i64 [t17],t16,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B ========
  %T50.tmp16 = load i64, ptr %tmp16.stack, align 8, !tbaa !0, !tcg.op !77
  %T50.tmp16.ptr = inttoptr i64 %T50.tmp16 to ptr, !tcg.op !77
  %T50.ld = load atomic i64, ptr %T50.tmp16.ptr monotonic, align 16, !tbaa !15, !tcg.op !77
  store i64 %T50.ld, ptr %tmp17.stack, align 8, !tbaa !0, !tcg.op !77
; ======== TCG [51] sub_i64 [t16],t15,0x20 ========
  %T51.tmp15 = load i64, ptr %tmp15.stack, align 8, !tbaa !0, !tcg.op !78
  %T51.out = sub i64 %T51.tmp15, 32, !tcg.op !78
  store i64 %T51.out, ptr %tmp16.stack, align 8, !tbaa !0, !tcg.op !78
; ======== TCG [52] qemu_ld_i64 [t18],t16,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC4B ========
  %T52.tmp16 = load i64, ptr %tmp16.stack, align 8, !tbaa !0, !tcg.op !79
  %T52.tmp16.ptr = inttoptr i64 %T52.tmp16 to ptr, !tcg.op !79
  %T52.ld = load atomic i32, ptr %T52.tmp16.ptr monotonic, align 16, !tbaa !15, !tcg.op !79
  %T52.ld.zext = zext i32 %T52.ld to i64, !tcg.op !79
  store i64 %T52.ld.zext, ptr %tmp18.stack, align 8, !tbaa !0, !tcg.op !79
; ======== TCG [53] call_default helper_atomic_cmpxchgo_le,[t7],t8,arg0,arg1,arg2,arg3,arg4,t17,t18 ========
  %T53.tmp17 = load i64, ptr %tmp17.stack, align 8, !tbaa !0, !tcg.op !80
  %T53.tmp18 = load i32, ptr %tmp18.stack, align 8, !tbaa !0, !tcg.op !80
  %T53.env = ptrtoint ptr %env to i64, !tcg.op !80
  call void asm "mov x16, $0", "r,~{x16}"(i64 %T53.env), !tcg.op !80
  %T53.cr = call { i64, i64 } @helper_atomic_cmpxchgo_le(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %T53.tmp17, i32 %T53.tmp18), !tcg.op !80
  %T53.low = extractvalue { i64, i64 } %T53.cr, 0, !tcg.op !80
  store i64 %T53.low, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !80
  %T53.high = extractvalue { i64, i64 } %T53.cr, 1, !tcg.op !80
  store i64 %T53.high, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !80
; ======== TCG [54] ld_i64 [rax],env ========
  %T54.envptr = getelementptr i8, ptr %env, i64 0, !tcg.op !81
  %T54.envval = load i64, ptr %T54.envptr, align 16, !tbaa !11, !tcg.op !81
  store i64 %T54.envval, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !81
; ======== TCG [55] ld_i64 [rcx],env:0x8 ========
  %T55.envptr = getelementptr i8, ptr %env, i64 8, !tcg.op !82
  %T55.envval = load i64, ptr %T55.envptr, align 8, !tbaa !11, !tcg.op !82
  store i64 %T55.envval, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !82
; ======== TCG [56] ld_i64 [rdx],env:0x10 ========
  %T56.envptr = getelementptr i8, ptr %env, i64 16, !tcg.op !83
  %T56.envval = load i64, ptr %T56.envptr, align 16, !tbaa !11, !tcg.op !83
  store i64 %T56.envval, ptr %rdx.stack, align 8, !tbaa !0, !tcg.op !83
; ======== TCG [57] ld_i64 [rbx],env:0x18 ========
  %T57.envptr = getelementptr i8, ptr %env, i64 24, !tcg.op !84
  %T57.envval = load i64, ptr %T57.envptr, align 8, !tbaa !11, !tcg.op !84
  store i64 %T57.envval, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !84
; ======== TCG [58] ld_i64 [rsp],env:0x20 ========
  %T58.envptr = getelementptr i8, ptr %env, i64 32, !tcg.op !85
  %T58.envval = load i64, ptr %T58.envptr, align 16, !tbaa !11, !tcg.op !85
  store i64 %T58.envval, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !85
; ======== TCG [59] ld_i64 [rbp],env:0x28 ========
  %T59.envptr = getelementptr i8, ptr %env, i64 40, !tcg.op !86
  %T59.envval = load i64, ptr %T59.envptr, align 8, !tbaa !11, !tcg.op !86
  store i64 %T59.envval, ptr %rbp.stack, align 8, !tbaa !0, !tcg.op !86
; ======== TCG [60] ld_i64 [rsi],env:0x30 ========
  %T60.envptr = getelementptr i8, ptr %env, i64 48, !tcg.op !87
  %T60.envval = load i64, ptr %T60.envptr, align 16, !tbaa !11, !tcg.op !87
  store i64 %T60.envval, ptr %rsi.stack, align 8, !tbaa !0, !tcg.op !87
; ======== TCG [61] ld_i64 [rdi],env:0x38 ========
  %T61.envptr = getelementptr i8, ptr %env, i64 56, !tcg.op !88
  %T61.envval = load i64, ptr %T61.envptr, align 8, !tbaa !11, !tcg.op !88
  store i64 %T61.envval, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !88
; ======== TCG [62] ld_i64 [r8],env:0x40 ========
  %T62.envptr = getelementptr i8, ptr %env, i64 64, !tcg.op !89
  %T62.envval = load i64, ptr %T62.envptr, align 16, !tbaa !11, !tcg.op !89
  store i64 %T62.envval, ptr %r8.stack, align 8, !tbaa !0, !tcg.op !89
; ======== TCG [63] ld_i64 [r9],env:0x48 ========
  %T63.envptr = getelementptr i8, ptr %env, i64 72, !tcg.op !90
  %T63.envval = load i64, ptr %T63.envptr, align 8, !tbaa !11, !tcg.op !90
  store i64 %T63.envval, ptr %r9.stack, align 8, !tbaa !0, !tcg.op !90
; ======== TCG [64] ld_i64 [r10],env:0x50 ========
  %T64.envptr = getelementptr i8, ptr %env, i64 80, !tcg.op !91
  %T64.envval = load i64, ptr %T64.envptr, align 16, !tbaa !11, !tcg.op !91
  store i64 %T64.envval, ptr %r10.stack, align 8, !tbaa !0, !tcg.op !91
; ======== TCG [65] ld_i64 [r11],env:0x58 ========
  %T65.envptr = getelementptr i8, ptr %env, i64 88, !tcg.op !92
  %T65.envval = load i64, ptr %T65.envptr, align 8, !tbaa !11, !tcg.op !92
  store i64 %T65.envval, ptr %r11.stack, align 8, !tbaa !0, !tcg.op !92
; ======== TCG [66] ld_i64 [r12],env:0x60 ========
  %T66.envptr = getelementptr i8, ptr %env, i64 96, !tcg.op !93
  %T66.envval = load i64, ptr %T66.envptr, align 16, !tbaa !11, !tcg.op !93
  store i64 %T66.envval, ptr %r12.stack, align 8, !tbaa !0, !tcg.op !93
; ======== TCG [67] ld_i64 [r13],env:0x68 ========
  %T67.envptr = getelementptr i8, ptr %env, i64 104, !tcg.op !94
  %T67.envval = load i64, ptr %T67.envptr, align 8, !tbaa !11, !tcg.op !94
  store i64 %T67.envval, ptr %r13.stack, align 8, !tbaa !0, !tcg.op !94
; ======== TCG [68] ld_i64 [r14],env:0x70 ========
  %T68.envptr = getelementptr i8, ptr %env, i64 112, !tcg.op !95
  %T68.envval = load i64, ptr %T68.envptr, align 16, !tbaa !11, !tcg.op !95
  store i64 %T68.envval, ptr %r14.stack, align 8, !tbaa !0, !tcg.op !95
; ======== TCG [69] ld_i64 [r15],env:0x78 ========
  %T69.envptr = getelementptr i8, ptr %env, i64 120, !tcg.op !96
  %T69.envval = load i64, ptr %T69.envptr, align 8, !tbaa !11, !tcg.op !96
  store i64 %T69.envval, ptr %r15.stack, align 8, !tbaa !0, !tcg.op !96
; ======== TCG [70] ld_i64 [cc_src],env:0x98 ========
  %T70.envptr = getelementptr i8, ptr %env, i64 152, !tcg.op !97
  %T70.envval = load i64, ptr %T70.envptr, align 8, !tbaa !11, !tcg.op !97
  store i64 %T70.envval, ptr %cc_src.stack, align 8, !tbaa !0, !tcg.op !97
; ======== TCG [71] ld_i64 [cc_dst],env:0x90 ========
  %T71.envptr = getelementptr i8, ptr %env, i64 144, !tcg.op !98
  %T71.envval = load i64, ptr %T71.envptr, align 16, !tbaa !11, !tcg.op !98
  store i64 %T71.envval, ptr %cc_dst.stack, align 8, !tbaa !0, !tcg.op !98
; ======== TCG [72] ld_i32 [cc_op],env:0xa8 ========
  %T72.envptr = getelementptr i8, ptr %env, i64 168, !tcg.op !99
  %T72.envval = load i32, ptr %T72.envptr, align 8, !tbaa !11, !tcg.op !99
  store i32 %T72.envval, ptr %cc_op.stack, align 8, !tbaa !0, !tcg.op !99
; ======== TCG [73] ld_i64 [rip],env:0x80 ========
  %T73.envptr = getelementptr i8, ptr %env, i64 128, !tcg.op !100
  %T73.envval = load i64, ptr %T73.envptr, align 16, !tbaa !11, !tcg.op !100
  store i64 %T73.envval, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !100
; ======== TCG [74] ld_vec v128,e8,[v0],env:0x360 ========
  %T74.envptr = getelementptr i8, ptr %env, i64 864, !tcg.op !101
  %T74.envval = load <16 x i8>, ptr %T74.envptr, align 16, !tbaa !11, !tcg.op !101
  store <16 x i8> %T74.envval, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !101
; ======== TCG [75] ld_vec v128,e8,[v1],env:0x370 ========
  %T75.envptr = getelementptr i8, ptr %env, i64 880, !tcg.op !102
  %T75.envval = load <16 x i8>, ptr %T75.envptr, align 16, !tbaa !11, !tcg.op !102
  store <16 x i8> %T75.envval, ptr %v1.stack, align 16, !tbaa !0, !tcg.op !102
; ======== TCG [76] ld_vec v128,e8,[v2],env:0x3a0 ========
  %T76.envptr = getelementptr i8, ptr %env, i64 928, !tcg.op !103
  %T76.envval = load <16 x i8>, ptr %T76.envptr, align 16, !tbaa !11, !tcg.op !103
  store <16 x i8> %T76.envval, ptr %v2.stack, align 16, !tbaa !0, !tcg.op !103
; ======== TCG [77] ld_vec v128,e8,[v3],env:0x3b0 ========
  %T77.envptr = getelementptr i8, ptr %env, i64 944, !tcg.op !104
  %T77.envval = load <16 x i8>, ptr %T77.envptr, align 16, !tbaa !11, !tcg.op !104
  store <16 x i8> %T77.envval, ptr %v3.stack, align 16, !tbaa !0, !tcg.op !104
; ======== TCG [78] ld_vec v128,e8,[v4],env:0x3e0 ========
  %T78.envptr = getelementptr i8, ptr %env, i64 992, !tcg.op !105
  %T78.envval = load <16 x i8>, ptr %T78.envptr, align 16, !tbaa !11, !tcg.op !105
  store <16 x i8> %T78.envval, ptr %v4.stack, align 16, !tbaa !0, !tcg.op !105
; ======== TCG [79] ld_vec v128,e8,[v5],env:0x3f0 ========
  %T79.envptr = getelementptr i8, ptr %env, i64 1008, !tcg.op !106
  %T79.envval = load <16 x i8>, ptr %T79.envptr, align 16, !tbaa !11, !tcg.op !106
  store <16 x i8> %T79.envval, ptr %v5.stack, align 16, !tbaa !0, !tcg.op !106
; ======== TCG [80] ld_vec v128,e8,[v6],env:0x420 ========
  %T80.envptr = getelementptr i8, ptr %env, i64 1056, !tcg.op !107
  %T80.envval = load <16 x i8>, ptr %T80.envptr, align 16, !tbaa !11, !tcg.op !107
  store <16 x i8> %T80.envval, ptr %v6.stack, align 16, !tbaa !0, !tcg.op !107
; ======== TCG [81] ld_vec v128,e8,[v7],env:0x430 ========
  %T81.envptr = getelementptr i8, ptr %env, i64 1072, !tcg.op !108
  %T81.envval = load <16 x i8>, ptr %T81.envptr, align 16, !tbaa !11, !tcg.op !108
  store <16 x i8> %T81.envval, ptr %v7.stack, align 16, !tbaa !0, !tcg.op !108
; ======== TCG [82] ld_vec v128,e8,[v8],env:0x460 ========
  %T82.envptr = getelementptr i8, ptr %env, i64 1120, !tcg.op !109
  %T82.envval = load <16 x i8>, ptr %T82.envptr, align 16, !tbaa !11, !tcg.op !109
  store <16 x i8> %T82.envval, ptr %v8.stack, align 16, !tbaa !0, !tcg.op !109
; ======== TCG [83] ld_vec v128,e8,[v9],env:0x470 ========
  %T83.envptr = getelementptr i8, ptr %env, i64 1136, !tcg.op !110
  %T83.envval = load <16 x i8>, ptr %T83.envptr, align 16, !tbaa !11, !tcg.op !110
  store <16 x i8> %T83.envval, ptr %v9.stack, align 16, !tbaa !0, !tcg.op !110
; ======== TCG [84] ld_vec v128,e8,[v10],env:0x4a0 ========
  %T84.envptr = getelementptr i8, ptr %env, i64 1184, !tcg.op !111
  %T84.envval = load <16 x i8>, ptr %T84.envptr, align 16, !tbaa !11, !tcg.op !111
  store <16 x i8> %T84.envval, ptr %v10.stack, align 16, !tbaa !0, !tcg.op !111
; ======== TCG [85] ld_vec v128,e8,[v11],env:0x4b0 ========
  %T85.envptr = getelementptr i8, ptr %env, i64 1200, !tcg.op !112
  %T85.envval = load <16 x i8>, ptr %T85.envptr, align 16, !tbaa !11, !tcg.op !112
  store <16 x i8> %T85.envval, ptr %v11.stack, align 16, !tbaa !0, !tcg.op !112
; ======== TCG [86] ld_vec v128,e8,[v12],env:0x4e0 ========
  %T86.envptr = getelementptr i8, ptr %env, i64 1248, !tcg.op !113
  %T86.envval = load <16 x i8>, ptr %T86.envptr, align 16, !tbaa !11, !tcg.op !113
  store <16 x i8> %T86.envval, ptr %v12.stack, align 16, !tbaa !0, !tcg.op !113
; ======== TCG [87] ld_vec v128,e8,[v13],env:0x4f0 ========
  %T87.envptr = getelementptr i8, ptr %env, i64 1264, !tcg.op !114
  %T87.envval = load <16 x i8>, ptr %T87.envptr, align 16, !tbaa !11, !tcg.op !114
  store <16 x i8> %T87.envval, ptr %v13.stack, align 16, !tbaa !0, !tcg.op !114
; ======== TCG [88] ld_vec v128,e8,[v14],env:0x520 ========
  %T88.envptr = getelementptr i8, ptr %env, i64 1312, !tcg.op !115
  %T88.envval = load <16 x i8>, ptr %T88.envptr, align 16, !tbaa !11, !tcg.op !115
  store <16 x i8> %T88.envval, ptr %v14.stack, align 16, !tbaa !0, !tcg.op !115
; ======== TCG [89] ld_vec v128,e8,[v15],env:0x530 ========
  %T89.envptr = getelementptr i8, ptr %env, i64 1328, !tcg.op !116
  %T89.envval = load <16 x i8>, ptr %T89.envptr, align 16, !tbaa !11, !tcg.op !116
  store <16 x i8> %T89.envval, ptr %v15.stack, align 16, !tbaa !0, !tcg.op !116
; ======== TCG [90] ld_vec v128,e8,[v16],env:0x560 ========
  %T90.envptr = getelementptr i8, ptr %env, i64 1376, !tcg.op !117
  %T90.envval = load <16 x i8>, ptr %T90.envptr, align 16, !tbaa !11, !tcg.op !117
  store <16 x i8> %T90.envval, ptr %v16.stack, align 16, !tbaa !0, !tcg.op !117
; ======== TCG [91] ld_vec v128,e8,[v17],env:0x570 ========
  %T91.envptr = getelementptr i8, ptr %env, i64 1392, !tcg.op !118
  %T91.envval = load <16 x i8>, ptr %T91.envptr, align 16, !tbaa !11, !tcg.op !118
  store <16 x i8> %T91.envval, ptr %v17.stack, align 16, !tbaa !0, !tcg.op !118
; ======== TCG [92] ld_vec v128,e8,[v18],env:0x5a0 ========
  %T92.envptr = getelementptr i8, ptr %env, i64 1440, !tcg.op !119
  %T92.envval = load <16 x i8>, ptr %T92.envptr, align 16, !tbaa !11, !tcg.op !119
  store <16 x i8> %T92.envval, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !119
; ======== TCG [93] ld_vec v128,e8,[v19],env:0x5b0 ========
  %T93.envptr = getelementptr i8, ptr %env, i64 1456, !tcg.op !120
  %T93.envval = load <16 x i8>, ptr %T93.envptr, align 16, !tbaa !11, !tcg.op !120
  store <16 x i8> %T93.envval, ptr %v19.stack, align 16, !tbaa !0, !tcg.op !120
; ======== TCG [94] ld_vec v128,e8,[v20],env:0x5e0 ========
  %T94.envptr = getelementptr i8, ptr %env, i64 1504, !tcg.op !121
  %T94.envval = load <16 x i8>, ptr %T94.envptr, align 16, !tbaa !11, !tcg.op !121
  store <16 x i8> %T94.envval, ptr %v20.stack, align 16, !tbaa !0, !tcg.op !121
; ======== TCG [95] ld_vec v128,e8,[v21],env:0x5f0 ========
  %T95.envptr = getelementptr i8, ptr %env, i64 1520, !tcg.op !122
  %T95.envval = load <16 x i8>, ptr %T95.envptr, align 16, !tbaa !11, !tcg.op !122
  store <16 x i8> %T95.envval, ptr %v21.stack, align 16, !tbaa !0, !tcg.op !122
; ======== TCG [96] ld_vec v128,e8,[v22],env:0x620 ========
  %T96.envptr = getelementptr i8, ptr %env, i64 1568, !tcg.op !123
  %T96.envval = load <16 x i8>, ptr %T96.envptr, align 16, !tbaa !11, !tcg.op !123
  store <16 x i8> %T96.envval, ptr %v22.stack, align 16, !tbaa !0, !tcg.op !123
; ======== TCG [97] ld_vec v128,e8,[v23],env:0x630 ========
  %T97.envptr = getelementptr i8, ptr %env, i64 1584, !tcg.op !124
  %T97.envval = load <16 x i8>, ptr %T97.envptr, align 16, !tbaa !11, !tcg.op !124
  store <16 x i8> %T97.envval, ptr %v23.stack, align 16, !tbaa !0, !tcg.op !124
; ======== TCG [98] ld_vec v128,e8,[v24],env:0x660 ========
  %T98.envptr = getelementptr i8, ptr %env, i64 1632, !tcg.op !125
  %T98.envval = load <16 x i8>, ptr %T98.envptr, align 16, !tbaa !11, !tcg.op !125
  store <16 x i8> %T98.envval, ptr %v24.stack, align 16, !tbaa !0, !tcg.op !125
; ======== TCG [99] ld_vec v128,e8,[v25],env:0x670 ========
  %T99.envptr = getelementptr i8, ptr %env, i64 1648, !tcg.op !126
  %T99.envval = load <16 x i8>, ptr %T99.envptr, align 16, !tbaa !11, !tcg.op !126
  store <16 x i8> %T99.envval, ptr %v25.stack, align 16, !tbaa !0, !tcg.op !126
; ======== TCG [100] ld_vec v128,e8,[v26],env:0x6a0 ========
  %T100.envptr = getelementptr i8, ptr %env, i64 1696, !tcg.op !127
  %T100.envval = load <16 x i8>, ptr %T100.envptr, align 16, !tbaa !11, !tcg.op !127
  store <16 x i8> %T100.envval, ptr %v26.stack, align 16, !tbaa !0, !tcg.op !127
; ======== TCG [101] ld_vec v128,e8,[v27],env:0x6b0 ========
  %T101.envptr = getelementptr i8, ptr %env, i64 1712, !tcg.op !128
  %T101.envval = load <16 x i8>, ptr %T101.envptr, align 16, !tbaa !11, !tcg.op !128
  store <16 x i8> %T101.envval, ptr %v27.stack, align 16, !tbaa !0, !tcg.op !128
; ======== TCG [102] tail_call_qemuaot __last_arg__,t7,t8 VEC_ARGS: ========
  %T102.loaded_fn = inttoptr i64 %nc to ptr, !tcg.op !129
  %T102.rax.stack = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rcx.stack = load i64, ptr %rcx.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rdx.stack = load i64, ptr %rdx.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rbx.stack = load i64, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rsp.stack = load i64, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rbp.stack = load i64, ptr %rbp.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rsi.stack = load i64, ptr %rsi.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rdi.stack = load i64, ptr %rdi.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r8.stack = load i64, ptr %r8.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r9.stack = load i64, ptr %r9.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r10.stack = load i64, ptr %r10.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r11.stack = load i64, ptr %r11.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r12.stack = load i64, ptr %r12.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r13.stack = load i64, ptr %r13.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r14.stack = load i64, ptr %r14.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.r15.stack = load i64, ptr %r15.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.cc_src.stack = load i64, ptr %cc_src.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.cc_dst.stack = load i64, ptr %cc_dst.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.cc_op.stack = load i32, ptr %cc_op.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.v0.stack = load <2 x i64>, ptr %v0.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v1.stack = load <2 x i64>, ptr %v1.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v2.stack = load <2 x i64>, ptr %v2.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v3.stack = load <2 x i64>, ptr %v3.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v4.stack = load <2 x i64>, ptr %v4.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v5.stack = load <2 x i64>, ptr %v5.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v6.stack = load <2 x i64>, ptr %v6.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v7.stack = load <2 x i64>, ptr %v7.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v8.stack = load <2 x i64>, ptr %v8.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v9.stack = load <2 x i64>, ptr %v9.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v10.stack = load <2 x i64>, ptr %v10.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v11.stack = load <2 x i64>, ptr %v11.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v12.stack = load <2 x i64>, ptr %v12.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v13.stack = load <2 x i64>, ptr %v13.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v14.stack = load <2 x i64>, ptr %v14.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v15.stack = load <2 x i64>, ptr %v15.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v16.stack = load <2 x i64>, ptr %v16.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v17.stack = load <2 x i64>, ptr %v17.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v18.stack = load <2 x i64>, ptr %v18.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v19.stack = load <2 x i64>, ptr %v19.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v20.stack = load <2 x i64>, ptr %v20.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v21.stack = load <2 x i64>, ptr %v21.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v22.stack = load <2 x i64>, ptr %v22.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v23.stack = load <2 x i64>, ptr %v23.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v24.stack = load <2 x i64>, ptr %v24.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v25.stack = load <2 x i64>, ptr %v25.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v26.stack = load <2 x i64>, ptr %v26.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.v27.stack = load <2 x i64>, ptr %v27.stack, align 16, !tbaa !0, !tcg.op !129
  %T102.tmp7 = load i64, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !129
  %T102.tmp8 = load i64, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !129
  tail call qemuaot void %T102.loaded_fn(i64 %T102.rax.stack, i64 %T102.rcx.stack, i64 %T102.rdx.stack, i64 %T102.rbx.stack, i64 %T102.rsp.stack, i64 %T102.rbp.stack, i64 %T102.rsi.stack, i64 %T102.rdi.stack, i64 %T102.r8.stack, i64 %T102.r9.stack, i64 %T102.r10.stack, i64 %T102.r11.stack, i64 %T102.r12.stack, i64 %T102.r13.stack, i64 %T102.r14.stack, i64 %T102.r15.stack, i64 %T102.cc_src.stack, i64 %T102.cc_dst.stack, i32 %T102.cc_op.stack, i64 %T102.rip.stack, <2 x i64> %T102.v0.stack, <2 x i64> %T102.v1.stack, <2 x i64> %T102.v2.stack, <2 x i64> %T102.v3.stack, <2 x i64> %T102.v4.stack, <2 x i64> %T102.v5.stack, <2 x i64> %T102.v6.stack, <2 x i64> %T102.v7.stack, <2 x i64> %T102.v8.stack, <2 x i64> %T102.v9.stack, <2 x i64> %T102.v10.stack, <2 x i64> %T102.v11.stack, <2 x i64> %T102.v12.stack, <2 x i64> %T102.v13.stack, <2 x i64> %T102.v14.stack, <2 x i64> %T102.v15.stack, <2 x i64> %T102.v16.stack, <2 x i64> %T102.v17.stack, <2 x i64> %T102.v18.stack, <2 x i64> %T102.v19.stack, <2 x i64> %T102.v20.stack, <2 x i64> %T102.v21.stack, <2 x i64> %T102.v22.stack, <2 x i64> %T102.v23.stack, <2 x i64> %T102.v24.stack, <2 x i64> %T102.v25.stack, <2 x i64> %T102.v26.stack, <2 x i64> %T102.v27.stack, ptr %cpu, i64 %T102.tmp7, i64 %T102.tmp8), !tcg.op !129
  ret void, !tcg.op !129
}

; Function Attrs: noinline nounwind
define qemuaot void @Fx0_1(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26480) %cpu, i64 %rv, i64 %rv1) #0 section ".text.Fx0_1" {
entry:
  %rax.stack = alloca i64, align 8
  store i64 %rax, ptr %rax.stack, align 8, !tbaa !0
  %rbx.stack = alloca i64, align 8
  store i64 %rbx, ptr %rbx.stack, align 8, !tbaa !0
  %rsp.stack = alloca i64, align 8
  store i64 %rsp, ptr %rsp.stack, align 8, !tbaa !0
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca i64, align 8
  %tmp3.stack = alloca i64, align 8
  %tmp4.stack = alloca i64, align 8
  %tmp5.stack = alloca i64, align 8
  %tmp6.stack = alloca i64, align 8
  %tmp7.stack = alloca i64, align 8
  %tmp8.stack = alloca i64, align 8
  %tmp9.stack = alloca i64, align 8
  %tmp10.stack = alloca i64, align 8
  %tmp11.stack = alloca i64, align 8
  %tmp12.stack = alloca i64, align 8
  %tmp13.stack = alloca ptr, align 8
  %tmp15.stack = alloca i64, align 8
  %tmp16.stack = alloca i64, align 8
  %tmp17.stack = alloca i64, align 8
  %tmp18.stack = alloca i64, align 8
  %tmp20.stack = alloca i64, align 8
  %tmp21.stack = alloca i64, align 8
  %env = getelementptr i8, ptr %cpu, i64 11424
; ======== TCG [0] mov_i64 [t8],__last_arg__ ========
  store i64 %rv1, ptr %tmp8.stack, align 8, !tbaa !0, !tcg.op !130
; ======== TCG [1] mov_i64 [t7],__last_but_one_arg__ ========
  store i64 %rv, ptr %tmp7.stack, align 8, !tbaa !0, !tcg.op !131
; ======== TCG [2] ld_i64 [t11],env:0xfffffffffffffff8 ========
  %T2.envptr = getelementptr i8, ptr %env, i64 -8, !tcg.op !132
  %T2.envval = load i64, ptr %T2.envptr, align 8, !tbaa !11, !tcg.op !132
  store i64 %T2.envval, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !132
; ======== TCG [3] sub_i64 [t12],t11,0x30 ========
  %T3.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !133
  %T3.out = sub i64 %T3.tmp11, 48, !tcg.op !133
  store i64 %T3.out, ptr %tmp12.stack, align 8, !tbaa !0, !tcg.op !133
; ======== TCG [4] qemu_ld_i64 [t0],t12,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B ========
  %T4.tmp12 = load i64, ptr %tmp12.stack, align 8, !tbaa !0, !tcg.op !134
  %T4.tmp12.ptr = inttoptr i64 %T4.tmp12 to ptr, !tcg.op !134
  %T4.ld = load atomic i64, ptr %T4.tmp12.ptr monotonic, align 16, !tbaa !15, !tcg.op !134
  store i64 %T4.ld, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !134
; ======== TCG [5] sub_i64 [t12],t11,0x40 ========
  %T5.tmp11 = load i64, ptr %tmp11.stack, align 8, !tbaa !0, !tcg.op !135
  %T5.out = sub i64 %T5.tmp11, 64, !tcg.op !135
  store i64 %T5.out, ptr %tmp12.stack, align 8, !tbaa !0, !tcg.op !135
; ======== TCG [6] qemu_ld_i64 [t1],t12,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B ========
  %T6.tmp12 = load i64, ptr %tmp12.stack, align 8, !tbaa !0, !tcg.op !136
  %T6.tmp12.ptr = inttoptr i64 %T6.tmp12 to ptr, !tcg.op !136
  %T6.ld = load atomic i64, ptr %T6.tmp12.ptr monotonic, align 16, !tbaa !15, !tcg.op !136
  store i64 %T6.ld, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !136
; ======== TCG [7] mov_i64 [rax],t0 ========
  %T7.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !0, !tcg.op !137
  store i64 %T7.tmp0, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !137
; ======== TCG [8] mov_i64 [rbx],t1 ========
  %T8.tmp1 = load i64, ptr %tmp1.stack, align 8, !tbaa !0, !tcg.op !138
  store i64 %T8.tmp1, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !138
; ======== TCG [9] func_addr t13,0x2,0x0 ========
  store ptr @Fx2, ptr %tmp13.stack, align 8, !tbaa !0, !tcg.op !139
; ======== TCG [10] tail_call_qemuaot t13 VEC_ARGS: ========
  %T10.loaded_fn = load ptr, ptr %tmp13.stack, align 8, !tcg.op !140
  %T10.rax.stack = load i64, ptr %rax.stack, align 8, !tbaa !0, !tcg.op !140
  %T10.rbx.stack = load i64, ptr %rbx.stack, align 8, !tbaa !0, !tcg.op !140
  %T10.rsp.stack = load i64, ptr %rsp.stack, align 8, !tbaa !0, !tcg.op !140
  tail call qemuaot void %T10.loaded_fn(i64 %T10.rax.stack, i64 %rcx, i64 %rdx, i64 %T10.rbx.stack, i64 %T10.rsp.stack, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !140
  ret void, !tcg.op !140
}

; Function Attrs: nounwind
declare qemuaot void @Fx2(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i64, i32, i64, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, <2 x i64>, ptr align 8 dereferenceable(26480)) #1 section ".text.Fx2"

declare { i64, i64 } @helper_atomic_cmpxchgo_le(i64, i64, i64, i64, i64, i64, i32)

attributes #0 = { noinline nounwind "target-features"="+neon,+crypto,-outline-atomics" }
attributes #1 = { nounwind "target-features"="+neon,+crypto,-outline-atomics" }

!0 = !{!1, !1, i64 0}
!1 = !{!"SpillSlo", !2}
!2 = !{!"Root"}
!3 = !{!"[0] mov_i64 [t0],0x42"}
!4 = !{!"[1] mov_i64 [t1],0x42"}
!5 = !{!"[2] add_i64 [t2],rsp,0xffffffffffffffc0"}
!6 = !{!"[3] mov_i64 [t3],0x706050403020100"}
!7 = !{!"[4] mov_i64 [t4],0xf0e0d0c0b0a0908"}
!8 = !{!"[5] mov_i64 [t5],0x1122334455667788"}
!9 = !{!"[6] mov_i64 [t6],0x99aabbccddeeff00"}
!10 = !{!"[7] ld_i64 [t9],env:0xfffffffffffffff8"}
!11 = !{!12, !12, i64 0}
!12 = !{!"CPUState", !2}
!13 = !{!"[8] sub_i64 [t10],t9,0x30"}
!14 = !{!"[9] qemu_st_i64 t0,t10,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B"}
!15 = !{!16, !16, i64 0}
!16 = !{!"GuestMem", !2}
!17 = !{!"[10] sub_i64 [t10],t9,0x40"}
!18 = !{!"[11] qemu_st_i64 t1,t10,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B"}
!19 = !{!"[12] func_addr t14,0x0,0x2"}
!20 = !{!"[13] func_addr t19,0x0,0x1"}
!21 = !{!"[14] ld_i64 [t20],env:0xfffffffffffffff8"}
!22 = !{!"[15] sub_i64 [t21],t20,0x10"}
!23 = !{!"[16] qemu_st_i64 t6,t21,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B"}
!24 = !{!"[17] sub_i64 [t21],t20,0x20"}
!25 = !{!"[18] qemu_st_i64 0x42,t21,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC4B"}
!26 = !{!"[19] tail_call_qemuaot t14,env,t2,t3,t4,t5,t19 VEC_ARGS:"}
!27 = !{!"[0] st_i64 rax,env"}
!28 = !{!"[1] st_i64 rcx,env:0x8"}
!29 = !{!"[2] st_i64 rdx,env:0x10"}
!30 = !{!"[3] st_i64 rbx,env:0x18"}
!31 = !{!"[4] st_i64 rsp,env:0x20"}
!32 = !{!"[5] st_i64 rbp,env:0x28"}
!33 = !{!"[6] st_i64 rsi,env:0x30"}
!34 = !{!"[7] st_i64 rdi,env:0x38"}
!35 = !{!"[8] st_i64 r8,env:0x40"}
!36 = !{!"[9] st_i64 r9,env:0x48"}
!37 = !{!"[10] st_i64 r10,env:0x50"}
!38 = !{!"[11] st_i64 r11,env:0x58"}
!39 = !{!"[12] st_i64 r12,env:0x60"}
!40 = !{!"[13] st_i64 r13,env:0x68"}
!41 = !{!"[14] st_i64 r14,env:0x70"}
!42 = !{!"[15] st_i64 r15,env:0x78"}
!43 = !{!"[16] st_i64 cc_src,env:0x98"}
!44 = !{!"[17] st_i64 cc_dst,env:0x90"}
!45 = !{!"[18] st_i32 cc_op,env:0xa8"}
!46 = !{!"[19] st_i64 rip,env:0x80"}
!47 = !{!"[20] st_vec v128,e8,v0,env:0x360"}
!48 = !{!"[21] st_vec v128,e8,v1,env:0x370"}
!49 = !{!"[22] st_vec v128,e8,v2,env:0x3a0"}
!50 = !{!"[23] st_vec v128,e8,v3,env:0x3b0"}
!51 = !{!"[24] st_vec v128,e8,v4,env:0x3e0"}
!52 = !{!"[25] st_vec v128,e8,v5,env:0x3f0"}
!53 = !{!"[26] st_vec v128,e8,v6,env:0x420"}
!54 = !{!"[27] st_vec v128,e8,v7,env:0x430"}
!55 = !{!"[28] st_vec v128,e8,v8,env:0x460"}
!56 = !{!"[29] st_vec v128,e8,v9,env:0x470"}
!57 = !{!"[30] st_vec v128,e8,v10,env:0x4a0"}
!58 = !{!"[31] st_vec v128,e8,v11,env:0x4b0"}
!59 = !{!"[32] st_vec v128,e8,v12,env:0x4e0"}
!60 = !{!"[33] st_vec v128,e8,v13,env:0x4f0"}
!61 = !{!"[34] st_vec v128,e8,v14,env:0x520"}
!62 = !{!"[35] st_vec v128,e8,v15,env:0x530"}
!63 = !{!"[36] st_vec v128,e8,v16,env:0x560"}
!64 = !{!"[37] st_vec v128,e8,v17,env:0x570"}
!65 = !{!"[38] st_vec v128,e8,v18,env:0x5a0"}
!66 = !{!"[39] st_vec v128,e8,v19,env:0x5b0"}
!67 = !{!"[40] st_vec v128,e8,v20,env:0x5e0"}
!68 = !{!"[41] st_vec v128,e8,v21,env:0x5f0"}
!69 = !{!"[42] st_vec v128,e8,v22,env:0x620"}
!70 = !{!"[43] st_vec v128,e8,v23,env:0x630"}
!71 = !{!"[44] st_vec v128,e8,v24,env:0x660"}
!72 = !{!"[45] st_vec v128,e8,v25,env:0x670"}
!73 = !{!"[46] st_vec v128,e8,v26,env:0x6a0"}
!74 = !{!"[47] st_vec v128,e8,v27,env:0x6b0"}
!75 = !{!"[48] ld_i64 [t15],env:0xfffffffffffffff8"}
!76 = !{!"[49] sub_i64 [t16],t15,0x10"}
!77 = !{!"[50] qemu_ld_i64 [t17],t16,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B"}
!78 = !{!"[51] sub_i64 [t16],t15,0x20"}
!79 = !{!"[52] qemu_ld_i64 [t18],t16,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC4B"}
!80 = !{!"[53] call_default helper_atomic_cmpxchgo_le,[t7],t8,arg0,arg1,arg2,arg3,arg4,t17,t18"}
!81 = !{!"[54] ld_i64 [rax],env"}
!82 = !{!"[55] ld_i64 [rcx],env:0x8"}
!83 = !{!"[56] ld_i64 [rdx],env:0x10"}
!84 = !{!"[57] ld_i64 [rbx],env:0x18"}
!85 = !{!"[58] ld_i64 [rsp],env:0x20"}
!86 = !{!"[59] ld_i64 [rbp],env:0x28"}
!87 = !{!"[60] ld_i64 [rsi],env:0x30"}
!88 = !{!"[61] ld_i64 [rdi],env:0x38"}
!89 = !{!"[62] ld_i64 [r8],env:0x40"}
!90 = !{!"[63] ld_i64 [r9],env:0x48"}
!91 = !{!"[64] ld_i64 [r10],env:0x50"}
!92 = !{!"[65] ld_i64 [r11],env:0x58"}
!93 = !{!"[66] ld_i64 [r12],env:0x60"}
!94 = !{!"[67] ld_i64 [r13],env:0x68"}
!95 = !{!"[68] ld_i64 [r14],env:0x70"}
!96 = !{!"[69] ld_i64 [r15],env:0x78"}
!97 = !{!"[70] ld_i64 [cc_src],env:0x98"}
!98 = !{!"[71] ld_i64 [cc_dst],env:0x90"}
!99 = !{!"[72] ld_i32 [cc_op],env:0xa8"}
!100 = !{!"[73] ld_i64 [rip],env:0x80"}
!101 = !{!"[74] ld_vec v128,e8,[v0],env:0x360"}
!102 = !{!"[75] ld_vec v128,e8,[v1],env:0x370"}
!103 = !{!"[76] ld_vec v128,e8,[v2],env:0x3a0"}
!104 = !{!"[77] ld_vec v128,e8,[v3],env:0x3b0"}
!105 = !{!"[78] ld_vec v128,e8,[v4],env:0x3e0"}
!106 = !{!"[79] ld_vec v128,e8,[v5],env:0x3f0"}
!107 = !{!"[80] ld_vec v128,e8,[v6],env:0x420"}
!108 = !{!"[81] ld_vec v128,e8,[v7],env:0x430"}
!109 = !{!"[82] ld_vec v128,e8,[v8],env:0x460"}
!110 = !{!"[83] ld_vec v128,e8,[v9],env:0x470"}
!111 = !{!"[84] ld_vec v128,e8,[v10],env:0x4a0"}
!112 = !{!"[85] ld_vec v128,e8,[v11],env:0x4b0"}
!113 = !{!"[86] ld_vec v128,e8,[v12],env:0x4e0"}
!114 = !{!"[87] ld_vec v128,e8,[v13],env:0x4f0"}
!115 = !{!"[88] ld_vec v128,e8,[v14],env:0x520"}
!116 = !{!"[89] ld_vec v128,e8,[v15],env:0x530"}
!117 = !{!"[90] ld_vec v128,e8,[v16],env:0x560"}
!118 = !{!"[91] ld_vec v128,e8,[v17],env:0x570"}
!119 = !{!"[92] ld_vec v128,e8,[v18],env:0x5a0"}
!120 = !{!"[93] ld_vec v128,e8,[v19],env:0x5b0"}
!121 = !{!"[94] ld_vec v128,e8,[v20],env:0x5e0"}
!122 = !{!"[95] ld_vec v128,e8,[v21],env:0x5f0"}
!123 = !{!"[96] ld_vec v128,e8,[v22],env:0x620"}
!124 = !{!"[97] ld_vec v128,e8,[v23],env:0x630"}
!125 = !{!"[98] ld_vec v128,e8,[v24],env:0x660"}
!126 = !{!"[99] ld_vec v128,e8,[v25],env:0x670"}
!127 = !{!"[100] ld_vec v128,e8,[v26],env:0x6a0"}
!128 = !{!"[101] ld_vec v128,e8,[v27],env:0x6b0"}
!129 = !{!"[102] tail_call_qemuaot __last_arg__,t7,t8 VEC_ARGS:"}
!130 = !{!"[0] mov_i64 [t8],__last_arg__"}
!131 = !{!"[1] mov_i64 [t7],__last_but_one_arg__"}
!132 = !{!"[2] ld_i64 [t11],env:0xfffffffffffffff8"}
!133 = !{!"[3] sub_i64 [t12],t11,0x30"}
!134 = !{!"[4] qemu_ld_i64 [t0],t12,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B"}
!135 = !{!"[5] sub_i64 [t12],t11,0x40"}
!136 = !{!"[6] qemu_ld_i64 [t1],t12,attr-stg:ATOM_IFALIGN:ALIGN_16:ZERO:SRC8B"}
!137 = !{!"[7] mov_i64 [rax],t0"}
!138 = !{!"[8] mov_i64 [rbx],t1"}
!139 = !{!"[9] func_addr t13,0x2,0x0"}
!140 = !{!"[10] tail_call_qemuaot t13 VEC_ARGS:"}
