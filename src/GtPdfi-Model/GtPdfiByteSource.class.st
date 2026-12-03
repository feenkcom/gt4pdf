"
I am a named byte array that byte ranges point into, with hex and text views. My subclasses are the PDF file itself, the decoded data of a stream, and the joined contents of a page; contentRangeFrom:to: maps an offset range in my bytes to a GtPdfiByteRange.
"
Class {
	#name : 'GtPdfiByteSource',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'name'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiByteSource class >> bytes: aByteArray name: aString [
	^self new setBytes: aByteArray name: aString
]

{ #category : 'accessing' }
GtPdfiByteSource >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfiByteSource >> contentOffsetOf: aRange [
	^aRange start
]

{ #category : 'accessing' }
GtPdfiByteSource >> contentRangeFrom: aStart to: aStop [
	^GtPdfiByteRange source: self start: aStart stop: aStop
]

{ #category : 'views' }
GtPdfiByteSource >> gtHexFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		hexOf: bytes
		on: aView
		title: 'Hex'
		priority: 10)
		question: 'What are the bytes of this source, in hex?';
		yourself
]

{ #category : 'views' }
GtPdfiByteSource >> gtTextFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		textOf: bytes
		on: aView
		title: 'Text'
		priority: 20)
		question: 'What do the bytes of this source read as text?';
		yourself
]

{ #category : 'accessing' }
GtPdfiByteSource >> latin1String [
	^bytes asString
]

{ #category : 'accessing' }
GtPdfiByteSource >> name [
	^name
]

{ #category : 'printing' }
GtPdfiByteSource >> printOn: aStream [
	aStream
		nextPutAll: name;
		nextPutAll: ' (';
		print: bytes size;
		nextPutAll: ' bytes)'
]

{ #category : 'initialization' }
GtPdfiByteSource >> setBytes: aByteArray name: aString [
	bytes := aByteArray asByteArray.
	name := aString
]

{ #category : 'accessing' }
GtPdfiByteSource >> size [
	^bytes size
]
