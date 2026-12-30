	.file	"qemuaot"
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             // -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    // @Fx0
// %bb.0:                               // %entry
	tst	x6, #0x7
	b.eq	.LBB0_2
// %bb.1:                               // %T3.unal
	stp	x7, x8, [x6]
	b	Fx55aa
.LBB0_2:                                // %T3.al
	str	x7, [x6]
	str	x8, [x6, #8]
	b	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
