; ModuleID = 'qemuaot'
source_filename = "qemuaot"
target datalayout = "e-m:e-p:64:64-i64:64-i128:128-n32:64-S128"
target triple = "riscv64-unknown-linux-gnu"

%struct.AOTMap = type { ptr, i32, %union._GMutex, ptr }
%union._GMutex = type { ptr }

@aot_map = external global %struct.AOTMap, align 8

; Function Attrs: noinline nounwind
define qemuaot void @Fx55aa(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26496) %cpu) #0 section ".text.Fx55aa" {
entry:
  %rip.stack = alloca i64, align 8
  store i64 %rip, ptr %rip.stack, align 8, !tbaa !7
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca i64, align 8
  %tmp3.stack = alloca ptr, align 8
  %tmp4.stack = alloca ptr, align 8
  %tmp5.stack = alloca ptr, align 8
  %env = getelementptr i8, ptr %cpu, i64 11440
; ======== TCG [0] ld_i64 [t0],env:0xfffffffffffffff8 ========
  %T0.envptr = getelementptr i8, ptr %env, i64 -8, !tcg.op !10
  %T0.envval = load i64, ptr %T0.envptr, align 8, !tbaa !11, !tcg.op !10
  store i64 %T0.envval, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !10
; ======== TCG [1] qemu_ld_i64 [t1],t0,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B ========
  %T1.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !13
  %T1.tmp0.ptr = inttoptr i64 %T1.tmp0 to ptr, !tcg.op !13
  %T1.ld = load atomic i64, ptr %T1.tmp0.ptr monotonic, align 8, !tbaa !14, !tcg.op !13
  store i64 %T1.ld, ptr %tmp1.stack, align 8, !tbaa !7, !tcg.op !13
; ======== TCG [2] add_i64 [t0],t0,0x8 ========
  %T2.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !16
  %T2.out = add i64 %T2.tmp0, 8, !tcg.op !16
  store i64 %T2.out, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !16
; ======== TCG [3] qemu_ld_i64 [t2],t0,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B ========
  %T3.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !17
  %T3.tmp0.ptr = inttoptr i64 %T3.tmp0 to ptr, !tcg.op !17
  %T3.ld = load atomic i64, ptr %T3.tmp0.ptr monotonic, align 8, !tbaa !14, !tcg.op !17
  store i64 %T3.ld, ptr %tmp2.stack, align 8, !tbaa !7, !tcg.op !17
; ======== TCG [4] add_i64 [t0],t0,0x8 ========
  %T4.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !18
  %T4.out = add i64 %T4.tmp0, 8, !tcg.op !18
  store i64 %T4.out, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !18
; ======== TCG [5] st_i64 t0,env:0xfffffffffffffff8 ========
  %T5.tmp0 = load i64, ptr %tmp0.stack, align 8, !tbaa !7, !tcg.op !19
  %T5.envptr = getelementptr i8, ptr %env, i64 -8, !tcg.op !19
  store i64 %T5.tmp0, ptr %T5.envptr, align 8, !tbaa !11, !tcg.op !19
; ======== TCG [6] brcond_i64 rip,t2,ne,L0 ========
  %T6.rip = load i64, ptr %rip.stack, align 8, !tbaa !7, !tcg.op !20
  %T6.tmp2 = load i64, ptr %tmp2.stack, align 8, !tbaa !7, !tcg.op !20
  %T6.bool = icmp ne i64 %T6.rip, %T6.tmp2, !tcg.op !20
  br i1 %T6.bool, label %bb_L0, label %bb_false, !tcg.op !20

bb_false:                                         ; preds = %entry
; ======== TCG [7] tail_call_qemuaot t1 VEC_ARGS: ========
  %T7.loaded_fn = load ptr, ptr %tmp1.stack, align 8, !tcg.op !21
  %T7.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !7, !tcg.op !21
  tail call qemuaot void %T7.loaded_fn(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T7.rip.stack, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr %cpu), !tcg.op !21
  ret void, !tcg.op !21

bb_L0:                                            ; preds = %entry
; ======== TCG [9] func_addr t3,helper_jmp_ind ========
  store ptr @helper_jmp_ind_qemuaot, ptr %tmp3.stack, align 8, !tbaa !7, !tcg.op !22
; ======== TCG [10] func_addr t4,jmp_ind_callback ========
  store ptr @jmp_ind_callback_qemuaot, ptr %tmp4.stack, align 8, !tbaa !7, !tcg.op !23
; ======== TCG [11] func_addr t5,0x55aa,0x1 ========
  store ptr @trampoline_helper_jit, ptr %tmp5.stack, align 8, !tbaa !7, !tcg.op !24
; ======== TCG [12] tail_call_qemuaot t3,env,rip,t5,t4 VEC_ARGS: ========
  %T12.loaded_fn = load ptr, ptr %tmp3.stack, align 8, !tcg.op !25
  %T12.rip.stack = load i64, ptr %rip.stack, align 8, !tbaa !7, !tcg.op !25
  %T12.vector_insert = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm0, i64 0), !tcg.op !25
  %T12.vector_insert1 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm0_h, i64 0), !tcg.op !25
  %T12.vector_insert2 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm1, i64 0), !tcg.op !25
  %T12.vector_insert3 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm1_h, i64 0), !tcg.op !25
  %T12.vector_insert4 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm2, i64 0), !tcg.op !25
  %T12.vector_insert5 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm2_h, i64 0), !tcg.op !25
  %T12.vector_insert6 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm3, i64 0), !tcg.op !25
  %T12.vector_insert7 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm3_h, i64 0), !tcg.op !25
  %T12.vector_insert8 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm4, i64 0), !tcg.op !25
  %T12.vector_insert9 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm4_h, i64 0), !tcg.op !25
  %T12.vector_insert10 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm5, i64 0), !tcg.op !25
  %T12.vector_insert11 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm5_h, i64 0), !tcg.op !25
  %T12.vector_insert12 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm6, i64 0), !tcg.op !25
  %T12.vector_insert13 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm6_h, i64 0), !tcg.op !25
  %T12.vector_insert14 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm7, i64 0), !tcg.op !25
  %T12.vector_insert15 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm7_h, i64 0), !tcg.op !25
  %T12.vector_insert16 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm8, i64 0), !tcg.op !25
  %T12.vector_insert17 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm8_h, i64 0), !tcg.op !25
  %T12.vector_insert18 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm9, i64 0), !tcg.op !25
  %T12.vector_insert19 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm9_h, i64 0), !tcg.op !25
  %T12.vector_insert20 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm10, i64 0), !tcg.op !25
  %T12.vector_insert21 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm10_h, i64 0), !tcg.op !25
  %T12.vector_insert22 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm11, i64 0), !tcg.op !25
  %T12.vector_insert23 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm11_h, i64 0), !tcg.op !25
  %T12.vector_insert24 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm12, i64 0), !tcg.op !25
  %T12.vector_insert25 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm12_h, i64 0), !tcg.op !25
  %T12.vector_insert26 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %xmm13, i64 0), !tcg.op !25
  %T12.vector_insert27 = call <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64> poison, <2 x i64> %ymm13_h, i64 0), !tcg.op !25
  %T12.env_val = ptrtoint ptr %env to i64, !tcg.op !25
  %T12.env_pointer = add i64 %T12.env_val, 0, !tcg.op !25
  %T12.rip = load i64, ptr %rip.stack, align 8, !tbaa !7, !tcg.op !25
  %T12.tmp5 = load i64, ptr %tmp5.stack, align 8, !tbaa !7, !tcg.op !25
  %T12.tmp4 = load i64, ptr %tmp4.stack, align 8, !tbaa !7, !tcg.op !25
  tail call qemuaot void %T12.loaded_fn(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %T12.rip.stack, <vscale x 1 x i64> %T12.vector_insert, <vscale x 1 x i64> %T12.vector_insert1, <vscale x 1 x i64> %T12.vector_insert2, <vscale x 1 x i64> %T12.vector_insert3, <vscale x 1 x i64> %T12.vector_insert4, <vscale x 1 x i64> %T12.vector_insert5, <vscale x 1 x i64> %T12.vector_insert6, <vscale x 1 x i64> %T12.vector_insert7, <vscale x 1 x i64> %T12.vector_insert8, <vscale x 1 x i64> %T12.vector_insert9, <vscale x 1 x i64> %T12.vector_insert10, <vscale x 1 x i64> %T12.vector_insert11, <vscale x 1 x i64> %T12.vector_insert12, <vscale x 1 x i64> %T12.vector_insert13, <vscale x 1 x i64> %T12.vector_insert14, <vscale x 1 x i64> %T12.vector_insert15, <vscale x 1 x i64> %T12.vector_insert16, <vscale x 1 x i64> %T12.vector_insert17, <vscale x 1 x i64> %T12.vector_insert18, <vscale x 1 x i64> %T12.vector_insert19, <vscale x 1 x i64> %T12.vector_insert20, <vscale x 1 x i64> %T12.vector_insert21, <vscale x 1 x i64> %T12.vector_insert22, <vscale x 1 x i64> %T12.vector_insert23, <vscale x 1 x i64> %T12.vector_insert24, <vscale x 1 x i64> %T12.vector_insert25, <vscale x 1 x i64> %T12.vector_insert26, <vscale x 1 x i64> %T12.vector_insert27, ptr %cpu, i64 %T12.env_pointer, i64 %T12.rip, i64 %T12.tmp5, i64 %T12.tmp4), !tcg.op !25
  ret void, !tcg.op !25
}

