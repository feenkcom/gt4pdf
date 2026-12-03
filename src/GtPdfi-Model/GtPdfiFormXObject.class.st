"
I represent a form XObject: a content stream with a /BBox, a /Matrix and optional /Resources. A Do of me expands into GtPdfiFormContents, as an annotation appearance I give GtPdfiAppearanceContents, and my Operations view shows me on my own as GtPdfiStandaloneFormContents.
"
Class {
	#name : 'GtPdfiFormXObject',
	#superclass : 'GtPdfiXObject',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFormXObject class >> document: aDocument object: anObject [
	^self new setDocument: aDocument object: anObject
]

{ #category : 'attribution' }
GtPdfiFormXObject >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk addFormInvocationOf: anOperation
]

{ #category : 'content' }
GtPdfiFormXObject >> addInvocation: anOperation to: aBlockBuilder [
	aBlockBuilder invokeForm: self operation: anOperation
]

{ #category : 'querying' }
GtPdfiFormXObject >> addReachableObjectsTo: aSet [
	(aSet includes: object) ifTrue: [^self].
	aSet add: object.
	self resources addReachableObjectsTo: aSet
]

{ #category : 'content' }
GtPdfiFormXObject >> appearanceContentsFor: anAnnotation [
	^Array
		with: (GtPdfiAppearanceContents annotation: anAnnotation form: self)
]

{ #category : 'querying' }
GtPdfiFormXObject >> appearanceOf [
	^document annotationsWithAppearance: object
]

{ #category : 'accessing' }
GtPdfiFormXObject >> bbox [
	^(self dictionary resolvedAt: 'BBox') rectOr: GtPdfiNoRect new
]

{ #category : 'content' }
GtPdfiFormXObject >> decodedBytes [
	^self stream decodedOr: (GtPdfiDecodedStream bytes: #[]
				name: 'object ' , object number printString , ' (not decoded)')
]

{ #category : 'views' }
GtPdfiFormXObject >> gtAppearanceOfFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		annotations: [self appearanceOf]
		on: aView
		priority: 30)
		question: 'Which annotations use this form as their appearance?';
		yourself
]

{ #category : 'views' }
GtPdfiFormXObject >> gtOperationsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Operations';
		question: 'Which operations does this form contain?';
		priority: 25;
		object: [GtPdfiStandaloneFormContents form: self];
		view: #gtOperationsFor:
]

{ #category : 'accessing' }
GtPdfiFormXObject >> matrix [
	| items |
	items := (self dictionary resolvedAt: 'Matrix') items
				collect: [:each | each resolved numberOr: 0].
	^items size = 6
		ifTrue: [GtPdfiMatrix fromArray: items]
		ifFalse: [GtPdfiMatrix identity]
]

{ #category : 'accessing' }
GtPdfiFormXObject >> resources [
	^GtPdfiResources
		document: document
		dictionary: (self dictionary resolvedAt: 'Resources') dictionaryOrEmpty
		supplier: object
]

{ #category : 'content' }
GtPdfiFormXObject >> resourcesOr: aResources [
	^(self dictionary includesKey: 'Resources')
		ifTrue: [self resources]
		ifFalse: [aResources]
]

{ #category : 'views' }
GtPdfiFormXObject >> summaryItems [
	^super summaryItems , 
			{'BBox' -> self bbox.
			'Matrix' -> self matrix.
			'Resources' -> self resources}
]
