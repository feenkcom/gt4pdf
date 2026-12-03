"
I am a half-open range [start, stop) of zero-based byte offsets in a byte source. Values, objects, segments and findings point to their bytes with me; my views show those bytes in the source and as hex.
"
Class {
	#name : 'GtPdfiByteRange',
	#superclass : 'Object',
	#instVars : [
		'source',
		'start',
		'stop'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiByteRange class >> source: aByteSource start: aStart stop: aStop [
	^self new setSource: aByteSource start: aStart stop: aStop
]

{ #category : 'accessing' }
GtPdfiByteRange >> bytes [
	^source bytes copyFrom: start + 1 to: stop
]

{ #category : 'views' }
GtPdfiByteRange >> gtBytesFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		hexOf: self bytes
		on: aView
		title: 'Bytes'
		priority: 20)
		question: 'What are the bytes of this range, in hex?';
		yourself
]

{ #category : 'views' }
GtPdfiByteRange >> gtSourceFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		sourceOf: self
		on: aView
		title: 'Source'
		priority: 10)
		question: 'Where does this range lie in its source, and which bytes surround it?';
		yourself
]

{ #category : 'testing' }
GtPdfiByteRange >> hasRange [
	^true
]

{ #category : 'printing' }
GtPdfiByteRange >> printOn: aStream [
	aStream
		nextPut: $[;
		print: start;
		nextPutAll: ', ';
		print: stop;
		nextPut: $)
]

{ #category : 'initialization' }
GtPdfiByteRange >> setSource: aByteSource start: aStart stop: aStop [
	source := aByteSource.
	start := aStart.
	stop := aStop
]

{ #category : 'accessing' }
GtPdfiByteRange >> size [
	^stop - start
]

{ #category : 'printing' }
GtPdfiByteRange >> sizeDescription [
	^self size printString
]

{ #category : 'accessing' }
GtPdfiByteRange >> source [
	^source
]

{ #category : 'accessing' }
GtPdfiByteRange >> start [
	^start
]

{ #category : 'accessing' }
GtPdfiByteRange >> stop [
	^stop
]
