"
I represent a PDF integer value. integerOr: and numberOr: answer my value, and when a text-showing operation shows me, as in a TJ array, I adjust the text position.
"
Class {
	#name : 'GtPdfiInteger',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInteger class >> value: anInteger [
	^self value: anInteger range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiInteger class >> value: anInteger range: aRange [
	^self new setValue: anInteger range: aRange
]

{ #category : 'text map' }
GtPdfiInteger >> addDifferenceTo: anEncodingTextMap [
	anEncodingTextMap setNextCode: value
]

{ #category : 'content' }
GtPdfiInteger >> colorComponent [
	^value
]

{ #category : 'diff' }
GtPdfiInteger >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithInteger: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiInteger >> diffWithInteger: anInteger at: aPath in: anObjectDiff [
	^anObjectDiff compareNumber: anInteger with: self at: aPath
]

{ #category : 'querying' }
GtPdfiInteger >> integerOr: aDefault [
	^value
]

{ #category : 'testing' }
GtPdfiInteger >> isNumber [
	^true
]

{ #category : 'accessing' }
GtPdfiInteger >> kindName [
	^'integer'
]

{ #category : 'querying' }
GtPdfiInteger >> numberOr: aDefault [
	^value
]

{ #category : 'querying' }
GtPdfiInteger >> parameterIntegerOr: anInteger ifInvalid: aBlock [
	^value
]

{ #category : 'printing' }
GtPdfiInteger >> printKeyOn: aStream [
	aStream nextPutAll: (GtPdfiValue keyOfNumber: value)
]

{ #category : 'printing' }
GtPdfiInteger >> printPdfOn: aStream [
	aStream print: value
]

{ #category : 'initialization' }
GtPdfiInteger >> setValue: anInteger range: aRange [
	self setRange: aRange.
	value := anInteger
]

{ #category : 'content' }
GtPdfiInteger >> showFor: anOperation with: anInterpreter [
	anInterpreter adjustText: value
]

{ #category : 'accessing' }
GtPdfiInteger >> value [
	^value
]
