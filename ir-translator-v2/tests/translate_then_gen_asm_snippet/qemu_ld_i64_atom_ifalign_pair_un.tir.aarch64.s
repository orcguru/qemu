	.file	"qemuaot"
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             // -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    // @Fx0
// %bb.0:                               // %entry
	tst	x6, #0x3
	b.eq	.LBB0_2
// %bb.1:                               // %T1.unal
	ldr	x6, [x6]
	b	Fx55aa
.LBB0_2:                                // %T1.al
	ldr	w14, [x6]
	ldr	w15, [x6, #4]
	orr	x6, x14, x15, lsl #32
	b	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