; Function Attrs: nounwind vscale_range(2,1024)
define qemuaot void @helper_jmp_ind_qemuaot(i64 noundef %rax, i64 noundef %rcx, i64 noundef %rdx, i64 noundef %rbx, i64 noundef %rsp, i64 noundef %rbp, i64 noundef %rsi, i64 noundef %rdi, i64 noundef %r8, i64 noundef %r9, i64 noundef %r10, i64 noundef %r11, i64 noundef %r12, i64 noundef %r13, i64 noundef %r14, i64 noundef %r15, i64 noundef %src, i64 noundef %dst, i32 noundef signext %op, i64 noundef %rip, <vscale x 1 x i64> noundef %xmm0.coerce, <vscale x 1 x i64> noundef %ymm0_h.coerce, <vscale x 1 x i64> noundef %xmm1.coerce, <vscale x 1 x i64> noundef %ymm1_h.coerce, <vscale x 1 x i64> noundef %xmm2.coerce, <vscale x 1 x i64> noundef %ymm2_h.coerce, <vscale x 1 x i64> noundef %xmm3.coerce, <vscale x 1 x i64> noundef %ymm3_h.coerce, <vscale x 1 x i64> noundef %xmm4.coerce, <vscale x 1 x i64> noundef %ymm4_h.coerce, <vscale x 1 x i64> noundef %xmm5.coerce, <vscale x 1 x i64> noundef %ymm5_h.coerce, <vscale x 1 x i64> noundef %xmm6.coerce, <vscale x 1 x i64> noundef %ymm6_h.coerce, <vscale x 1 x i64> noundef %xmm7.coerce, <vscale x 1 x i64> noundef %ymm7_h.coerce, <vscale x 1 x i64> noundef %xmm8.coerce, <vscale x 1 x i64> noundef %ymm8_h.coerce, <vscale x 1 x i64> noundef %xmm9.coerce, <vscale x 1 x i64> noundef %ymm9_h.coerce, <vscale x 1 x i64> noundef %xmm10.coerce, <vscale x 1 x i64> noundef %ymm10_h.coerce, <vscale x 1 x i64> noundef %xmm11.coerce, <vscale x 1 x i64> noundef %ymm11_h.coerce, <vscale x 1 x i64> noundef %xmm12.coerce, <vscale x 1 x i64> noundef %ymm12_h.coerce, <vscale x 1 x i64> noundef %xmm13.coerce, <vscale x 1 x i64> noundef %ymm13_h.coerce, i64 noundef %cpu, i64 noundef %env, i64 noundef %target_addr, i64 noundef %trampoline_helper_jit, i64 noundef %jmp_ind_callback) local_unnamed_addr #1 {
entry:
  %0 = atomicrmw add ptr getelementptr inbounds nuw (i8, ptr @aot_map, i64 8), i32 1 seq_cst, align 8
  %1 = load atomic i64, ptr @aot_map seq_cst, align 8
  %2 = inttoptr i64 %1 to ptr
  %3 = inttoptr i64 %target_addr to ptr
  %conv.i107 = trunc i64 %target_addr to i32
  %cmp.i88 = icmp ugt i32 %conv.i107, 1
  br i1 %cmp.i88, label %if.end2.i, label %if.then1.i, !prof !26

if.then1.i:                                       ; preds = %entry
  br label %if.end2.i

if.end2.i:                                        ; preds = %if.then1.i, %entry
  %hash_value.0.i = phi i32 [ 2, %if.then1.i ], [ %conv.i107, %entry ]
  %mul.i = mul i32 %hash_value.0.i, 11
  %mod.i = getelementptr inbounds nuw i8, ptr %2, i64 8
  %4 = load i32, ptr %mod.i, align 8, !tbaa !27
  %rem.i = urem i32 %mul.i, %4
  %hashes.i89 = getelementptr inbounds nuw i8, ptr %2, i64 40
  %5 = load ptr, ptr %hashes.i89, align 8, !tbaa !35
  %idxprom.i90.pn111 = zext i32 %rem.i to i64
  %node_hash.0.in.i112 = getelementptr inbounds nuw i32, ptr %5, i64 %idxprom.i90.pn111
  %node_hash.0.i113 = load i32, ptr %node_hash.0.in.i112, align 4, !tbaa !36
  %cmp4.not.i114 = icmp eq i32 %node_hash.0.i113, 0
  br i1 %cmp4.not.i114, label %g_hash_table_lookup_node_qemuaot.exit, label %while.body.i.lr.ph

while.body.i.lr.ph:                               ; preds = %if.end2.i
  %keys.i = getelementptr inbounds nuw i8, ptr %2, i64 32
  %have_big_keys.i = getelementptr inbounds nuw i8, ptr %2, i64 24
  %mask.i = getelementptr inbounds nuw i8, ptr %2, i64 12
  br label %while.body.i

while.body.i:                                     ; preds = %while.body.i.lr.ph, %if.end20.i
  %node_hash.0.i119 = phi i32 [ %node_hash.0.i113, %while.body.i.lr.ph ], [ %node_hash.0.i, %if.end20.i ]
  %node_index.0.i118 = phi i32 [ %rem.i, %while.body.i.lr.ph ], [ %and.i, %if.end20.i ]
  %step.0.i117 = phi i32 [ 0, %while.body.i.lr.ph ], [ %inc.i, %if.end20.i ]
  %have_tombstone.0.i116 = phi i32 [ 0, %while.body.i.lr.ph ], [ %have_tombstone.1.i, %if.end20.i ]
  %first_tombstone.0.i115 = phi i32 [ 0, %while.body.i.lr.ph ], [ %first_tombstone.1.i, %if.end20.i ]
  %cmp6.i = icmp eq i32 %node_hash.0.i119, %hash_value.0.i
  br i1 %cmp6.i, label %if.then8.i, label %if.else14.i

