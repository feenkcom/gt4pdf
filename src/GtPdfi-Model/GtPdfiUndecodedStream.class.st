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

{ #category : 'decoding' }
GtPdfiUndecodedStream >> ifDecoded: aBlock ifUndecoded: anotherBlock [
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
