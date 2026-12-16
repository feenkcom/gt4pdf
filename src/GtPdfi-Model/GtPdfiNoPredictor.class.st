"
I am the predictor 1, no prediction: I hand the data on unchanged.
"
Class {
	#name : 'GtPdfiNoPredictor',
	#superclass : 'GtPdfiPredictor',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoPredictor >> printOn: aStream [
	aStream nextPutAll: 'no predictor'
]

{ #category : 'decoding' }
GtPdfiNoPredictor >> unpredict: aByteArray then: aFilter name: aString [
	^aFilter decode: aByteArray name: aString
]
