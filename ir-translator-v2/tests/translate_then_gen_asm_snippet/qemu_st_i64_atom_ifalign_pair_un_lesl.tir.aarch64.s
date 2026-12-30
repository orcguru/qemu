	.file	"qemuaot"
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             // -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    // @Fx0
// %bb.0:                               // %entry
	tbnz	w6, #0, .LBB0_2
// %bb.1:                               // %T2.al
	lsr	w14, w7, #16
	strh	w7, [x6]
	strh	w14, [x6, #2]
	b	Fx55aa
.LBB0_2:                                // %T2.unal
	str	w7, [x6]
	b	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
