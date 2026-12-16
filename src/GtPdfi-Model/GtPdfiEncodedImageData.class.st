"
I am the data of an image stream whose last filter is an image filter, after the filters before it are decoded: the JPEG, CCITT, JPEG 2000 or JBIG2 data, kept encoded, with the image filter and its parameters. I am not decoded data: like GtPdfiUndecodedStream I answer the undecoded alternative of ifDecoded:ifUndecoded:, but I report no finding except the problems a filter before the image filter worked around.
"
Class {
	#name : 'GtPdfiEncodedImageData',
	#superclass : 'GtPdfiByteSource',
	#instVars : [
		'codec',
		'problems'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiEncodedImageData class >> bytes: aByteArray codec: anImageFilter name: aString [
	^self new setBytes: aByteArray codec: anImageFilter name: aString
]

{ #category : 'instance creation' }
GtPdfiEncodedImageData class >> bytes: aByteArray codec: anImageFilter name: aString problems: aCollection [
	^self new
		setBytes: aByteArray
		codec: anImageFilter
		name: aString
		problems: aCollection
]

{ #category : 'accessing' }
GtPdfiEncodedImageData >> codec [
	^codec
]

{ #category : 'decoding' }
GtPdfiEncodedImageData >> decodeFailureDo: aBlock [
	
]

{ #category : 'views' }
GtPdfiEncodedImageData >> gtImageFor: aView [
	<gtView>
	^(codec imageViewOf: bytes on: aView)
		question: 'Which image do these encoded data show?';
		yourself
]

{ #category : 'views' }
GtPdfiEncodedImageData >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Image filter' -> codec.
			'Decode parameters' -> codec parameters.
			'Encoded bytes' -> bytes size}]
		on: aView
		title: 'Summary'
		priority: 1)
		question: 'In which image filter are these data encoded, with which parameters, and how many bytes are they?';
		yourself
]

{ #category : 'decoding' }
GtPdfiEncodedImageData >> ifDecoded: aBlock ifUndecoded: anotherBlock [
	^anotherBlock value
]

{ #category : 'decoding' }
GtPdfiEncodedImageData >> ifEncodedImage: aBlock ifNot: anotherBlock [
	^aBlock value: self
]

{ #category : 'testing' }
GtPdfiEncodedImageData >> isDecoded [
	^false
]

{ #category : 'printing' }
GtPdfiEncodedImageData >> printOn: aStream [
	aStream
		nextPutAll: name;
		nextPutAll: ' (';
		print: bytes size;
		nextPutAll: ' bytes of ';
		print: codec;
		nextPutAll: ' image data)'
]

{ #category : 'accessing' }
GtPdfiEncodedImageData >> problems [
	^problems
]

{ #category : 'accessing' }
GtPdfiEncodedImageData >> reason [
	^'image data kept encoded in ' , codec printString
]

{ #category : 'decoding' }
GtPdfiEncodedImageData >> reportUndecodedFor: anObject to: aScanner [
	problems do: [:each | aScanner addDecodeFailure: each for: anObject]
]

{ #category : 'initialization' }
GtPdfiEncodedImageData >> setBytes: aByteArray codec: anImageFilter name: aString [
	self
		setBytes: aByteArray
		codec: anImageFilter
		name: aString
		problems: #()
]

{ #category : 'initialization' }
GtPdfiEncodedImageData >> setBytes: aByteArray codec: anImageFilter name: aString problems: aCollection [
	self setBytes: aByteArray name: aString.
	codec := anImageFilter.
	problems := aCollection asArray
]

{ #category : 'decoding' }
GtPdfiEncodedImageData >> withProblem: aString [
	^GtPdfiEncodedImageData
		bytes: bytes
		codec: codec
		name: name
		problems: (problems copyWith: aString)
]
