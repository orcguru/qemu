	.attribute	4, 16
	.attribute	5, "rv64i2p1"
	.file	"qemuaot"
	.option	push
	.option	arch, +a, +d, +f, +m, +v, +zaamo, +zalrsc, +zicsr, +zmmul, +zve32f, +zve32x, +zve64d, +zve64f, +zve64x, +zvl128b, +zvl32b, +zvl64b
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             # -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    # @Fx0
# %bb.0:                                # %entry
	lui	a1, 3
	addi	a1, a1, -800
	add	a1, s9, a1
	lui	a2, %hi(Fx0_1)
	addi	a2, a2, %lo(Fx0_1)
	tail	trampoline_helper_rdrand
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        # -- End function
	.option	pop
	.option	push
	.option	arch, +a, +d, +f, +m, +v, +zaamo, +zalrsc, +zicsr, +zmmul, +zve32f, +zve32x, +zve64d, +zve64f, +zve64x, +zvl128b, +zvl32b, +zvl64b
	.section	.text.trampoline,"ax",@progbits
	.globl	trampoline_helper_rdrand        # -- Begin function trampoline_helper_rdrand
	.p2align	2
	.type	trampoline_helper_rdrand,@function
trampoline_helper_rdrand:               # @trampoline_helper_rdrand
# %bb.0:                                # %entry
	sd	a2, 192(sp)                     # 8-byte Folded Spill
	sd	a1, 184(sp)                     # 8-byte Folded Spill
	sd	s9, 200(sp)                     # 8-byte Folded Spill
	sd	a0, 168(sp)                     # 8-byte Folded Spill
	sd	t1, 176(sp)                     # 8-byte Folded Spill
	mv	t1, t0
	sd	a5, 160(sp)                     # 8-byte Folded Spill
	sd	t6, 152(sp)                     # 8-byte Folded Spill
	mv	t6, t5
	mv	t5, t4
	mv	t4, s1
	mv	t0, s11
	mv	a3, s10
	mv	a4, s8
	mv	a1, s7
	mv	ra, s6
	mv	t3, s5
	mv	s5, s2
	lui	a2, 3
	li	a0, 25
	addi	s9, a2, -800
	addi	s10, a2, 64
	ld	s2, 200(sp)                     # 8-byte Folded Reload
	add	s9, s2, s9
	sd	a6, 0(s9)
	addi	s11, a2, 80
	sd	a7, 8(s9)
	addi	s8, a2, 128
	sd	s5, 16(s9)
	addi	s5, a2, 144
	sd	s3, 24(s9)
	addi	s6, a2, 192
	sd	s4, 32(s9)
	addi	s7, a2, 208
	sd	t3, 40(s9)
	addi	s4, a2, 256
	sd	ra, 48(s9)
	addi	s3, a2, 272
	sd	a1, 56(s9)
	addi	s1, a2, 320
	sd	a4, 64(s9)
	addi	a1, a2, 336
	sd	a1, 144(sp)                     # 8-byte Folded Spill
	sd	a3, 72(s9)
	addi	a1, a2, 384
	sd	a1, 136(sp)                     # 8-byte Folded Spill
	sd	t0, 80(s9)
	addi	a1, a2, 400
	sd	a1, 128(sp)                     # 8-byte Folded Spill
	sd	t4, 88(s9)
	addi	a1, a2, 448
	sd	a1, 120(sp)                     # 8-byte Folded Spill
	sd	t5, 96(s9)
	addi	t4, a2, 464
	slli	ra, a0, 9
	sd	t6, 104(s9)
	addi	t5, a2, 528
	ld	a0, 152(sp)                     # 8-byte Folded Reload
	sd	a0, 112(s9)
	addi	t6, a2, 576
	ld	a0, 168(sp)                     # 8-byte Folded Reload
	sd	a0, 128(s9)
	addi	a7, a2, 592
	sd	t1, 144(s9)
	addi	t0, a2, 640
	ld	a0, 160(sp)                     # 8-byte Folded Reload
	sd	a0, 152(s9)
	addi	t1, a2, 656
	ld	a0, 176(sp)                     # 8-byte Folded Reload
	sw	a0, 168(s9)
	addi	a6, a2, 704
	addi	t3, a2, 720
	addi	a5, a2, 768
	addi	a4, a2, 784
	addi	a3, a2, 832
	addi	a1, a2, 848
	addi	a0, a2, 896
	addi	a2, a2, 912
	add	s10, s2, s10
	sd	s10, 32(sp)                     # 8-byte Folded Spill
	add	s11, s2, s11
	sd	s11, 24(sp)                     # 8-byte Folded Spill
	add	s8, s2, s8
	sd	s8, 40(sp)                      # 8-byte Folded Spill
	add	s11, s2, s5
	add	s6, s2, s6
	sd	s6, 16(sp)                      # 8-byte Folded Spill
	add	s7, s2, s7
	sd	s7, 0(sp)                       # 8-byte Folded Spill
	add	s7, s2, s4
	sd	s7, 64(sp)                      # 8-byte Folded Spill
	add	s6, s2, s3
	sd	s6, 72(sp)                      # 8-byte Folded Spill
	add	s1, s2, s1
	sd	s1, 80(sp)                      # 8-byte Folded Spill
	ld	s3, 144(sp)                     # 8-byte Folded Reload
	add	s3, s2, s3
	sd	s3, 8(sp)                       # 8-byte Folded Spill
	ld	s4, 136(sp)                     # 8-byte Folded Reload
	add	s4, s2, s4
	ld	s3, 128(sp)                     # 8-byte Folded Reload
	add	s3, s2, s3
	ld	s5, 120(sp)                     # 8-byte Folded Reload
	add	s5, s2, s5
	add	t4, s2, t4
	add	ra, s2, ra
	sd	ra, 88(sp)                      # 8-byte Folded Spill
	add	t5, s2, t5
	sd	t5, 96(sp)                      # 8-byte Folded Spill
	add	t6, s2, t6
	sd	t6, 56(sp)                      # 8-byte Folded Spill
	add	a7, s2, a7
	sd	a7, 48(sp)                      # 8-byte Folded Spill
	add	t0, s2, t0
	sd	t0, 104(sp)                     # 8-byte Folded Spill
	add	t1, s2, t1
	sd	t1, 112(sp)                     # 8-byte Folded Spill
	add	a6, s2, a6
	sd	a6, 120(sp)                     # 8-byte Folded Spill
	add	t3, s2, t3
	sd	t3, 128(sp)                     # 8-byte Folded Spill
	add	a5, s2, a5
	sd	a5, 136(sp)                     # 8-byte Folded Spill
	add	a4, s2, a4
	sd	a4, 144(sp)                     # 8-byte Folded Spill
	add	a3, s2, a3
	sd	a3, 152(sp)                     # 8-byte Folded Spill
	add	a1, s2, a1
	sd	a1, 160(sp)                     # 8-byte Folded Spill
	add	a0, s2, a0
	sd	a0, 168(sp)                     # 8-byte Folded Spill
	add	a2, s2, a2
	sd	a2, 176(sp)                     # 8-byte Folded Spill
	sd	gp, 120(s9)
	vsetivli	zero, 2, e64, m1, ta, ma
	vse64.v	v0, (s10)
	ld	s2, 24(sp)                      # 8-byte Folded Reload
	vse64.v	v1, (s2)
	vse64.v	v2, (s8)
	vse64.v	v3, (s11)
	ld	s8, 16(sp)                      # 8-byte Folded Reload
	vse64.v	v4, (s8)
	ld	s10, 0(sp)                      # 8-byte Folded Reload
	vse64.v	v5, (s10)
	vse64.v	v6, (s7)
	vse64.v	v7, (s6)
	vse64.v	v8, (s1)
	ld	s1, 8(sp)                       # 8-byte Folded Reload
	vse64.v	v9, (s1)
	vse64.v	v10, (s4)
	mv	s7, s4
	vse64.v	v11, (s3)
	mv	s6, s3
	vse64.v	v12, (s5)
	vse64.v	v13, (t4)
	mv	s4, t4
	vse64.v	v14, (ra)
	vse64.v	v15, (t5)
	vse64.v	v16, (t6)
	vse64.v	v17, (a7)
	vse64.v	v18, (t0)
	vse64.v	v19, (t1)
	vse64.v	v20, (a6)
	vse64.v	v21, (t3)
	vse64.v	v22, (a5)
	vse64.v	v23, (a4)
	vse64.v	v24, (a3)
	vse64.v	v25, (a1)
	vse64.v	v26, (a0)
	vse64.v	v27, (a2)
	#APP
	mv	t2, s9
	#NO_APP
	ld	a0, 184(sp)                     # 8-byte Folded Reload
	sd	sp, -64(t2)
	ld	sp, -56(t2)
	ld	tp, -80(t2)
	sd	t2, -8(sp)
	addi	sp, sp, -16
	call	helper_rdrand
	addi	sp, sp, 16
	ld	t2, -8(sp)
	sd	sp, -56(t2)
	ld	sp, -64(t2)
	vsetivli	zero, 2, e64, m1, ta, ma
	ld	a1, 32(sp)                      # 8-byte Folded Reload
	vle64.v	v0, (a1)
	vle64.v	v1, (s2)
	ld	a1, 40(sp)                      # 8-byte Folded Reload
	vle64.v	v2, (a1)
	vle64.v	v3, (s11)
	vle64.v	v4, (s8)
	vle64.v	v5, (s10)
	ld	a1, 64(sp)                      # 8-byte Folded Reload
	vle64.v	v6, (a1)
	ld	a1, 72(sp)                      # 8-byte Folded Reload
	vle64.v	v7, (a1)
	ld	a1, 80(sp)                      # 8-byte Folded Reload
	vle64.v	v8, (a1)
	vle64.v	v9, (s1)
	ld	a6, 0(s9)
	ld	a7, 8(s9)
	ld	s2, 16(s9)
	ld	s3, 24(s9)
	vle64.v	v10, (s7)
	vle64.v	v11, (s6)
	vle64.v	v12, (s5)
	vle64.v	v13, (s4)
	ld	s4, 32(s9)
	ld	s5, 40(s9)
	ld	s6, 48(s9)
	ld	s7, 56(s9)
	ld	a1, 88(sp)                      # 8-byte Folded Reload
	vle64.v	v14, (a1)
	ld	a1, 96(sp)                      # 8-byte Folded Reload
	vle64.v	v15, (a1)
	ld	a1, 56(sp)                      # 8-byte Folded Reload
	vle64.v	v16, (a1)
	ld	a1, 48(sp)                      # 8-byte Folded Reload
	vle64.v	v17, (a1)
	ld	s8, 64(s9)
	ld	s10, 72(s9)
	ld	s11, 80(s9)
	ld	s1, 88(s9)
	ld	a1, 104(sp)                     # 8-byte Folded Reload
	vle64.v	v18, (a1)
	ld	a1, 112(sp)                     # 8-byte Folded Reload
	vle64.v	v19, (a1)
	ld	a1, 120(sp)                     # 8-byte Folded Reload
	vle64.v	v20, (a1)
	ld	t4, 96(s9)
	ld	t5, 104(s9)
	ld	t6, 112(s9)
	ld	gp, 120(s9)
	ld	a1, 128(sp)                     # 8-byte Folded Reload
	vle64.v	v21, (a1)
	ld	a1, 136(sp)                     # 8-byte Folded Reload
	vle64.v	v22, (a1)
	ld	a1, 144(sp)                     # 8-byte Folded Reload
	vle64.v	v23, (a1)
	ld	a1, 152(sp)                     # 8-byte Folded Reload
	vle64.v	v24, (a1)
	ld	a1, 160(sp)                     # 8-byte Folded Reload
	vle64.v	v25, (a1)
	ld	a1, 168(sp)                     # 8-byte Folded Reload
	vle64.v	v26, (a1)
	ld	a1, 176(sp)                     # 8-byte Folded Reload
	vle64.v	v27, (a1)
	ld	a1, 128(s9)
	ld	t0, 144(s9)
	ld	a5, 152(s9)
	lw	t1, 168(s9)
	mv	a2, a0
	mv	a0, a1
	ld	s9, 200(sp)                     # 8-byte Folded Reload
	mv	a1, a2
	ld	a2, 192(sp)                     # 8-byte Folded Reload
	jr	a2
.Lfunc_end1:
	.size	trampoline_helper_rdrand, .Lfunc_end1-trampoline_helper_rdrand
                                        # -- End function
	.option	pop
	.option	push
	.option	arch, +a, +d, +f, +m, +v, +zaamo, +zalrsc, +zicsr, +zmmul, +zve32f, +zve32x, +zve64d, +zve64f, +zve64x, +zvl128b, +zvl32b, +zvl64b
	.section	.text.Fx0_1,"ax",@progbits
	.globl	Fx0_1                           # -- Begin function Fx0_1
	.p2align	2
	.type	Fx0_1,@function
Fx0_1:                                  # @Fx0_1
# %bb.0:                                # %entry
	tail	Fx55aa
.Lfunc_end2:
	.size	Fx0_1, .Lfunc_end2-Fx0_1
                                        # -- End function
	.option	pop
	.section	".note.GNU-stack","",@progbits
