	.file	"qemuaot"
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             // -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    // @Fx0
// %bb.0:                               // %entry
	tst	x6, #0xf
	b.eq	.LBB0_2
// %bb.1:                               // %T1.unal
	ldp	x14, x8, [x6]
	mov	x6, x14
	b	Fx55aa
.LBB0_2:                                // %T1.al16
	//APP
	ldp	x6, x8, [x6]
	//NO_APP
	b	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
