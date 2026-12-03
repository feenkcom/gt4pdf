"
I am the family of general graphics state operators: w, J, j, M, d, ri, i and gs. Each operator is an instance of its own subclass, which tells the interpreter how to apply it and, except for gs, answers the field it sets. Their operations are GtPdfiGraphicsStateOperation instances, and GtPdfiExtGStateOperation for gs, whose fields come from its ExtGState.
"
Class {
	#name : 'GtPdfiGeneralGraphicsStateOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiGeneralGraphicsStateOperator class >> familyName [
	^'general graphics state'
]

{ #category : 'vocabulary' }
GtPdfiGeneralGraphicsStateOperator class >> operators [
	^
	{GtPdfiLineWidthOperator
		name: 'w'
		description: 'set the line width'
		operands: 'width'.
	GtPdfiLineCapOperator
		name: 'J'
		description: 'set the line cap style'
		operands: 'cap'.
	GtPdfiLineJoinOperator
		name: 'j'
		description: 'set the line join style'
		operands: 'join'.
	GtPdfiMiterLimitOperator
		name: 'M'
		description: 'set the miter limit'
		operands: 'limit'.
	GtPdfiDashOperator
		name: 'd'
		description: 'set the dash pattern'
		operands: 'array phase'.
	GtPdfiRenderingIntentOperator
		name: 'ri'
		description: 'set the rendering intent'
		operands: 'intent'.
	GtPdfiFlatnessOperator
		name: 'i'
		description: 'set the flatness tolerance'
		operands: 'flatness'.
	GtPdfiExtGStateOperator
		name: 'gs'
		description: 'apply a graphics state parameter dictionary (ExtGState) of the resources'
		operands: 'name'
		blockRole: GtPdfiNoBlockRole new
		reportedNames: #()}
]

{ #category : 'operation types' }
GtPdfiGeneralGraphicsStateOperator >> operationClass [
	^GtPdfiGraphicsStateOperation
]
