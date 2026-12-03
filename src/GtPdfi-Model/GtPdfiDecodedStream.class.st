"
I am the decoded data of a stream as a byte source, produced by the stream decoder of the scanner or read from the backend dump. ifDecoded:ifUndecoded: evaluates the first block with me; the undecoded alternatives are GtPdfiUndecodedStream and its subclasses.
"
Class {
	#name : 'GtPdfiDecodedStream',
	#superclass : 'GtPdfiByteSource',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiDecodedStream >> decodeFailureDo: aBlock [
]

{ #category : 'decoding' }
GtPdfiDecodedStream >> ifDecoded: aBlock ifUndecoded: anotherBlock [
	^aBlock value: self
]

{ #category : 'testing' }
GtPdfiDecodedStream >> isDecoded [
	^true
]

{ #category : 'accessing' }
GtPdfiDecodedStream >> reason [
	^'decoded'
]

{ #category : 'decoding' }
GtPdfiDecodedStream >> reportUndecodedFor: anObject to: aScanner [
]
