"
I represent a PDF name value, /Name; my value is the name without the slash. isName: and nameOr: let callers test and read me without type checks.
"
Class {
	#name : 'GtPdfiName',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiName class >> value: aString [
	^self value: aString range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiName class >> value: aString range: aRange [
	^self new setValue: aString range: aRange
]

{ #category : 'text map' }
GtPdfiName >> addDifferenceTo: anEncodingTextMap [
	anEncodingTextMap addDifferenceName: value
]

{ #category : 'text map' }
GtPdfiName >> baseEncodingEntry [
	^self
]

{ #category : 'content' }
GtPdfiName >> colorComponent [
	^value
]

{ #category : 'diff' }
GtPdfiName >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithName: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiName >> diffWithName: aName at: aPath in: anObjectDiff [
	^anObjectDiff compareValueOf: aName with: self at: aPath
]

{ #category : 'testing' }
GtPdfiName >> isName: aString [
	^value = aString
]

{ #category : 'accessing' }
GtPdfiName >> kindName [
	^'name'
]

{ #category : 'querying' }
GtPdfiName >> nameOr: aDefault [
	^value
]

{ #category : 'printing' }
GtPdfiName >> printPdfOn: aStream [
	aStream
		nextPut: $/;
		nextPutAll: value
]

{ #category : 'initialization' }
GtPdfiName >> setValue: aString range: aRange [
	self setRange: aRange.
	value := aString
]

{ #category : 'accessing' }
GtPdfiName >> value [
	^value
]
