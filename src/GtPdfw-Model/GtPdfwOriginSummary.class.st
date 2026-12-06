"
I summarise an origin in a kind and a one-line description, without referring to blocks, commands or figures, so that problems can keep me.
"
Class {
	#name : 'GtPdfwOriginSummary',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'description'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwOriginSummary class >> kind: aString description: aDescription [
	^self new setKind: aString description: aDescription
]

{ #category : 'accessing' }
GtPdfwOriginSummary >> description [
	^description
]

{ #category : 'views' }
GtPdfwOriginSummary >> gtDescriptionFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Description';
		question: 'From which kind of block, and from what, does this come?';
		priority: 10;
		text: [self printString asRopedText]
]

{ #category : 'accessing' }
GtPdfwOriginSummary >> kind [
	^kind
]

{ #category : 'printing' }
GtPdfwOriginSummary >> printOn: aStream [
	aStream
		nextPutAll: kind;
		nextPutAll: ': ';
		nextPutAll: description
]

{ #category : 'initialization' }
GtPdfwOriginSummary >> setKind: aString description: aDescription [
	kind := aString.
	description := aDescription
]
