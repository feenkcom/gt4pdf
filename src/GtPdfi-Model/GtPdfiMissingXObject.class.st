"
I am an XObject a Do names that is not in the resources or not an image or form XObject of the object table. A Do of me paints nothing: the block builder adds it as a plain operation with an unresolved-resource finding, and I expect no units, reach no objects and am used by no pages.
"
Class {
	#name : 'GtPdfiMissingXObject',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMissingXObject class >> name: aName [
	^self new setName: aName
]

{ #category : 'attribution' }
GtPdfiMissingXObject >> addExpectedUnitsOf: anOperation to: aWalk [
]

{ #category : 'content' }
GtPdfiMissingXObject >> addInvocation: anOperation to: aBlockBuilder [
	aBlockBuilder addUnresolvedXObject: self operation: anOperation
]

{ #category : 'querying' }
GtPdfiMissingXObject >> addReachableObjectsTo: aSet [
]

{ #category : 'views' }
GtPdfiMissingXObject >> gtDescriptionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'XObject ' , name
				, ' is not an image or form XObject of the object table.'
		on: aView
		title: 'Description'
		priority: 10)
		question: 'Why is this XObject missing?';
		yourself
]

{ #category : 'views' }
GtPdfiMissingXObject >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'XObject ' , name
				, ' is missing: it is not an image or form XObject of the object table, so the Do paints nothing.'
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Why is this XObject missing and what does its Do paint?';
		yourself
]

{ #category : 'testing' }
GtPdfiMissingXObject >> isImage [
	^false
]

{ #category : 'testing' }
GtPdfiMissingXObject >> isPresent [
	^false
]

{ #category : 'accessing' }
GtPdfiMissingXObject >> name [
	^name
]

{ #category : 'accessing' }
GtPdfiMissingXObject >> object [
	^GtPdfiMissingObject number: 0
]

{ #category : 'printing' }
GtPdfiMissingXObject >> printOn: aStream [
	aStream
		nextPutAll: 'missing XObject ';
		nextPutAll: name
]

{ #category : 'initialization' }
GtPdfiMissingXObject >> setName: aName [
	name := aName
]

{ #category : 'accessing' }
GtPdfiMissingXObject >> subtype [
	^''
]

{ #category : 'querying' }
GtPdfiMissingXObject >> usingPages [
	^#()
]
