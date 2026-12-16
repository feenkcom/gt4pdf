"
I represent the PDF null value. GtPdfiNull absent is also the value answered for a missing dictionary entry or a missing object, and in a diff a null compared with a null is no change.
"
Class {
	#name : 'GtPdfiNull',
	#superclass : 'GtPdfiValue',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiNull class >> absent [
	^self range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiNull class >> range: aRange [
	^self new setRange: aRange
]

{ #category : 'diff' }
GtPdfiNull >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithNull: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiNull >> diffWithNull: aNull at: aPath in: anObjectDiff [
]

{ #category : 'querying' }
GtPdfiNull >> filterItems [
	^#()
]

{ #category : 'testing' }
GtPdfiNull >> isNull [
	^true
]

{ #category : 'accessing' }
GtPdfiNull >> kindName [
	^'null'
]

{ #category : 'querying' }
GtPdfiNull >> parameterIntegerOr: anInteger ifInvalid: aBlock [
	^anInteger
]

{ #category : 'printing' }
GtPdfiNull >> printPdfOn: aStream [
	aStream nextPutAll: 'null'
]