if.then8.i:                                       ; preds = %while.body.i
  %6 = load ptr, ptr %keys.i, align 8, !tbaa !37
  %bf.load.i92 = load i8, ptr %have_big_keys.i, align 8
  %bf.clear.i93 = and i8 %bf.load.i92, 1
  %tobool.not.i = icmp eq i8 %bf.clear.i93, 0
  %idx.ext1.i = zext i32 %node_index.0.i118 to i64
  br i1 %tobool.not.i, label %cond.false.i, label %cond.true.i95

cond.true.i95:                                    ; preds = %if.then8.i
  %add.ptr.i = getelementptr inbounds nuw ptr, ptr %6, i64 %idx.ext1.i
  %7 = load ptr, ptr %add.ptr.i, align 8, !tbaa !38
  br label %g_hash_table_fetch_key_or_value.exit

cond.false.i:                                     ; preds = %if.then8.i
  %add.ptr2.i = getelementptr inbounds nuw i32, ptr %6, i64 %idx.ext1.i
  %8 = load i32, ptr %add.ptr2.i, align 4, !tbaa !36
  %conv.i = zext i32 %8 to i64
  %9 = inttoptr i64 %conv.i to ptr
  br label %g_hash_table_fetch_key_or_value.exit

g_hash_table_fetch_key_or_value.exit:             ; preds = %cond.true.i95, %cond.false.i
  %cond.i96 = phi ptr [ %7, %cond.true.i95 ], [ %9, %cond.false.i ]
  %cmp10.not.i = icmp eq ptr %cond.i96, %3
  br i1 %cmp10.not.i, label %g_hash_table_lookup_node_qemuaot.exit, label %if.end20.i

if.else14.i:                                      ; preds = %while.body.i
  %cmp15.i = icmp ne i32 %node_hash.0.i119, 1
  %tobool17.i = icmp ne i32 %have_tombstone.0.i116, 0
  %or.cond.i = select i1 %cmp15.i, i1 true, i1 %tobool17.i
  %spec.select.i = select i1 %or.cond.i, i32 %first_tombstone.0.i115, i32 %node_index.0.i118
  %spec.select53.i = select i1 %or.cond.i, i32 %have_tombstone.0.i116, i32 1
  br label %if.end20.i

if.end20.i:                                       ; preds = %if.else14.i, %g_hash_table_fetch_key_or_value.exit
  %first_tombstone.1.i = phi i32 [ %first_tombstone.0.i115, %g_hash_table_fetch_key_or_value.exit ], [ %spec.select.i, %if.else14.i ]
  %have_tombstone.1.i = phi i32 [ %have_tombstone.0.i116, %g_hash_table_fetch_key_or_value.exit ], [ %spec.select53.i, %if.else14.i ]
  %inc.i = add i32 %step.0.i117, 1
  %add.i = add i32 %node_index.0.i118, %inc.i
  %10 = load i32, ptr %mask.i, align 4, !tbaa !39
  %and.i = and i32 %10, %add.i
  %idxprom.i90.pn = zext i32 %and.i to i64
  %node_hash.0.in.i = getelementptr inbounds nuw i32, ptr %5, i64 %idxprom.i90.pn
  %node_hash.0.i = load i32, ptr %node_hash.0.in.i, align 4, !tbaa !36
  %cmp4.not.i = icmp eq i32 %node_hash.0.i, 0
  br i1 %cmp4.not.i, label %while.end.i.loopexit, label %while.body.i, !llvm.loop !40

while.end.i.loopexit:                             ; preds = %if.end20.i
  %11 = icmp eq i32 %have_tombstone.1.i, 0
  %12 = select i1 %11, i32 %and.i, i32 %first_tombstone.1.i
  br label %g_hash_table_lookup_node_qemuaot.exit

g_hash_table_lookup_node_qemuaot.exit:            ; preds = %g_hash_table_fetch_key_or_value.exit, %if.end2.i, %while.end.i.loopexit
  %retval.3.i = phi i32 [ %rem.i, %if.end2.i ], [ %12, %while.end.i.loopexit ], [ %node_index.0.i118, %g_hash_table_fetch_key_or_value.exit ]
  %idxprom.i = zext i32 %retval.3.i to i64
  %arrayidx.i = getelementptr inbounds nuw i32, ptr %5, i64 %idxprom.i
  %13 = load i32, ptr %arrayidx.i, align 4, !tbaa !36
  %cmp.i = icmp ugt i32 %13, 1
  br i1 %cmp.i, label %cond.true.i, label %g_hash_table_lookup_qemuaot.exit

cond.true.i:                                      ; preds = %g_hash_table_lookup_node_qemuaot.exit
  %values.i = getelementptr inbounds nuw i8, ptr %2, i64 48
  %14 = load ptr, ptr %values.i, align 8, !tbaa !42
  %have_big_values.i = getelementptr inbounds nuw i8, ptr %2, i64 24
  %bf.load.i = load i8, ptr %have_big_values.i, align 8
  %15 = and i8 %bf.load.i, 2
  %tobool.not.i97 = icmp eq i8 %15, 0
  br i1 %tobool.not.i97, label %cond.false.i102, label %cond.true.i98

cond.true.i98:                                    ; preds = %cond.true.i
  %add.ptr.i100 = getelementptr inbounds nuw ptr, ptr %14, i64 %idxprom.i
  %16 = load ptr, ptr %add.ptr.i100, align 8, !tbaa !38
  %17 = ptrtoint ptr %16 to i64
  br label %g_hash_table_lookup_qemuaot.exit

cond.false.i102:                                  ; preds = %cond.true.i
  %add.ptr2.i104 = getelementptr inbounds nuw i32, ptr %14, i64 %idxprom.i
  %18 = load i32, ptr %add.ptr2.i104, align 4, !tbaa !36
  %conv.i105 = zext i32 %18 to i64
  br label %g_hash_table_lookup_qemuaot.exit

