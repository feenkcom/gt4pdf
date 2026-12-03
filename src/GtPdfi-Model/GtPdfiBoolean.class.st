"
I represent a PDF boolean value, true or false. booleanOr: answers my value; in a diff I am compared by value with another boolean, and any other kind of value counts as a change.
"
Class {
	#name : 'GtPdfiBoolean',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiBoolean class >> value: aBoolean [
	^self value: aBoolean range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiBoolean class >> value: aBoolean range: aRange [
	^self new setValue: aBoolean range: aRange
]

{ #category : 'querying' }
GtPdfiBoolean >> booleanOr: aDefault [
	^value
]

{ #category : 'diff' }
GtPdfiBoolean >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithBoolean: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiBoolean >> diffWithBoolean: aBoolean at: aPath in: anObjectDiff [
	^anObjectDiff compareValueOf: aBoolean with: self at: aPath
]

{ #category : 'accessing' }
GtPdfiBoolean >> kindName [
	^'boolean'
]

{ #category : 'printing' }
GtPdfiBoolean >> printPdfOn: aStream [
	aStream print: value
]

{ #category : 'initialization' }
GtPdfiBoolean >> setValue: aBoolean range: aRange [
	self setRange: aRange.
	value := aBoolean
]

{ #category : 'accessing' }
GtPdfiBoolean >> value [
	^value
]
