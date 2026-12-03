"
I am the Td operator, which moves to the start of the next line, offset from the start of the current line by my two operands in text space.
"
Class {
	#name : 'GtPdfiMoveTextOperator',
	#superclass : 'GtPdfiTextPositioningOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiMoveTextOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter moveText: anOperation
]

{ #category : 'accessing' }
GtPdfiMoveTextOperator >> operandMeanings [
	^#('horizontal offset from the start of the current line (text space)' 'vertical offset from the start of the current line (text space, upwards)')
]
