"
I am the family of text object operators, BT and ET, which open and close a text block. My subclasses tell the interpreter to begin and end the text object; my operations are GtPdfiBlockDelimiterOperation instances.
"
Class {
	#name : 'GtPdfiTextObjectOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiTextObjectOperator class >> familyName [
	^'text object'
]

{ #category : 'vocabulary' }
GtPdfiTextObjectOperator class >> operators [
	^
	{GtPdfiBeginTextOperator
		name: 'BT'
		description: 'begin a text object'
		operands: ''
		blockRole: (GtPdfiOpensBlock blockClass: GtPdfiTextBlock).
	GtPdfiEndTextOperator
		name: 'ET'
		description: 'end the text object'
		operands: ''
		blockRole: (GtPdfiClosesBlock openerNames: #('BT'))}
]

{ #category : 'operation types' }
GtPdfiTextObjectOperator >> operationClass [
	^GtPdfiBlockDelimiterOperation
]
