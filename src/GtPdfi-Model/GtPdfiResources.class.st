"
I am the resource dictionary a content source uses, with the object that supplies it (a page tree node, a form XObject, or none). I look up fonts and XObjects by name in the document, answering a GtPdfiMissingFont or GtPdfiMissingXObject when absent, give the other categories as dictionaries and answer the objects reachable from my fonts and XObjects.
"
Class {
	#name : 'GtPdfiResources',
	#superclass : 'Object',
	#instVars : [
		'document',
		'dictionary',
		'supplier'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiResources class >> document: aDocument dictionary: aDictionary supplier: anObject [
	^self new setDocument: aDocument dictionary: aDictionary supplier: anObject
]

{ #category : 'instance creation' }
GtPdfiResources class >> emptyFor: aDocument [
	^self
		document: aDocument
		dictionary: GtPdfiNull absent dictionaryOrEmpty
		supplier: (GtPdfiMissingObject number: 0)
]

{ #category : 'querying' }
GtPdfiResources >> addReachableObjectsTo: aSet [
	self fonts do: [:each | each value addUsedObjectsTo: aSet].
	self xObjects do: [:each | each value addReachableObjectsTo: aSet]
]

{ #category : 'accessing' }
GtPdfiResources >> category: aKey [
	^(dictionary resolvedAt: aKey) dictionaryOrEmpty
]

{ #category : 'accessing' }
GtPdfiResources >> colorSpaces [
	^self category: 'ColorSpace'
]

{ #category : 'accessing' }
GtPdfiResources >> dictionary [
	^dictionary
]

{ #category : 'accessing' }
GtPdfiResources >> entries [
	^dictionary associations flatCollect: 
			[:category |
			category value resolved dictionaryOrEmpty associations collect: 
					[:entry |
					GtPdfiResourceEntry
						category: category key value
						name: entry key value
						value: entry value]]
]

{ #category : 'accessing' }
GtPdfiResources >> extGStateNamed: aString [
	^(self extGStates resolvedAt: aString) dictionaryOrEmpty
]

{ #category : 'accessing' }
GtPdfiResources >> extGStates [
	^self category: 'ExtGState'
]

{ #category : 'accessing' }
GtPdfiResources >> fontNamed: aString [
	^document fontNamed: aString in: ((self category: 'Font') at: aString)
]

{ #category : 'accessing' }
GtPdfiResources >> fonts [
	^(self category: 'Font') associations collect: 
			[:each |
			each key value -> (document fontNamed: each key value in: each value)]
]

{ #category : 'views' }
GtPdfiResources >> gtDictionaryFor: aView [
	<gtView>
	^(aView forward)
		title: 'Dictionary';
		question: 'What does the /Resources dictionary contain?';
		priority: 20;
		object: [dictionary];
		view: #gtValueTreeFor:
]

{ #category : 'views' }
GtPdfiResources >> gtEntriesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Entries';
		question: 'Which named resources are available, in which category, and which object supplies them?';
		priority: 10;
		items: [self entries];
		column: 'Category'
			text: [:each | each category]
			width: 100;
		column: 'Name'
			text: [:each | each name]
			width: 100;
		column: 'Value'
			text: [:each | each value shortDescription]
			width: 160;
		column: 'Supplied by' text: [:each | supplier printString];
		send: [:each | each value spawnTarget]
]

{ #category : 'accessing' }
GtPdfiResources >> patterns [
	^self category: 'Pattern'
]

{ #category : 'printing' }
GtPdfiResources >> printOn: aStream [
	aStream
		nextPutAll: 'resources from ';
		print: supplier
]

{ #category : 'accessing' }
GtPdfiResources >> properties [
	^self category: 'Properties'
]

{ #category : 'querying' }
GtPdfiResources >> reachableObjects [
	| reached |
	reached := IdentitySet new.
	self addReachableObjectsTo: reached.
	^reached
]

{ #category : 'initialization' }
GtPdfiResources >> setDocument: aDocument dictionary: aDictionary supplier: anObject [
	document := aDocument.
	dictionary := aDictionary.
	supplier := anObject
]

{ #category : 'accessing' }
GtPdfiResources >> shadings [
	^self category: 'Shading'
]

{ #category : 'accessing' }
GtPdfiResources >> supplier [
	^supplier
]

{ #category : 'accessing' }
GtPdfiResources >> xObjectNamed: aString [
	^document xObjectNamed: aString
		in: ((self category: 'XObject') at: aString)
]

{ #category : 'accessing' }
GtPdfiResources >> xObjects [
	^(self category: 'XObject') associations collect: 
			[:each |
			each key value -> (document xObjectNamed: each key value in: each value)]
]