g_hash_table_lookup_qemuaot.exit:                 ; preds = %cond.false.i102, %cond.true.i98, %g_hash_table_lookup_node_qemuaot.exit
  %cond.i = phi i64 [ 0, %g_hash_table_lookup_node_qemuaot.exit ], [ %17, %cond.true.i98 ], [ %conv.i105, %cond.false.i102 ]
  %19 = atomicrmw add ptr getelementptr inbounds nuw (i8, ptr @aot_map, i64 8), i32 -1 seq_cst, align 8
  %20 = inttoptr i64 %jmp_ind_callback to ptr
  tail call qemuaot void %20(i64 noundef %rax, i64 noundef %rcx, i64 noundef %rdx, i64 noundef %rbx, i64 noundef %rsp, i64 noundef %rbp, i64 noundef %rsi, i64 noundef %rdi, i64 noundef %r8, i64 noundef %r9, i64 noundef %r10, i64 noundef %r11, i64 noundef %r12, i64 noundef %r13, i64 noundef %r14, i64 noundef %r15, i64 noundef %src, i64 noundef %dst, i32 noundef signext %op, i64 noundef %target_addr, <vscale x 1 x i64> noundef %xmm0.coerce, <vscale x 1 x i64> noundef %ymm0_h.coerce, <vscale x 1 x i64> noundef %xmm1.coerce, <vscale x 1 x i64> noundef %ymm1_h.coerce, <vscale x 1 x i64> noundef %xmm2.coerce, <vscale x 1 x i64> noundef %ymm2_h.coerce, <vscale x 1 x i64> noundef %xmm3.coerce, <vscale x 1 x i64> noundef %ymm3_h.coerce, <vscale x 1 x i64> noundef %xmm4.coerce, <vscale x 1 x i64> noundef %ymm4_h.coerce, <vscale x 1 x i64> noundef %xmm5.coerce, <vscale x 1 x i64> noundef %ymm5_h.coerce, <vscale x 1 x i64> noundef %xmm6.coerce, <vscale x 1 x i64> noundef %ymm6_h.coerce, <vscale x 1 x i64> noundef %xmm7.coerce, <vscale x 1 x i64> noundef %ymm7_h.coerce, <vscale x 1 x i64> noundef %xmm8.coerce, <vscale x 1 x i64> noundef %ymm8_h.coerce, <vscale x 1 x i64> noundef %xmm9.coerce, <vscale x 1 x i64> noundef %ymm9_h.coerce, <vscale x 1 x i64> noundef %xmm10.coerce, <vscale x 1 x i64> noundef %ymm10_h.coerce, <vscale x 1 x i64> noundef %xmm11.coerce, <vscale x 1 x i64> noundef %ymm11_h.coerce, <vscale x 1 x i64> noundef %xmm12.coerce, <vscale x 1 x i64> noundef %ymm12_h.coerce, <vscale x 1 x i64> noundef %xmm13.coerce, <vscale x 1 x i64> noundef %ymm13_h.coerce, i64 noundef %cpu, i64 noundef %cond.i, i64 noundef %trampoline_helper_jit) #3
  ret void
}

; Function Attrs: nounwind vscale_range(2,1024)
define weak qemuaot void @jmp_ind_callback_qemuaot(i64 noundef %rax, i64 noundef %rcx, i64 noundef %rdx, i64 noundef %rbx, i64 noundef %rsp, i64 noundef %rbp, i64 noundef %rsi, i64 noundef %rdi, i64 noundef %r8, i64 noundef %r9, i64 noundef %r10, i64 noundef %r11, i64 noundef %r12, i64 noundef %r13, i64 noundef %r14, i64 noundef %r15, i64 noundef %src, i64 noundef %dst, i32 noundef signext %op, i64 noundef %rip, <vscale x 1 x i64> noundef %xmm0.coerce, <vscale x 1 x i64> noundef %ymm0_h.coerce, <vscale x 1 x i64> noundef %xmm1.coerce, <vscale x 1 x i64> noundef %ymm1_h.coerce, <vscale x 1 x i64> noundef %xmm2.coerce, <vscale x 1 x i64> noundef %ymm2_h.coerce, <vscale x 1 x i64> noundef %xmm3.coerce, <vscale x 1 x i64> noundef %ymm3_h.coerce, <vscale x 1 x i64> noundef %xmm4.coerce, <vscale x 1 x i64> noundef %ymm4_h.coerce, <vscale x 1 x i64> noundef %xmm5.coerce, <vscale x 1 x i64> noundef %ymm5_h.coerce, <vscale x 1 x i64> noundef %xmm6.coerce, <vscale x 1 x i64> noundef %ymm6_h.coerce, <vscale x 1 x i64> noundef %xmm7.coerce, <vscale x 1 x i64> noundef %ymm7_h.coerce, <vscale x 1 x i64> noundef %xmm8.coerce, <vscale x 1 x i64> noundef %ymm8_h.coerce, <vscale x 1 x i64> noundef %xmm9.coerce, <vscale x 1 x i64> noundef %ymm9_h.coerce, <vscale x 1 x i64> noundef %xmm10.coerce, <vscale x 1 x i64> noundef %ymm10_h.coerce, <vscale x 1 x i64> noundef %xmm11.coerce, <vscale x 1 x i64> noundef %ymm11_h.coerce, <vscale x 1 x i64> noundef %xmm12.coerce, <vscale x 1 x i64> noundef %ymm12_h.coerce, <vscale x 1 x i64> noundef %xmm13.coerce, <vscale x 1 x i64> noundef %ymm13_h.coerce, i64 noundef %cpu_param, i64 noundef %host_addr, i64 noundef %trampoline_helper_jit) local_unnamed_addr #1 {
entry:
  %tobool.not = icmp eq i64 %host_addr, 0
  br i1 %tobool.not, label %if.else, label %if.then

if.then:                                          ; preds = %entry
  %0 = inttoptr i64 %host_addr to ptr
  tail call qemuaot void %0(i64 noundef %rax, i64 noundef %rcx, i64 noundef %rdx, i64 noundef %rbx, i64 noundef %rsp, i64 noundef %rbp, i64 noundef %rsi, i64 noundef %rdi, i64 noundef %r8, i64 noundef %r9, i64 noundef %r10, i64 noundef %r11, i64 noundef %r12, i64 noundef %r13, i64 noundef %r14, i64 noundef %r15, i64 noundef %src, i64 noundef %dst, i32 noundef signext %op, i64 noundef %rip, <vscale x 1 x i64> noundef %xmm0.coerce, <vscale x 1 x i64> noundef %ymm0_h.coerce, <vscale x 1 x i64> noundef %xmm1.coerce, <vscale x 1 x i64> noundef %ymm1_h.coerce, <vscale x 1 x i64> noundef %xmm2.coerce, <vscale x 1 x i64> noundef %ymm2_h.coerce, <vscale x 1 x i64> noundef %xmm3.coerce, <vscale x 1 x i64> noundef %ymm3_h.coerce, <vscale x 1 x i64> noundef %xmm4.coerce, <vscale x 1 x i64> noundef %ymm4_h.coerce, <vscale x 1 x i64> noundef %xmm5.coerce, <vscale x 1 x i64> noundef %ymm5_h.coerce, <vscale x 1 x i64> noundef %xmm6.coerce, <vscale x 1 x i64> noundef %ymm6_h.coerce, <vscale x 1 x i64> noundef %xmm7.coerce, <vscale x 1 x i64> noundef %ymm7_h.coerce, <vscale x 1 x i64> noundef %xmm8.coerce, <vscale x 1 x i64> noundef %ymm8_h.coerce, <vscale x 1 x i64> noundef %xmm9.coerce, <vscale x 1 x i64> noundef %ymm9_h.coerce, <vscale x 1 x i64> noundef %xmm10.coerce, <vscale x 1 x i64> noundef %ymm10_h.coerce, <vscale x 1 x i64> noundef %xmm11.coerce, <vscale x 1 x i64> noundef %ymm11_h.coerce, <vscale x 1 x i64> noundef %xmm12.coerce, <vscale x 1 x i64> noundef %ymm12_h.coerce, <vscale x 1 x i64> noundef %xmm13.coerce, <vscale x 1 x i64> noundef %ymm13_h.coerce, i64 noundef %cpu_param) #3
  br label %return

