	.file	"qemuaot"
	.section	.text.Fx123b,"ax",@progbits
	.globl	Fx123b                          // -- Begin function Fx123b
	.p2align	2
	.type	Fx123b,@function
Fx123b:                                 // @Fx123b
// %bb.0:                               // %entry
	ands	x14, x24, #0xffffffff
	eor	x15, x7, #0x3f
	add	x3, x3, #26
	clz	x14, x14
	csel	x26, x15, x14, eq
	b	Fx1255
.Lfunc_end0:
	.size	Fx123b, .Lfunc_end0-Fx123b
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
