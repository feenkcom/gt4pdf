"
I am a predictor whose decode parameters are malformed: a value that is not an integer, or one outside PDF 32000-1 Table 8. I answer a GtPdfiDecodeFailedStream with the reason.
"
Class {
	#name : 'GtPdfiInvalidPredictor',
	#superclass : 'GtPdfiPredictor',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInvalidPredictor class >> reason: aString [
	^self new setReason: aString
]

{ #category : 'printing' }
GtPdfiInvalidPredictor >> printOn: aStream [
	aStream nextPutAll: reason
]

{ #category : 'initialization' }
GtPdfiInvalidPredictor >> setReason: aString [
	reason := aString
]

{ #category : 'decoding' }
GtPdfiInvalidPredictor >> unpredict: aByteArray then: aFilter name: aString [
	^GtPdfiDecodeFailedStream reason: reason
]
