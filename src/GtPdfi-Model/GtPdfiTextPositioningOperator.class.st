"
I am the family of text positioning operators: Td, TD, Tm and T*. My subclasses tell the interpreter how they move the text line; my operations are GtPdfiTextPositioningOperation instances.
"
Class {
	#name : 'GtPdfiTextPositioningOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiTextPositioningOperator class >> familyName [
	^'text positioning'
]

{ #category : 'vocabulary' }
GtPdfiTextPositioningOperator class >> operators [
	^
	{GtPdfiMoveTextOperator
		name: 'Td'
		description: 'move to the start of the next line, offset from the start of the current line'
		operands: 'tx ty'.
	GtPdfiMoveTextSettingLeadingOperator
		name: 'TD'
		description: 'move to the start of the next line and set the leading to -ty'
		operands: 'tx ty'.
	GtPdfiTextMatrixOperator
		name: 'Tm'
		description: 'set the text matrix and the text line matrix'
		operands: 'a b c d e f'.
	GtPdfiNextLineOperator
		name: 'T*'
		description: 'move to the start of the next line (by the leading)'
		operands: ''}
]

{ #category : 'operation types' }
GtPdfiTextPositioningOperator >> operationClass [
	^GtPdfiTextPositioningOperation
]