if.else:                                          ; preds = %entry
  %1 = inttoptr i64 %trampoline_helper_jit to ptr
  %add = add i64 %cpu_param, 11440
  tail call qemuaot void %1(i64 noundef %rax, i64 noundef %rcx, i64 noundef %rdx, i64 noundef %rbx, i64 noundef %rsp, i64 noundef %rbp, i64 noundef %rsi, i64 noundef %rdi, i64 noundef %r8, i64 noundef %r9, i64 noundef %r10, i64 noundef %r11, i64 noundef %r12, i64 noundef %r13, i64 noundef %r14, i64 noundef %r15, i64 noundef %src, i64 noundef %dst, i32 noundef signext %op, i64 noundef %rip, <vscale x 1 x i64> noundef %xmm0.coerce, <vscale x 1 x i64> noundef %ymm0_h.coerce, <vscale x 1 x i64> noundef %xmm1.coerce, <vscale x 1 x i64> noundef %ymm1_h.coerce, <vscale x 1 x i64> noundef %xmm2.coerce, <vscale x 1 x i64> noundef %ymm2_h.coerce, <vscale x 1 x i64> noundef %xmm3.coerce, <vscale x 1 x i64> noundef %ymm3_h.coerce, <vscale x 1 x i64> noundef %xmm4.coerce, <vscale x 1 x i64> noundef %ymm4_h.coerce, <vscale x 1 x i64> noundef %xmm5.coerce, <vscale x 1 x i64> noundef %ymm5_h.coerce, <vscale x 1 x i64> noundef %xmm6.coerce, <vscale x 1 x i64> noundef %ymm6_h.coerce, <vscale x 1 x i64> noundef %xmm7.coerce, <vscale x 1 x i64> noundef %ymm7_h.coerce, <vscale x 1 x i64> noundef %xmm8.coerce, <vscale x 1 x i64> noundef %ymm8_h.coerce, <vscale x 1 x i64> noundef %xmm9.coerce, <vscale x 1 x i64> noundef %ymm9_h.coerce, <vscale x 1 x i64> noundef %xmm10.coerce, <vscale x 1 x i64> noundef %ymm10_h.coerce, <vscale x 1 x i64> noundef %xmm11.coerce, <vscale x 1 x i64> noundef %ymm11_h.coerce, <vscale x 1 x i64> noundef %xmm12.coerce, <vscale x 1 x i64> noundef %ymm12_h.coerce, <vscale x 1 x i64> noundef %xmm13.coerce, <vscale x 1 x i64> noundef %ymm13_h.coerce, i64 noundef %cpu_param, i64 noundef %add, i64 noundef %rip) #3
  br label %return

return:                                           ; preds = %if.else, %if.then
  ret void
}

; Function Attrs: noinline nounwind
define qemuaot void @trampoline_helper_jit(i64 %rax, i64 %rcx, i64 %rdx, i64 %rbx, i64 %rsp, i64 %rbp, i64 %rsi, i64 %rdi, i64 %r8, i64 %r9, i64 %r10, i64 %r11, i64 %r12, i64 %r13, i64 %r14, i64 %r15, i64 %cc_src, i64 %cc_dst, i32 %cc_op, i64 %rip, <2 x i64> %xmm0, <2 x i64> %ymm0_h, <2 x i64> %xmm1, <2 x i64> %ymm1_h, <2 x i64> %xmm2, <2 x i64> %ymm2_h, <2 x i64> %xmm3, <2 x i64> %ymm3_h, <2 x i64> %xmm4, <2 x i64> %ymm4_h, <2 x i64> %xmm5, <2 x i64> %ymm5_h, <2 x i64> %xmm6, <2 x i64> %ymm6_h, <2 x i64> %xmm7, <2 x i64> %ymm7_h, <2 x i64> %xmm8, <2 x i64> %ymm8_h, <2 x i64> %xmm9, <2 x i64> %ymm9_h, <2 x i64> %xmm10, <2 x i64> %ymm10_h, <2 x i64> %xmm11, <2 x i64> %ymm11_h, <2 x i64> %xmm12, <2 x i64> %ymm12_h, <2 x i64> %xmm13, <2 x i64> %ymm13_h, ptr align 8 dereferenceable(26496) %cpu, i64 %arg0, i64 %arg1) #0 section ".text.trampoline" {
entry:
  %rip.stack = alloca i64, align 8
  store i64 %rip, ptr %rip.stack, align 8, !tbaa !7
  %tmp0.stack = alloca i64, align 8
  %tmp1.stack = alloca i64, align 8
  %tmp2.stack = alloca i64, align 8
  %env = getelementptr i8, ptr %cpu, i64 11440
; ======== TCG [0] st_i64 rax,env ========
  %T0.envptr = getelementptr i8, ptr %env, i64 0, !tcg.op !43
  store i64 %rax, ptr %T0.envptr, align 16, !tbaa !11, !tcg.op !43
; ======== TCG [1] st_i64 rcx,env:0x8 ========
  %T1.envptr = getelementptr i8, ptr %env, i64 8, !tcg.op !44
  store i64 %rcx, ptr %T1.envptr, align 8, !tbaa !11, !tcg.op !44
; ======== TCG [2] st_i64 rdx,env:0x10 ========
  %T2.envptr = getelementptr i8, ptr %env, i64 16, !tcg.op !45
  store i64 %rdx, ptr %T2.envptr, align 16, !tbaa !11, !tcg.op !45
; ======== TCG [3] st_i64 rbx,env:0x18 ========
  %T3.envptr = getelementptr i8, ptr %env, i64 24, !tcg.op !46
  store i64 %rbx, ptr %T3.envptr, align 8, !tbaa !11, !tcg.op !46
; ======== TCG [4] st_i64 rsp,env:0x20 ========
  %T4.envptr = getelementptr i8, ptr %env, i64 32, !tcg.op !47
  store i64 %rsp, ptr %T4.envptr, align 16, !tbaa !11, !tcg.op !47
; ======== TCG [5] st_i64 rbp,env:0x28 ========
  %T5.envptr = getelementptr i8, ptr %env, i64 40, !tcg.op !48
  store i64 %rbp, ptr %T5.envptr, align 8, !tbaa !11, !tcg.op !48
; ======== TCG [6] st_i64 rsi,env:0x30 ========
  %T6.envptr = getelementptr i8, ptr %env, i64 48, !tcg.op !49
  store i64 %rsi, ptr %T6.envptr, align 16, !tbaa !11, !tcg.op !49
; ======== TCG [7] st_i64 rdi,env:0x38 ========
  %T7.envptr = getelementptr i8, ptr %env, i64 56, !tcg.op !50
  store i64 %rdi, ptr %T7.envptr, align 8, !tbaa !11, !tcg.op !50
; ======== TCG [8] st_i64 r8,env:0x40 ========
  %T8.envptr = getelementptr i8, ptr %env, i64 64, !tcg.op !51
  store i64 %r8, ptr %T8.envptr, align 16, !tbaa !11, !tcg.op !51
; ======== TCG [9] st_i64 r9,env:0x48 ========
  %T9.envptr = getelementptr i8, ptr %env, i64 72, !tcg.op !52
  store i64 %r9, ptr %T9.envptr, align 8, !tbaa !11, !tcg.op !52
; ======== TCG [10] st_i64 r10,env:0x50 ========
  %T10.envptr = getelementptr i8, ptr %env, i64 80, !tcg.op !53
  store i64 %r10, ptr %T10.envptr, align 16, !tbaa !11, !tcg.op !53
; ======== TCG [11] st_i64 r11,env:0x58 ========
  %T11.envptr = getelementptr i8, ptr %env, i64 88, !tcg.op !54
  store i64 %r11, ptr %T11.envptr, align 8, !tbaa !11, !tcg.op !54
; ======== TCG [12] st_i64 r12,env:0x60 ========
  %T12.envptr = getelementptr i8, ptr %env, i64 96, !tcg.op !55
  store i64 %r12, ptr %T12.envptr, align 16, !tbaa !11, !tcg.op !55
