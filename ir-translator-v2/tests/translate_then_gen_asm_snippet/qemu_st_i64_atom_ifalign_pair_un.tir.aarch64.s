	.file	"qemuaot"
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             // -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    // @Fx0
// %bb.0:                               // %entry
	tst	x6, #0x3
	b.eq	.LBB0_2
// %bb.1:                               // %T2.unal
	str	x7, [x6]
	b	Fx55aa
.LBB0_2:                                // %T2.al
	lsr	x14, x7, #32
	str	w7, [x6]
	str	w14, [x6, #4]
	b	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
