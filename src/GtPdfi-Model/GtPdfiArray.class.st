"
I represent a PDF array value. I hold my items in order, compare them item by item in a diff, and answer a GtPdfiRect from rectOr: when I have exactly four items that resolve to numbers.
"
Class {
	#name : 'GtPdfiArray',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'items'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiArray class >> items: anArray [
	^self items: anArray range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiArray class >> items: anArray range: aRange [
	^self new setItems: anArray range: aRange
]

{ #category : 'text map' }
GtPdfiArray >> addCMapRangeTextTo: aTextMap code: anInteger offset: anOffset [
	anOffset < items size
		ifTrue: [(items at: anOffset + 1) addCMapTextTo: aTextMap code: anInteger]
]

{ #category : 'content' }
GtPdfiArray >> addStringsTo: aCollection [
	items do: [:each | each addStringsTo: aCollection]
]

{ #category : 'enumerating' }
GtPdfiArray >> childValuesDo: aBlock [
	items do: aBlock
]

{ #category : 'diff' }
GtPdfiArray >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithArray: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiArray >> diffWithArray: anArray at: aPath in: anObjectDiff [
	^anObjectDiff compareItemsOf: anArray with: self at: aPath
]

{ #category : 'querying' }
GtPdfiArray >> filterItems [
	^items
]

{ #category : 'accessing' }
GtPdfiArray >> items [
	^items
]

{ #category : 'accessing' }
GtPdfiArray >> kindName [
	^'array'
]

{ #category : 'querying' }
GtPdfiArray >> parameterItemsFrom: aValue [
	^aValue items
]

{ #category : 'copying' }
GtPdfiArray >> postCopy [
	super postCopy.
	items := items collect: [:each | each copy]
]

{ #category : 'printing' }
GtPdfiArray >> printKeyOn: aStream [
	aStream nextPut: $[.
	items do: [:each | each printKeyOn: aStream] separatedBy: [aStream space].
	aStream nextPut: $]
]

{ #category : 'printing' }
GtPdfiArray >> printPdfOn: aStream [
	aStream nextPut: $[.
	items do: [:each | each printPdfOn: aStream] separatedBy: [aStream space].
	aStream nextPut: $]
]

{ #category : 'querying' }
GtPdfiArray >> rectOr: aDefault [
	| numbers |
	(items size = 4 and: [items allSatisfy: [:each | each resolved isNumber]])
		ifFalse: [^aDefault].
	numbers := items collect: [:each | each resolved numberOr: 0].
	^GtPdfiRect
		left: (numbers at: 1)
		top: (numbers at: 2)
		right: (numbers at: 3)
		bottom: (numbers at: 4)
]

{ #category : 'initialization' }
GtPdfiArray >> setItems: anArray range: aRange [
	self setRange: aRange.
	items := anArray
]

{ #category : 'content' }
GtPdfiArray >> showFor: anOperation with: anInterpreter [
	items do: [:each | each showFor: anOperation with: anInterpreter]
]

{ #category : 'accessing' }
GtPdfiArray >> size [
	^items size
]

{ #category : 'accessing' }
GtPdfiArray >> treeChildren [
	^items
		withIndexCollect: [:each :index | ('[' , (index - 1) printString , ']') -> each]
]
