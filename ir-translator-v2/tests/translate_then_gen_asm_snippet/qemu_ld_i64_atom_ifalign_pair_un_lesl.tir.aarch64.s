	.file	"qemuaot"
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             // -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    // @Fx0
// %bb.0:                               // %entry
	tbnz	w6, #0, .LBB0_2
// %bb.1:                               // %T1.al
	ldrh	w14, [x6]
	ldrh	w15, [x6, #2]
	orr	w14, w14, w15, lsl #16
	sxtw	x6, w14
	b	Fx55aa
.LBB0_2:                                // %T1.unal
	ldr	w14, [x6]
	sxtw	x6, w14
	b	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
