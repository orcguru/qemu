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
	addi	a1, a1, -848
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
	sd	a2, 184(sp)                     # 8-byte Folded Spill
	sd	a1, 176(sp)                     # 8-byte Folded Spill
	sd	a0, 160(sp)                     # 8-byte Folded Spill
	sd	t1, 200(sp)                     # 8-byte Folded Spill
	mv	t1, t0
	sd	a5, 192(sp)                     # 8-byte Folded Spill
	mv	a0, s1
	mv	a1, s11
	mv	ra, s8
	mv	a4, s7
	mv	a3, s6
	lui	a2, 3
	addi	a5, a2, -848
	addi	s11, a2, 16
	addi	s6, a2, 32
	mv	s1, s9
	add	s9, s9, a5
	sd	a6, 0(s9)
	addi	s8, a2, 80
	sd	a7, 8(s9)
	addi	a5, a2, 96
	sd	a5, 152(sp)                     # 8-byte Folded Spill
	sd	s2, 16(s9)
	addi	s7, a2, 144
	sd	s3, 24(s9)
	addi	a5, a2, 160
	sd	a5, 144(sp)                     # 8-byte Folded Spill
	sd	s4, 32(s9)
	addi	s4, a2, 208
	sd	s5, 40(s9)
	addi	a5, a2, 224
	sd	a5, 136(sp)                     # 8-byte Folded Spill
	sd	a3, 48(s9)
	addi	a3, a2, 272
	sd	a3, 128(sp)                     # 8-byte Folded Spill
	sd	a4, 56(s9)
	addi	a3, a2, 288
	sd	a3, 120(sp)                     # 8-byte Folded Spill
	sd	ra, 64(s9)
	addi	a3, a2, 336
	sd	a3, 112(sp)                     # 8-byte Folded Spill
	sd	s10, 72(s9)
	addi	ra, a2, 352
	sd	a1, 80(s9)
	addi	t3, a2, 400
	sd	a0, 88(s9)
	addi	t0, a2, 416
	sd	t4, 96(s9)
	addi	t4, a2, 464
	sd	t5, 104(s9)
	addi	t5, a2, 480
	sd	t6, 112(s9)
	addi	t6, a2, 528
	ld	a0, 160(sp)                     # 8-byte Folded Reload
	sd	a0, 128(s9)
	addi	a7, a2, 544
	sd	t1, 144(s9)
	addi	t1, a2, 592
	ld	a0, 192(sp)                     # 8-byte Folded Reload
	sd	a0, 152(s9)
	addi	a6, a2, 608
	ld	a0, 200(sp)                     # 8-byte Folded Reload
	sw	a0, 168(s9)
	addi	a5, a2, 656
	addi	a4, a2, 672
	addi	a3, a2, 720
	addi	a1, a2, 736
	addi	s10, a2, 784
	addi	s2, a2, 800
	addi	s3, a2, 848
	addi	a2, a2, 864
	sd	s1, 168(sp)                     # 8-byte Folded Spill
	add	a0, s1, s11
	sd	a0, 24(sp)                      # 8-byte Folded Spill
	add	s6, s1, s6
	sd	s6, 200(sp)                     # 8-byte Folded Spill
	add	s11, s1, s8
	sd	s11, 16(sp)                     # 8-byte Folded Spill
	ld	s5, 152(sp)                     # 8-byte Folded Reload
	add	s5, s1, s5
	sd	s5, 8(sp)                       # 8-byte Folded Spill
	add	s7, s1, s7
	sd	s7, 0(sp)                       # 8-byte Folded Spill
	ld	s5, 144(sp)                     # 8-byte Folded Reload
	add	s5, s1, s5
	sd	s5, 192(sp)                     # 8-byte Folded Spill
	add	s8, s1, s4
	ld	s7, 136(sp)                     # 8-byte Folded Reload
	add	s7, s1, s7
	ld	s6, 128(sp)                     # 8-byte Folded Reload
	add	s6, s1, s6
	ld	s5, 120(sp)                     # 8-byte Folded Reload
	add	s5, s1, s5
	ld	s4, 112(sp)                     # 8-byte Folded Reload
	add	s4, s1, s4
	add	ra, s1, ra
	sd	ra, 40(sp)                      # 8-byte Folded Spill
	add	t3, s1, t3
	sd	t3, 48(sp)                      # 8-byte Folded Spill
	add	t0, s1, t0
	sd	t0, 56(sp)                      # 8-byte Folded Spill
	add	t4, s1, t4
	sd	t4, 64(sp)                      # 8-byte Folded Spill
	add	t5, s1, t5
	sd	t5, 72(sp)                      # 8-byte Folded Spill
	add	t6, s1, t6
	sd	t6, 80(sp)                      # 8-byte Folded Spill
	add	a7, s1, a7
	sd	a7, 32(sp)                      # 8-byte Folded Spill
	add	t1, s1, t1
	sd	t1, 88(sp)                      # 8-byte Folded Spill
	add	a6, s1, a6
	sd	a6, 96(sp)                      # 8-byte Folded Spill
	add	a5, s1, a5
	sd	a5, 104(sp)                     # 8-byte Folded Spill
	add	a4, s1, a4
	sd	a4, 112(sp)                     # 8-byte Folded Spill
	add	a3, s1, a3
	sd	a3, 120(sp)                     # 8-byte Folded Spill
	add	a1, s1, a1
	sd	a1, 128(sp)                     # 8-byte Folded Spill
	add	s10, s1, s10
	sd	s10, 136(sp)                    # 8-byte Folded Spill
	add	s2, s1, s2
	sd	s2, 144(sp)                     # 8-byte Folded Spill
	add	s3, s1, s3
	sd	s3, 152(sp)                     # 8-byte Folded Spill
	add	a2, s1, a2
	sd	a2, 160(sp)                     # 8-byte Folded Spill
	sd	gp, 120(s9)
	vsetivli	zero, 2, e64, m1, ta, ma
	vse64.v	v0, (a0)
	ld	a0, 200(sp)                     # 8-byte Folded Reload
	vse64.v	v1, (a0)
	vse64.v	v2, (s11)
	ld	s1, 8(sp)                       # 8-byte Folded Reload
	vse64.v	v3, (s1)
	ld	s11, 0(sp)                      # 8-byte Folded Reload
	vse64.v	v4, (s11)
	ld	a0, 192(sp)                     # 8-byte Folded Reload
	vse64.v	v5, (a0)
	vse64.v	v6, (s8)
	vse64.v	v7, (s7)
	vse64.v	v8, (s6)
	vse64.v	v9, (s5)
	vse64.v	v10, (s4)
	vse64.v	v11, (ra)
	vse64.v	v12, (t3)
	vse64.v	v13, (t0)
	vse64.v	v14, (t4)
	vse64.v	v15, (t5)
	vse64.v	v16, (t6)
	vse64.v	v17, (a7)
	vse64.v	v18, (t1)
	vse64.v	v19, (a6)
	vse64.v	v20, (a5)
	vse64.v	v21, (a4)
	vse64.v	v22, (a3)
	vse64.v	v23, (a1)
	vse64.v	v24, (s10)
	vse64.v	v25, (s2)
	vse64.v	v26, (s3)
	vse64.v	v27, (a2)
	#APP
	mv	t2, s9
	#NO_APP
	ld	a0, 176(sp)                     # 8-byte Folded Reload
	sd	sp, -32(t2)
	ld	sp, -24(t2)
	ld	tp, -16(t2)
	sd	t2, -8(sp)
	addi	sp, sp, -16
	call	helper_rdrand
	addi	sp, sp, 16
	ld	t2, -8(sp)
	sd	sp, -24(t2)
	ld	sp, -32(t2)
	vsetivli	zero, 2, e64, m1, ta, ma
	ld	a1, 24(sp)                      # 8-byte Folded Reload
	vle64.v	v0, (a1)
	ld	a1, 200(sp)                     # 8-byte Folded Reload
	vle64.v	v1, (a1)
	ld	a1, 16(sp)                      # 8-byte Folded Reload
	vle64.v	v2, (a1)
	vle64.v	v3, (s1)
	vle64.v	v4, (s11)
	ld	a1, 192(sp)                     # 8-byte Folded Reload
	vle64.v	v5, (a1)
	vle64.v	v6, (s8)
	vle64.v	v7, (s7)
	vle64.v	v8, (s6)
	vle64.v	v9, (s5)
	ld	a6, 0(s9)
	ld	a7, 8(s9)
	ld	s2, 16(s9)
	ld	s3, 24(s9)
	vle64.v	v10, (s4)
	ld	a1, 40(sp)                      # 8-byte Folded Reload
	vle64.v	v11, (a1)
	ld	a1, 48(sp)                      # 8-byte Folded Reload
	vle64.v	v12, (a1)
	ld	a1, 56(sp)                      # 8-byte Folded Reload
	vle64.v	v13, (a1)
	ld	s4, 32(s9)
	ld	s5, 40(s9)
	ld	s6, 48(s9)
	ld	s7, 56(s9)
	ld	a1, 64(sp)                      # 8-byte Folded Reload
	vle64.v	v14, (a1)
	ld	a1, 72(sp)                      # 8-byte Folded Reload
	vle64.v	v15, (a1)
	ld	a1, 80(sp)                      # 8-byte Folded Reload
	vle64.v	v16, (a1)
	ld	a1, 32(sp)                      # 8-byte Folded Reload
	vle64.v	v17, (a1)
	ld	s8, 64(s9)
	ld	s10, 72(s9)
	ld	s11, 80(s9)
	ld	s1, 88(s9)
	ld	a1, 88(sp)                      # 8-byte Folded Reload
	vle64.v	v18, (a1)
	ld	a1, 96(sp)                      # 8-byte Folded Reload
	vle64.v	v19, (a1)
	ld	a1, 104(sp)                     # 8-byte Folded Reload
	vle64.v	v20, (a1)
	ld	t4, 96(s9)
	ld	t5, 104(s9)
	ld	t6, 112(s9)
	ld	gp, 120(s9)
	ld	a1, 112(sp)                     # 8-byte Folded Reload
	vle64.v	v21, (a1)
	ld	a1, 120(sp)                     # 8-byte Folded Reload
	vle64.v	v22, (a1)
	ld	a1, 128(sp)                     # 8-byte Folded Reload
	vle64.v	v23, (a1)
	ld	a1, 136(sp)                     # 8-byte Folded Reload
	vle64.v	v24, (a1)
	ld	a1, 144(sp)                     # 8-byte Folded Reload
	vle64.v	v25, (a1)
	ld	a1, 152(sp)                     # 8-byte Folded Reload
	vle64.v	v26, (a1)
	ld	a1, 160(sp)                     # 8-byte Folded Reload
	vle64.v	v27, (a1)
	ld	a1, 128(s9)
	ld	t0, 144(s9)
	ld	a5, 152(s9)
	lw	t1, 168(s9)
	mv	a2, a0
	mv	a0, a1
	ld	s9, 168(sp)                     # 8-byte Folded Reload
	mv	a1, a2
	ld	a2, 184(sp)                     # 8-byte Folded Reload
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
