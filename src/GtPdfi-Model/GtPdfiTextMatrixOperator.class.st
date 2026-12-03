"
I am the Tm operator, which sets the text matrix and the text line matrix from my six operands.
"
Class {
	#name : 'GtPdfiTextMatrixOperator',
	#superclass : 'GtPdfiTextPositioningOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiTextMatrixOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setTextMatrix: anOperation
]

{ #category : 'accessing' }
GtPdfiTextMatrixOperator >> operandMeanings [
	"PDF 32000-1 §9.4.2: the text matrix [a b c d e f] maps (x, y) of text space to (a·x + c·y + e, b·x + d·y + f) of user space"
	^#('horizontal scale of the text (1 = none)' 'rotation or skew (0 = none)' 'rotation or skew (0 = none)' 'vertical scale of the text (1 = none)' 'horizontal position of the line start, in user space (pt)' 'vertical position of the baseline, in user space (pt, upwards)')
]
