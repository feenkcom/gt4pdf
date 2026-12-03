"
I am the Do operator, which paints an XObject of the resources. The XObject named by my operand adds the expected units and the form invocation for me, and MuPDF reports Do only when that XObject is an image.
"
Class {
	#name : 'GtPdfiXObjectOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiXObjectOperator class >> familyName [
	^'XObject'
]

{ #category : 'vocabulary' }
GtPdfiXObjectOperator class >> operators [
	^
	{self
		name: 'Do'
		description: 'paint an XObject of the resources'
		operands: 'name'}
]

{ #category : 'attribution' }
GtPdfiXObjectOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	anOperation xObject addExpectedUnitsOf: anOperation to: aWalk
]

{ #category : 'building' }
GtPdfiXObjectOperator >> addOperation: anOperation to: aBlockBuilder [
	anOperation xObject addInvocation: anOperation to: aBlockBuilder
]

{ #category : 'cross-check' }
GtPdfiXObjectOperator >> addReportedNamesOf: anOperation to: aCollection [
	"INSTRUCTIONS §4.1: MuPDF reports Do only for images"
	anOperation xObject isImage
		ifTrue: [super addReportedNamesOf: anOperation to: aCollection]
]

{ #category : 'operation types' }
GtPdfiXObjectOperator >> operationClass [
	^GtPdfiXObjectOperation
]