; ======== TCG [13] st_i64 r13,env:0x68 ========
  %T13.envptr = getelementptr i8, ptr %env, i64 104, !tcg.op !56
  store i64 %r13, ptr %T13.envptr, align 8, !tbaa !11, !tcg.op !56
; ======== TCG [14] st_i64 r14,env:0x70 ========
  %T14.envptr = getelementptr i8, ptr %env, i64 112, !tcg.op !57
  store i64 %r14, ptr %T14.envptr, align 16, !tbaa !11, !tcg.op !57
; ======== TCG [15] st_i64 r15,env:0x78 ========
  %T15.envptr = getelementptr i8, ptr %env, i64 120, !tcg.op !58
  store i64 %r15, ptr %T15.envptr, align 8, !tbaa !11, !tcg.op !58
; ======== TCG [16] st_i64 cc_src,env:0x98 ========
  %T16.envptr = getelementptr i8, ptr %env, i64 152, !tcg.op !59
  store i64 %cc_src, ptr %T16.envptr, align 8, !tbaa !11, !tcg.op !59
; ======== TCG [17] st_i64 cc_dst,env:0x90 ========
  %T17.envptr = getelementptr i8, ptr %env, i64 144, !tcg.op !60
  store i64 %cc_dst, ptr %T17.envptr, align 16, !tbaa !11, !tcg.op !60
; ======== TCG [18] st_i32 cc_op,env:0xa8 ========
  %T18.envptr = getelementptr i8, ptr %env, i64 168, !tcg.op !61
  store i32 %cc_op, ptr %T18.envptr, align 8, !tbaa !11, !tcg.op !61
; ======== TCG [19] st_i64 rip,env:0x80 ========
  %T19.rip = load i64, ptr %rip.stack, align 8, !tbaa !7, !tcg.op !62
  %T19.envptr = getelementptr i8, ptr %env, i64 128, !tcg.op !62
  store i64 %T19.rip, ptr %T19.envptr, align 16, !tbaa !11, !tcg.op !62
; ======== TCG [20] st_vec v128,e8,v0,env:0x360 ========
  %T20.envptr = getelementptr i8, ptr %env, i64 864, !tcg.op !63
  store <2 x i64> %xmm0, ptr %T20.envptr, align 16, !tbaa !11, !tcg.op !63
; ======== TCG [21] st_vec v128,e8,v1,env:0x370 ========
  %T21.envptr = getelementptr i8, ptr %env, i64 880, !tcg.op !64
  store <2 x i64> %ymm0_h, ptr %T21.envptr, align 16, !tbaa !11, !tcg.op !64
; ======== TCG [22] st_vec v128,e8,v2,env:0x3a0 ========
  %T22.envptr = getelementptr i8, ptr %env, i64 928, !tcg.op !65
  store <2 x i64> %xmm1, ptr %T22.envptr, align 16, !tbaa !11, !tcg.op !65
; ======== TCG [23] st_vec v128,e8,v3,env:0x3b0 ========
  %T23.envptr = getelementptr i8, ptr %env, i64 944, !tcg.op !66
  store <2 x i64> %ymm1_h, ptr %T23.envptr, align 16, !tbaa !11, !tcg.op !66
; ======== TCG [24] st_vec v128,e8,v4,env:0x3e0 ========
  %T24.envptr = getelementptr i8, ptr %env, i64 992, !tcg.op !67
  store <2 x i64> %xmm2, ptr %T24.envptr, align 16, !tbaa !11, !tcg.op !67
; ======== TCG [25] st_vec v128,e8,v5,env:0x3f0 ========
  %T25.envptr = getelementptr i8, ptr %env, i64 1008, !tcg.op !68
  store <2 x i64> %ymm2_h, ptr %T25.envptr, align 16, !tbaa !11, !tcg.op !68
; ======== TCG [26] st_vec v128,e8,v6,env:0x420 ========
  %T26.envptr = getelementptr i8, ptr %env, i64 1056, !tcg.op !69
  store <2 x i64> %xmm3, ptr %T26.envptr, align 16, !tbaa !11, !tcg.op !69
; ======== TCG [27] st_vec v128,e8,v7,env:0x430 ========
  %T27.envptr = getelementptr i8, ptr %env, i64 1072, !tcg.op !70
  store <2 x i64> %ymm3_h, ptr %T27.envptr, align 16, !tbaa !11, !tcg.op !70
; ======== TCG [28] st_vec v128,e8,v8,env:0x460 ========
  %T28.envptr = getelementptr i8, ptr %env, i64 1120, !tcg.op !71
  store <2 x i64> %xmm4, ptr %T28.envptr, align 16, !tbaa !11, !tcg.op !71
; ======== TCG [29] st_vec v128,e8,v9,env:0x470 ========
  %T29.envptr = getelementptr i8, ptr %env, i64 1136, !tcg.op !72
  store <2 x i64> %ymm4_h, ptr %T29.envptr, align 16, !tbaa !11, !tcg.op !72
; ======== TCG [30] st_vec v128,e8,v10,env:0x4a0 ========
  %T30.envptr = getelementptr i8, ptr %env, i64 1184, !tcg.op !73
  store <2 x i64> %xmm5, ptr %T30.envptr, align 16, !tbaa !11, !tcg.op !73
; ======== TCG [31] st_vec v128,e8,v11,env:0x4b0 ========
  %T31.envptr = getelementptr i8, ptr %env, i64 1200, !tcg.op !74
  store <2 x i64> %ymm5_h, ptr %T31.envptr, align 16, !tbaa !11, !tcg.op !74
; ======== TCG [32] st_vec v128,e8,v12,env:0x4e0 ========
  %T32.envptr = getelementptr i8, ptr %env, i64 1248, !tcg.op !75
  store <2 x i64> %xmm6, ptr %T32.envptr, align 16, !tbaa !11, !tcg.op !75
; ======== TCG [33] st_vec v128,e8,v13,env:0x4f0 ========
  %T33.envptr = getelementptr i8, ptr %env, i64 1264, !tcg.op !76
  store <2 x i64> %ymm6_h, ptr %T33.envptr, align 16, !tbaa !11, !tcg.op !76
; ======== TCG [34] st_vec v128,e8,v14,env:0x520 ========
  %T34.envptr = getelementptr i8, ptr %env, i64 1312, !tcg.op !77
  store <2 x i64> %xmm7, ptr %T34.envptr, align 16, !tbaa !11, !tcg.op !77
; ======== TCG [35] st_vec v128,e8,v15,env:0x530 ========
  %T35.envptr = getelementptr i8, ptr %env, i64 1328, !tcg.op !78
  store <2 x i64> %ymm7_h, ptr %T35.envptr, align 16, !tbaa !11, !tcg.op !78
; ======== TCG [36] st_vec v128,e8,v16,env:0x560 ========
  %T36.envptr = getelementptr i8, ptr %env, i64 1376, !tcg.op !79
  store <2 x i64> %xmm8, ptr %T36.envptr, align 16, !tbaa !11, !tcg.op !79
; ======== TCG [37] st_vec v128,e8,v17,env:0x570 ========
  %T37.envptr = getelementptr i8, ptr %env, i64 1392, !tcg.op !80
  store <2 x i64> %ymm8_h, ptr %T37.envptr, align 16, !tbaa !11, !tcg.op !80
