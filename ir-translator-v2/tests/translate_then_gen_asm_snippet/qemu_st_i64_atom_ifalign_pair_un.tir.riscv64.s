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
	andi	a1, a6, 3
	beqz	a1, .LBB0_2
# %bb.1:                                # %T2.unal
	srli	a1, a7, 56
	srli	a2, a7, 48
	srli	a3, a7, 40
	srli	a4, a7, 32
	srli	t2, a7, 24
	srli	t3, a7, 16
	sb	a4, 4(a6)
	sb	a3, 5(a6)
	sb	a2, 6(a6)
	sb	a1, 7(a6)
	srli	a1, a7, 8
	sb	a7, 0(a6)
	sb	a1, 1(a6)
	sb	t3, 2(a6)
	sb	t2, 3(a6)
	tail	Fx55aa
.LBB0_2:                                # %T2.al
	srli	a1, a7, 32
	sw	a7, 0(a6)
	sw	a1, 4(a6)
	tail	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        # -- End function
	.option	pop
	.section	".note.GNU-stack","",@progbits
