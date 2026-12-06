"
I am a bullet or numbered list of items, each item a list of blocks.
"
Class {
	#name : 'GtPdfwListBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'kind',
		'items'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwListBlock class >> kind: aListKind items: aCollection [
	^self new setKind: aListKind items: aCollection asArray
]

{ #category : 'layout' }
GtPdfwListBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addList: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwListBlock >> children [
	^items
]

{ #category : 'accessing' }
GtPdfwListBlock >> items [
	^items
]

{ #category : 'accessing' }
GtPdfwListBlock >> kind [
	^kind
]

{ #category : 'accessing' }
GtPdfwListBlock >> kindName [
	^'list'
]

{ #category : 'initialization' }
GtPdfwListBlock >> setKind: aListKind items: anArray [
	kind := aListKind.
	items := anArray
]

{ #category : 'accessing' }
GtPdfwListBlock >> summaryText [
	^kind description , ', ' , items size printString , ' items'
]

{ #category : 'copying' }
GtPdfwListBlock >> withOrigin: anOrigin [
	"A list and its items come from one source: they share the origin"
	^(super withOrigin: anOrigin) setKind: kind
		items: (items collect: [:each | each withOrigin: anOrigin])
]
