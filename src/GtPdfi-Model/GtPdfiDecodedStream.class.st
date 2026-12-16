"
I am the decoded data of a stream as a byte source, produced by the stream decoder of the scanner or read from the backend dump. ifDecoded:ifUndecoded: evaluates the first block with me; the undecoded alternatives are GtPdfiUndecodedStream and its subclasses. I also hold the problems a filter worked around while decoding me (an unknown PNG row type, a single final ASCII85 digit), which the scan reports as GtPdfiStreamDecodeFailedFinding.
"
Class {
	#name : 'GtPdfiDecodedStream',
	#superclass : 'GtPdfiByteSource',
	#instVars : [
		'problems'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDecodedStream class >> bytes: aByteArray name: aString problems: aCollection [
	^self new setBytes: aByteArray name: aString problems: aCollection
]

{ #category : 'decoding' }
GtPdfiDecodedStream >> decodeFailureDo: aBlock [
]

{ #category : 'decoding' }
GtPdfiDecodedStream >> ifDecoded: aBlock ifUndecoded: anotherBlock [
	^aBlock value: self
]

{ #category : 'decoding' }
GtPdfiDecodedStream >> ifEncodedImage: aBlock ifNot: anotherBlock [
	^anotherBlock value
]

{ #category : 'testing' }
GtPdfiDecodedStream >> isDecoded [
	^true
]

{ #category : 'accessing' }
GtPdfiDecodedStream >> problems [
	^problems
]

{ #category : 'accessing' }
GtPdfiDecodedStream >> reason [
	^'decoded'
]

{ #category : 'decoding' }
GtPdfiDecodedStream >> reportUndecodedFor: anObject to: aScanner [
	problems do: [:each | aScanner addDecodeFailure: each for: anObject]
]

{ #category : 'initialization' }
GtPdfiDecodedStream >> setBytes: aByteArray name: aString [
	self setBytes: aByteArray name: aString problems: #()
]

{ #category : 'initialization' }
GtPdfiDecodedStream >> setBytes: aByteArray name: aString problems: aCollection [
	super setBytes: aByteArray name: aString.
	problems := aCollection asArray
]

{ #category : 'decoding' }
GtPdfiDecodedStream >> withProblem: aString [
	^GtPdfiDecodedStream
		bytes: bytes
		name: name
		problems: (problems copyWith: aString)
]
