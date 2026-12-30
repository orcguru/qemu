	.file	"qemuaot"
	.section	.text.Fx0,"ax",@progbits
	.globl	Fx0                             // -- Begin function Fx0
	.p2align	2
	.type	Fx0,@function
Fx0:                                    // @Fx0
// %bb.0:                               // %entry
	tst	x6, #0xf
	b.eq	.LBB0_2
// %bb.1:                               // %T3.unal
	stp	x7, x8, [x6]
	b	Fx55aa
.LBB0_2:                                // %atomicrmw.start
                                        // =>This Inner Loop Header: Depth=1
	ldxp	xzr, x14, [x6]
	stxp	w14, x7, x8, [x6]
	cbnz	w14, .LBB0_2
// %bb.3:                               // %T3.merge
	b	Fx55aa
.Lfunc_end0:
	.size	Fx0, .Lfunc_end0-Fx0
                                        // -- End function
	.section	".note.GNU-stack","",@progbits
