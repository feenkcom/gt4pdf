"
I am a /Predictor value that PDF does not define (3 to 9, above 15). I answer a GtPdfiUnsupportedEncodingStream that names it.
"
Class {
	#name : 'GtPdfiUnsupportedPredictor',
	#superclass : 'GtPdfiPredictor',
	#instVars : [
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiUnsupportedPredictor class >> value: anInteger [
	^self new setValue: anInteger
]

{ #category : 'printing' }
GtPdfiUnsupportedPredictor >> printOn: aStream [
	aStream
		nextPutAll: 'unsupported predictor ';
		print: value
]

{ #category : 'initialization' }
GtPdfiUnsupportedPredictor >> setValue: anInteger [
	value := anInteger
]

{ #category : 'decoding' }
GtPdfiUnsupportedPredictor >> unpredict: aByteArray then: aFilter name: aString [
	^GtPdfiUnsupportedEncodingStream feature: 'predictor ' , value printString
]
