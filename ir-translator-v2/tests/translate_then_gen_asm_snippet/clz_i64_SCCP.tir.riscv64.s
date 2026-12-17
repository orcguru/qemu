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
	addi	a0, a0, 26
	tail	Fx1255
.Lfunc_end0:
	.size	Fx123b, .Lfunc_end0-Fx123b
                                        # -- End function
	.option	pop
	.section	".note.GNU-stack","",@progbits
