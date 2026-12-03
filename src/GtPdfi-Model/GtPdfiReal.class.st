"
I represent a PDF real number value. numberOr: answers my value, my key prints it with at most 3 decimals, and when a text-showing operation shows me, as in a TJ array, I adjust the text position.
"
Class {
	#name : 'GtPdfiReal',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiReal class >> value: aNumber [
	^self value: aNumber range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiReal class >> value: aNumber range: aRange [
	^self new setValue: aNumber range: aRange
]

{ #category : 'text map' }
GtPdfiReal >> addDifferenceTo: anEncodingTextMap [
	anEncodingTextMap setNextCode: value truncated
]

{ #category : 'content' }
GtPdfiReal >> colorComponent [
	^value
]

{ #category : 'diff' }
GtPdfiReal >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithReal: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiReal >> diffWithReal: aReal at: aPath in: anObjectDiff [
	^anObjectDiff compareNumber: aReal with: self at: aPath
]

{ #category : 'testing' }
GtPdfiReal >> isNumber [
	^true
]

{ #category : 'accessing' }
GtPdfiReal >> kindName [
	^'real'
]

{ #category : 'querying' }
GtPdfiReal >> numberOr: aDefault [
	^value
]

{ #category : 'printing' }
GtPdfiReal >> printKeyOn: aStream [
	aStream nextPutAll: (GtPdfiValue keyOfNumber: value)
]

{ #category : 'printing' }
GtPdfiReal >> printPdfOn: aStream [
	aStream print: value
]

{ #category : 'initialization' }
GtPdfiReal >> setValue: aNumber range: aRange [
	self setRange: aRange.
	value := aNumber
]

{ #category : 'content' }
GtPdfiReal >> showFor: anOperation with: anInterpreter [
	anInterpreter adjustText: value
]

{ #category : 'accessing' }
GtPdfiReal >> value [
	^value
]
