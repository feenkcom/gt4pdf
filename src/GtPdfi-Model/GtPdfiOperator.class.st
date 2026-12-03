"
I am an operator of the PDF content stream vocabulary: its token, a description, operand names, its block role and the names MuPDF reports for it. I am abstract; each family subclass answers its family name and its operators, and chooses the class of the operations an operator heads and how they are interpreted and attributed. My class side builds the vocabulary from all families.
"
Class {
	#name : 'GtPdfiOperator',
	#superclass : 'Object',
	#instVars : [
		'name',
		'description',
		'operandNames',
		'blockRole',
		'reportedNames'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'vocabulary' }
GtPdfiOperator class >> families [
	^
	{GtPdfiGeneralGraphicsStateOperator.
	GtPdfiSpecialGraphicsStateOperator.
	GtPdfiPathConstructionOperator.
	GtPdfiPathPaintingOperator.
	GtPdfiClippingOperator.
	GtPdfiTextObjectOperator.
	GtPdfiTextStateOperator.
	GtPdfiTextPositioningOperator.
	GtPdfiTextShowingOperator.
	GtPdfiType3Operator.
	GtPdfiColorOperator.
	GtPdfiShadingOperator.
	GtPdfiInlineImageOperator.
	GtPdfiXObjectOperator.
	GtPdfiMarkedContentOperator.
	GtPdfiCompatibilityOperator}
]

{ #category : 'accessing' }
GtPdfiOperator class >> familyName [
	^self subclassResponsibility
]

{ #category : 'instance creation' }
GtPdfiOperator class >> name: aString description: aDescription operands: anOperandNames [
	^self
		name: aString
		description: aDescription
		operands: anOperandNames
		blockRole: GtPdfiNoBlockRole new
]

{ #category : 'instance creation' }
GtPdfiOperator class >> name: aString description: aDescription operands: anOperandNames blockRole: aBlockRole [
	^self
		name: aString
		description: aDescription
		operands: anOperandNames
		blockRole: aBlockRole
		reportedNames: (Array with: aString)
]

{ #category : 'instance creation' }
GtPdfiOperator class >> name: aString description: aDescription operands: anOperandNames blockRole: aBlockRole reportedNames: anArray [
	^self new
		setName: aString
		description: aDescription
		operandNames: anOperandNames substrings
		blockRole: aBlockRole
		reportedNames: anArray
]

{ #category : 'vocabulary' }
GtPdfiOperator class >> operators [
	^self subclassResponsibility
]

{ #category : 'vocabulary' }
GtPdfiOperator class >> vocabulary [
	| vocabulary |
	vocabulary := Dictionary new.
	self families
		do: [:family | family operators do: [:each | vocabulary at: each name put: each]].
	^vocabulary
]

{ #category : 'attribution' }
GtPdfiOperator >> addExpectedUnitsOf: anOperation to: aWalk [
]

{ #category : 'building' }
GtPdfiOperator >> addOperation: anOperation to: aBlockBuilder [
	blockRole addOperation: anOperation to: aBlockBuilder
]

{ #category : 'cross-check' }
GtPdfiOperator >> addReportedNamesOf: anOperation to: aCollection [
	aCollection addAll: reportedNames
]

{ #category : 'accessing' }
GtPdfiOperator >> description [
	^description
]

{ #category : 'explaining' }
GtPdfiOperator >> explainOperandsOf: anOperation on: aStream [
	anOperation hasNamedOperands ifFalse: [^self].
	operandNames with: anOperation operands
		do: 
			[:operandName :operand |
			aStream
				nextPutAll: ', ';
				nextPutAll: operandName;
				space;
				nextPutAll: operand key]
]

{ #category : 'explaining' }
GtPdfiOperator >> explanationOf: anOperation [
	^String streamContents: 
			[:stream |
			stream
				nextPutAll: anOperation key;
				nextPutAll: ': ';
				nextPutAll: description.
			self explainOperandsOf: anOperation on: stream.
			stream nextPut: $.]
]

{ #category : 'accessing' }
GtPdfiOperator >> familyName [
	^self class familyName
]

{ #category : 'views' }
GtPdfiOperator >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self summaryItems]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What does this operator do, which operands does it take, and under which names does MuPDF report it?';
		yourself
]

{ #category : 'interpreting' }
GtPdfiOperator >> interpret: anOperation with: anInterpreter [
]

{ #category : 'accessing' }
GtPdfiOperator >> meaningOfOperandAt: anInteger [
	^self operandMeanings at: anInteger ifAbsent: ['']
]

{ #category : 'accessing' }
GtPdfiOperator >> name [
	^name
]

{ #category : 'accessing' }
GtPdfiOperator >> operandMeanings [
	"What each operand means, in the order of the operand names; empty where the names say enough"
	^#()
]

{ #category : 'accessing' }
GtPdfiOperator >> operandNames [
	^operandNames
]

{ #category : 'operation types' }
GtPdfiOperator >> operationClass [
	"INSTRUCTIONS §14.1: the operator chooses the class of the operations it heads"
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiOperator >> printOn: aStream [
	aStream
		nextPutAll: name;
		nextPutAll: ' (';
		nextPutAll: self familyName;
		nextPut: $)
]

{ #category : 'initialization' }
GtPdfiOperator >> setName: aString description: aDescription operandNames: aCollection blockRole: aBlockRole reportedNames: anArray [
	name := aString.
	description := aDescription.
	operandNames := aCollection asArray.
	blockRole := aBlockRole.
	reportedNames := anArray
]

{ #category : 'content' }
GtPdfiOperator >> shownStringsOf: anOperation [
	^#()
]

{ #category : 'views' }
GtPdfiOperator >> summaryItems [
	^
	{'Token' -> name.
	'Family' -> self familyName.
	'Description' -> description.
	'Operands' -> (' ' join: operandNames).
	'Class' -> self class name.
	'Block role' -> blockRole.
	'Reported by MuPDF as' -> reportedNames}
]

{ #category : 'diff' }
GtPdfiOperator >> topLevelDepthChange [
	"INSTRUCTIONS §8.4.2: q, BT, BMC and BDC open a top-level block, Q, ET and EMC close it"
	^blockRole topLevelDepthChange
]
