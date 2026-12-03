"
I stand for the decoded data of a stream whose decoding failed, in the inflate of the scanner or in the backend, with the failure as reason. decodeFailureDo: evaluates its block with the reason, and during a scan I report a GtPdfiStreamDecodeFailedFinding through the scanner.
"
Class {
	#name : 'GtPdfiDecodeFailedStream',
	#superclass : 'GtPdfiUndecodedStream',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiDecodeFailedStream >> decodeFailureDo: aBlock [
	aBlock value: reason
]

{ #category : 'decoding' }
GtPdfiDecodeFailedStream >> reportUndecodedFor: anObject to: aScanner [
	aScanner addDecodeFailure: reason for: anObject
]
