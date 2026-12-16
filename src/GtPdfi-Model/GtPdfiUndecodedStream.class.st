"
I stand for the decoded data of a stream when it is not available, with the reason why, such as an encrypted document or no decoded data in the backend dump. I have size 0 and ifDecoded:ifUndecoded: evaluates the second block; my subclasses also report a decode failure or an unsupported encoding.
"
Class {
	#name : 'GtPdfiUndecodedStream',
	#superclass : 'Object',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiUndecodedStream class >> reason: aString [
	^self new setReason: aString
]

{ #category : 'decoding' }
GtPdfiUndecodedStream >> decodeFailureDo: aBlock [
]

{ #category : 'views' }
GtPdfiUndecodedStream >> gtImageFor: aView [
	"Not a view of mine: the Image view of a stream forwards here when the encoded image data of a backend stream cannot be decoded"
	^(GtPdfiViewSupport
		explanation: 'The image data could not be decoded: ' , reason
		on: aView
		title: 'Image'
		priority: 40)
		question: 'Which image do these data show?';
		yourself
]

{ #category : 'decoding' }
GtPdfiUndecodedStream >> ifDecoded: aBlock ifUndecoded: anotherBlock [
	^anotherBlock value
]

{ #category : 'decoding' }
GtPdfiUndecodedStream >> ifEncodedImage: aBlock ifNot: anotherBlock [
	^anotherBlock value
]

{ #category : 'testing' }
GtPdfiUndecodedStream >> isDecoded [
	^false
]

{ #category : 'printing' }
GtPdfiUndecodedStream >> printOn: aStream [
	aStream
		nextPutAll: 'not decoded: ';
		nextPutAll: reason
]

{ #category : 'accessing' }
GtPdfiUndecodedStream >> reason [
	^reason
]

{ #category : 'decoding' }
GtPdfiUndecodedStream >> reportUndecodedFor: anObject to: aScanner [
]

{ #category : 'initialization' }
GtPdfiUndecodedStream >> setReason: aString [
	reason := aString
]

{ #category : 'accessing' }
GtPdfiUndecodedStream >> size [
	^0
]

{ #category : 'decoding' }
GtPdfiUndecodedStream >> withProblem: aString [
	"My reason is reported, not what an earlier filter repaired"
	^self
]
