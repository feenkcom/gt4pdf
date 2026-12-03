"
I am an XObject of a document, built from an image or form stream of the object table; document:object: answers a GtPdfiImageXObject or a GtPdfiFormXObject by /Subtype. Subclasses decide what a Do of the XObject adds to the block tree and to the expected units; I answer my subtype, my stream and the pages using me.
"
Class {
	#name : 'GtPdfiXObject',
	#superclass : 'Object',
	#instVars : [
		'document',
		'object'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiXObject class >> document: aDocument object: anObject [
	"The PDF /Subtype decides the XObject family"
	((anObject value at: 'Subtype') isName: 'Image')
		ifTrue: [^GtPdfiImageXObject new setDocument: aDocument object: anObject].
	^GtPdfiFormXObject new setDocument: aDocument object: anObject
]

{ #category : 'attribution' }
GtPdfiXObject >> addExpectedUnitsOf: anOperation to: aWalk [
]

{ #category : 'content' }
GtPdfiXObject >> addInvocation: anOperation to: aBlockBuilder [
	^self subclassResponsibility
]

{ #category : 'querying' }
GtPdfiXObject >> addReachableObjectsTo: aSet [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiXObject >> dictionary [
	^object value dictionaryOrEmpty
]

{ #category : 'accessing' }
GtPdfiXObject >> document [
	^document
]

{ #category : 'views' }
GtPdfiXObject >> gtStreamFor: aView [
	<gtView>
	^(aView forward)
		title: 'Stream';
		question: 'Which filters encode this XObject stream, and how large is it raw and decoded?';
		priority: 40;
		object: [object value];
		view: #gtFiltersFor:
]

{ #category : 'views' }
GtPdfiXObject >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self summaryItems]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What type of XObject is this and what are its main properties?';
		yourself
]

{ #category : 'views' }
GtPdfiXObject >> gtUsedByFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		pages: [self usingPages]
		on: aView
		title: 'Used by'
		priority: 20)
		question: 'Which pages use this XObject?';
		yourself
]

{ #category : 'testing' }
GtPdfiXObject >> isImage [
	^false
]

{ #category : 'testing' }
GtPdfiXObject >> isPresent [
	^true
]

{ #category : 'accessing' }
GtPdfiXObject >> object [
	^object
]

{ #category : 'printing' }
GtPdfiXObject >> printOn: aStream [
	aStream
		nextPutAll: self subtype;
		nextPutAll: ' XObject (object ';
		print: object number;
		nextPut: $)
]

{ #category : 'initialization' }
GtPdfiXObject >> setDocument: aDocument object: anObject [
	document := aDocument.
	object := anObject
]

{ #category : 'accessing' }
GtPdfiXObject >> stream [
	^object value
]

{ #category : 'accessing' }
GtPdfiXObject >> subtype [
	^(self dictionary at: 'Subtype') nameOr: ''
]

{ #category : 'views' }
GtPdfiXObject >> summaryItems [
	^
	{'Subtype' -> self subtype.
	'Object' -> object}
]

{ #category : 'querying' }
GtPdfiXObject >> usingPages [
	^document pagesUsing: object
]