; ======== TCG [38] st_vec v128,e8,v18,env:0x5a0 ========
  %T38.envptr = getelementptr i8, ptr %env, i64 1440, !tcg.op !81
  store <2 x i64> %xmm9, ptr %T38.envptr, align 16, !tbaa !11, !tcg.op !81
; ======== TCG [39] st_vec v128,e8,v19,env:0x5b0 ========
  %T39.envptr = getelementptr i8, ptr %env, i64 1456, !tcg.op !82
  store <2 x i64> %ymm9_h, ptr %T39.envptr, align 16, !tbaa !11, !tcg.op !82
; ======== TCG [40] st_vec v128,e8,v20,env:0x5e0 ========
  %T40.envptr = getelementptr i8, ptr %env, i64 1504, !tcg.op !83
  store <2 x i64> %xmm10, ptr %T40.envptr, align 16, !tbaa !11, !tcg.op !83
; ======== TCG [41] st_vec v128,e8,v21,env:0x5f0 ========
  %T41.envptr = getelementptr i8, ptr %env, i64 1520, !tcg.op !84
  store <2 x i64> %ymm10_h, ptr %T41.envptr, align 16, !tbaa !11, !tcg.op !84
; ======== TCG [42] st_vec v128,e8,v22,env:0x620 ========
  %T42.envptr = getelementptr i8, ptr %env, i64 1568, !tcg.op !85
  store <2 x i64> %xmm11, ptr %T42.envptr, align 16, !tbaa !11, !tcg.op !85
; ======== TCG [43] st_vec v128,e8,v23,env:0x630 ========
  %T43.envptr = getelementptr i8, ptr %env, i64 1584, !tcg.op !86
  store <2 x i64> %ymm11_h, ptr %T43.envptr, align 16, !tbaa !11, !tcg.op !86
; ======== TCG [44] st_vec v128,e8,v24,env:0x660 ========
  %T44.envptr = getelementptr i8, ptr %env, i64 1632, !tcg.op !87
  store <2 x i64> %xmm12, ptr %T44.envptr, align 16, !tbaa !11, !tcg.op !87
; ======== TCG [45] st_vec v128,e8,v25,env:0x670 ========
  %T45.envptr = getelementptr i8, ptr %env, i64 1648, !tcg.op !88
  store <2 x i64> %ymm12_h, ptr %T45.envptr, align 16, !tbaa !11, !tcg.op !88
; ======== TCG [46] st_vec v128,e8,v26,env:0x6a0 ========
  %T46.envptr = getelementptr i8, ptr %env, i64 1696, !tcg.op !89
  store <2 x i64> %xmm13, ptr %T46.envptr, align 16, !tbaa !11, !tcg.op !89
; ======== TCG [47] st_vec v128,e8,v27,env:0x6b0 ========
  %T47.envptr = getelementptr i8, ptr %env, i64 1712, !tcg.op !90
  store <2 x i64> %ymm13_h, ptr %T47.envptr, align 16, !tbaa !11, !tcg.op !90
; ======== TCG [48] tail_call_default helper_jit,arg0,arg1 ========
  %T48.env = ptrtoint ptr %env to i64, !tcg.op !91
  call void asm "mv x7, $0", "r,~{x7}"(i64 %T48.env), !tcg.op !91
  tail call void @helper_jit(i64 %arg0, i64 %arg1), !tcg.op !91
  ret void, !tcg.op !91
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <vscale x 1 x i64> @llvm.vector.insert.nxv1i64.v2i64.i64(<vscale x 1 x i64>, <2 x i64>, i64 immarg) #2

declare void @helper_jit(i64, i64)

attributes #0 = { noinline nounwind "target-features"="+m,+a,+f,+d,+v" }
attributes #1 = { nounwind vscale_range(2,1024) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic-rv64" "target-features"="+64bit,+a,+d,+f,+m,+relax,+v,+zaamo,+zalrsc,+zicsr,+zmmul,+zve32f,+zve32x,+zve64d,+zve64f,+zve64x,+zvl128b,+zvl32b,+zvl64b,-b,-c,-e,-experimental-p,-experimental-smctr,-experimental-ssctr,-experimental-svukte,-experimental-xqccmp,-experimental-xqcia,-experimental-xqciac,-experimental-xqcibi,-experimental-xqcibm,-experimental-xqcicli,-experimental-xqcicm,-experimental-xqcics,-experimental-xqcicsr,-experimental-xqciint,-experimental-xqciio,-experimental-xqcilb,-experimental-xqcili,-experimental-xqcilia,-experimental-xqcilo,-experimental-xqcilsm,-experimental-xqcisim,-experimental-xqcisls,-experimental-xqcisync,-experimental-xrivosvisni,-experimental-xrivosvizip,-experimental-xsfmclic,-experimental-xsfsclic,-experimental-zalasr,-experimental-zicfilp,-experimental-zicfiss,-experimental-zvbc32e,-experimental-zvkgs,-experimental-zvqdotq,-h,-q,-sdext,-sdtrig,-sha,-shcounterenw,-shgatpa,-shlcofideleg,-shtvala,-shvsatpa,-shvstvala,-shvstvecd,-smaia,-smcdeleg,-smcntrpmf,-smcsrind,-smdbltrp,-smepmp,-smmpm,-smnpm,-smrnmi,-smstateen,-ssaia,-ssccfg,-ssccptr,-sscofpmf,-sscounterenw,-sscsrind,-ssdbltrp,-ssnpm,-sspm,-ssqosid,-ssstateen,-ssstrict,-sstc,-sstvala,-sstvecd,-ssu64xl,-supm,-svade,-svadu,-svbare,-svinval,-svnapot,-svpbmt,-svvptc,-xandesperf,-xandesvbfhcvt,-xandesvdot,-xandesvpackfph,-xandesvsintload,-xcvalu,-xcvbi,-xcvbitmanip,-xcvelw,-xcvmac,-xcvmem,-xcvsimd,-xmipscbop,-xmipscmov,-xmipslsp,-xsfcease,-xsfmm128t,-xsfmm16t,-xsfmm32a16f,-xsfmm32a32f,-xsfmm32a8f,-xsfmm32a8i,-xsfmm32t,-xsfmm64a64f,-xsfmm64t,-xsfmmbase,-xsfvcp,-xsfvfnrclipxfqf,-xsfvfwmaccqqq,-xsfvqmaccdod,-xsfvqmaccqoq,-xsifivecdiscarddlone,-xsifivecflushdlone,-xtheadba,-xtheadbb,-xtheadbs,-xtheadcmo,-xtheadcondmov,-xtheadfmemidx,-xtheadmac,-xtheadmemidx,-xtheadmempair,-xtheadsync,-xtheadvdot,-xventanacondops,-xwchc,-za128rs,-za64rs,-zabha,-zacas,-zama16b,-zawrs,-zba,-zbb,-zbc,-zbkb,-zbkc,-zbkx,-zbs,-zca,-zcb,-zcd,-zce,-zcf,-zclsd,-zcmop,-zcmp,-zcmt,-zdinx,-zfa,-zfbfmin,-zfh,-zfhmin,-zfinx,-zhinx,-zhinxmin,-zic64b,-zicbom,-zicbop,-zicboz,-ziccamoa,-ziccamoc,-ziccif,-zicclsm,-ziccrse,-zicntr,-zicond,-zifencei,-zihintntl,-zihintpause,-zihpm,-zilsd,-zimop,-zk,-zkn,-zknd,-zkne,-zknh,-zkr,-zks,-zksed,-zksh,-zkt,-ztso,-zvbb,-zvbc,-zvfbfmin,-zvfbfwma,-zvfh,-zvfhmin,-zvkb,-zvkg,-zvkn,-zvknc,-zvkned,-zvkng,-zvknha,-zvknhb,-zvks,-zvksc,-zvksed,-zvksg,-zvksh,-zvkt,-zvl1024b,-zvl16384b,-zvl2048b,-zvl256b,-zvl32768b,-zvl4096b,-zvl512b,-zvl65536b,-zvl8192b" }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind }

