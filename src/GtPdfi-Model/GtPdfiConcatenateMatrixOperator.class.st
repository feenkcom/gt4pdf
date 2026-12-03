"
I am the cm operator, which concatenates a matrix to the current transformation matrix. My operations are GtPdfiTransformOperation instances, and my operand meanings explain the six matrix numbers.
"
Class {
	#name : 'GtPdfiConcatenateMatrixOperator',
	#superclass : 'GtPdfiSpecialGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiConcatenateMatrixOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter concatenate: anOperation
]

{ #category : 'accessing' }
GtPdfiConcatenateMatrixOperator >> operandMeanings [
	"PDF 32000-1 §8.3.4: [a b c d e f] maps (x, y) to (a·x + c·y + e, b·x + d·y + f); an image is drawn in a unit square, so a and d are its size"
	^#('horizontal scale (1 = none; for an image: its width in pt)' 'rotation or skew (0 = none)' 'rotation or skew (0 = none)' 'vertical scale (1 = none; for an image: its height in pt)' 'horizontal translation (pt)' 'vertical translation (pt, upwards)')
]

{ #category : 'operation types' }
GtPdfiConcatenateMatrixOperator >> operationClass [
	^GtPdfiTransformOperation
]
