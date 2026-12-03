"
I am the family of special graphics state operators: q, Q and cm. I am abstract; my subclasses choose the operation class, a block delimiter operation for q and Q and a transform operation for cm.
"
Class {
	#name : 'GtPdfiSpecialGraphicsStateOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiSpecialGraphicsStateOperator class >> familyName [
	^'special graphics state'
]

{ #category : 'vocabulary' }
GtPdfiSpecialGraphicsStateOperator class >> operators [
	^
	{GtPdfiSaveOperator
		name: 'q'
		description: 'save the graphics state'
		operands: ''
		blockRole: (GtPdfiOpensBlock blockClass: GtPdfiSaveBlock).
	GtPdfiRestoreOperator
		name: 'Q'
		description: 'restore the graphics state saved by the matching q'
		operands: ''
		blockRole: (GtPdfiClosesBlock openerNames: #('q')).
	GtPdfiConcatenateMatrixOperator
		name: 'cm'
		description: 'concatenate a matrix to the current transformation matrix'
		operands: 'a b c d e f'}
]