!llvm.ident = !{!0, !0}
!llvm.module.flags = !{!1, !2, !3, !5, !6}

!0 = !{!"<COMPILER_VERSION>"}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 1, !"target-abi", !"lp64d"}
!3 = distinct !{i32 6, !"riscv-isa", !4}
!4 = distinct !{!"rv64i2p1_m2p0_a2p1_f2p2_d2p2_v1p0_zicsr2p0_zmmul1p0_zaamo1p0_zalrsc1p0_zve32f1p0_zve32x1p0_zve64d1p0_zve64f1p0_zve64x1p0_zvl128b1p0_zvl32b1p0_zvl64b1p0"}
!5 = !{i32 8, !"PIC Level", i32 2}
!6 = !{i32 8, !"SmallDataLimit", i32 0}
!7 = !{!8, !8, i64 0}
!8 = !{!"SpillSlo", !9}
!9 = !{!"Root"}
!10 = !{!"[0] ld_i64 [t0],env:0xfffffffffffffff8"}
!11 = !{!12, !12, i64 0}
!12 = !{!"CPUState", !9}
!13 = !{!"[1] qemu_ld_i64 [t1],t0,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B"}
!14 = !{!15, !15, i64 0}
!15 = !{!"GuestMem", !9}
!16 = !{!"[2] add_i64 [t0],t0,0x8"}
!17 = !{!"[3] qemu_ld_i64 [t2],t0,attr-stg:ATOM_IFALIGN:ALIGN_8:ZERO:SRC8B"}
!18 = !{!"[4] add_i64 [t0],t0,0x8"}
!19 = !{!"[5] st_i64 t0,env:0xfffffffffffffff8"}
!20 = !{!"[6] brcond_i64 rip,t2,ne,L0"}
!21 = !{!"[7] tail_call_qemuaot t1 VEC_ARGS:"}
!22 = !{!"[9] func_addr t3,helper_jmp_ind"}
!23 = !{!"[10] func_addr t4,jmp_ind_callback"}
!24 = !{!"[11] func_addr t5,0x55aa,0x1"}
!25 = !{!"[12] tail_call_qemuaot t3,env,rip,t5,t4 VEC_ARGS:"}
!26 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!27 = !{!28, !32, i64 8}
!28 = !{!"_GHashTable", !29, i64 0, !32, i64 8, !32, i64 12, !32, i64 16, !32, i64 20, !32, i64 24, !32, i64 24, !33, i64 32, !34, i64 40, !33, i64 48, !33, i64 56, !33, i64 64, !32, i64 72, !32, i64 76, !33, i64 80, !33, i64 88}
!29 = !{!"long", !30, i64 0}
!30 = !{!"omnipotent char", !31, i64 0}
!31 = !{!"Simple C/C++ TBAA"}
!32 = !{!"int", !30, i64 0}
!33 = !{!"any pointer", !30, i64 0}
!34 = !{!"p1 int", !33, i64 0}
!35 = !{!28, !34, i64 40}
!36 = !{!32, !32, i64 0}
!37 = !{!28, !33, i64 32}
!38 = !{!33, !33, i64 0}
!39 = !{!28, !32, i64 12}
!40 = distinct !{!40, !41}
!41 = !{!"llvm.loop.mustprogress"}
!42 = !{!28, !33, i64 48}
!43 = !{!"[0] st_i64 rax,env"}
!44 = !{!"[1] st_i64 rcx,env:0x8"}
!45 = !{!"[2] st_i64 rdx,env:0x10"}
!46 = !{!"[3] st_i64 rbx,env:0x18"}
!47 = !{!"[4] st_i64 rsp,env:0x20"}
!48 = !{!"[5] st_i64 rbp,env:0x28"}
!49 = !{!"[6] st_i64 rsi,env:0x30"}
!50 = !{!"[7] st_i64 rdi,env:0x38"}
!51 = !{!"[8] st_i64 r8,env:0x40"}
!52 = !{!"[9] st_i64 r9,env:0x48"}
!53 = !{!"[10] st_i64 r10,env:0x50"}
!54 = !{!"[11] st_i64 r11,env:0x58"}
!55 = !{!"[12] st_i64 r12,env:0x60"}
!56 = !{!"[13] st_i64 r13,env:0x68"}
!57 = !{!"[14] st_i64 r14,env:0x70"}
!58 = !{!"[15] st_i64 r15,env:0x78"}
!59 = !{!"[16] st_i64 cc_src,env:0x98"}
!60 = !{!"[17] st_i64 cc_dst,env:0x90"}
!61 = !{!"[18] st_i32 cc_op,env:0xa8"}
!62 = !{!"[19] st_i64 rip,env:0x80"}
!63 = !{!"[20] st_vec v128,e8,v0,env:0x360"}
!64 = !{!"[21] st_vec v128,e8,v1,env:0x370"}
!65 = !{!"[22] st_vec v128,e8,v2,env:0x3a0"}
!66 = !{!"[23] st_vec v128,e8,v3,env:0x3b0"}
!67 = !{!"[24] st_vec v128,e8,v4,env:0x3e0"}
!68 = !{!"[25] st_vec v128,e8,v5,env:0x3f0"}
!69 = !{!"[26] st_vec v128,e8,v6,env:0x420"}
!70 = !{!"[27] st_vec v128,e8,v7,env:0x430"}
!71 = !{!"[28] st_vec v128,e8,v8,env:0x460"}
!72 = !{!"[29] st_vec v128,e8,v9,env:0x470"}
!73 = !{!"[30] st_vec v128,e8,v10,env:0x4a0"}
!74 = !{!"[31] st_vec v128,e8,v11,env:0x4b0"}
!75 = !{!"[32] st_vec v128,e8,v12,env:0x4e0"}
!76 = !{!"[33] st_vec v128,e8,v13,env:0x4f0"}
!77 = !{!"[34] st_vec v128,e8,v14,env:0x520"}
!78 = !{!"[35] st_vec v128,e8,v15,env:0x530"}
!79 = !{!"[36] st_vec v128,e8,v16,env:0x560"}
!80 = !{!"[37] st_vec v128,e8,v17,env:0x570"}
!81 = !{!"[38] st_vec v128,e8,v18,env:0x5a0"}
!82 = !{!"[39] st_vec v128,e8,v19,env:0x5b0"}
!83 = !{!"[40] st_vec v128,e8,v20,env:0x5e0"}
!84 = !{!"[41] st_vec v128,e8,v21,env:0x5f0"}
!85 = !{!"[42] st_vec v128,e8,v22,env:0x620"}
!86 = !{!"[43] st_vec v128,e8,v23,env:0x630"}
!87 = !{!"[44] st_vec v128,e8,v24,env:0x660"}
!88 = !{!"[45] st_vec v128,e8,v25,env:0x670"}
!89 = !{!"[46] st_vec v128,e8,v26,env:0x6a0"}
!90 = !{!"[47] st_vec v128,e8,v27,env:0x6b0"}
!91 = !{!"[48] tail_call_default helper_jit,arg0,arg1"}
