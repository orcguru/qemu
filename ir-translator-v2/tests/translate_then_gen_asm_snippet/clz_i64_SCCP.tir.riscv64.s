	.attribute	4, 16
	.attribute	5, "rv64i2p1"
	.file	"qemuaot"
	.option	push
	.option	arch, +a, +d, +f, +m, +v, +zaamo, +zalrsc, +zicsr, +zmmul, +zve32f, +zve32x, +zve64d, +zve64f, +zve64x, +zvl128b, +zvl32b, +zvl64b
	.section	.text.Fx123b,"ax",@progbits
	.globl	Fx123b                          # -- Begin function Fx123b
	.p2align	2
	.type	Fx123b,@function
Fx123b:                                 # @Fx123b
# %bb.0:                                # %entry
	slli	a1, t4, 32
	srli	a1, a1, 32
	beqz	a1, .LBB0_2
# %bb.1:                                # %entry
	srliw	a2, t4, 1
	lui	a3, 349525
	lui	a4, 209715
	lui	t2, 61681
	or	a1, a1, a2
	addi	a2, a3, 1365
	addi	a3, a4, 819
	addi	a4, t2, -241
	srli	t2, a1, 2
	or	a1, a1, t2
	slli	t2, a2, 32
	add	a2, a2, t2
	slli	t2, a3, 32
	add	a3, a3, t2
	slli	t2, a4, 32
	add	a4, a4, t2
	srli	t2, a1, 4
	or	a1, a1, t2
	srli	t2, a1, 8
	or	a1, a1, t2
	srli	t2, a1, 16
	or	a1, a1, t2
	srli	t2, a1, 32
	or	a1, a1, t2
	not	a1, a1
	srli	t2, a1, 1
	and	a2, t2, a2
	sub	a1, a1, a2
	and	a2, a1, a3
	srli	a1, a1, 2
	and	a1, a1, a3
	lui	a3, 4112
	addi	a3, a3, 257
	add	a1, a2, a1
	srli	a2, a1, 4
	add	a1, a1, a2
	slli	a2, a3, 32
	and	a1, a1, a4
	add	a2, a3, a2
	mul	a1, a1, a2
	srli	t5, a1, 56
	addi	a0, a0, 26
	tail	Fx1255
.LBB0_2:
	xori	t5, a7, 63
	addi	a0, a0, 26
	tail	Fx1255
.Lfunc_end0:
	.size	Fx123b, .Lfunc_end0-Fx123b
                                        # -- End function
	.option	pop
	.section	".note.GNU-stack","",@progbits
