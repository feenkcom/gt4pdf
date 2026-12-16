"
I am an abstract compression filter whose decode parameters may name a predictor (PDF 32000-1 §7.4.4.4). I undo my predictor on the decompressed data before passing them to the next filter.
"
Class {
	#name : 'GtPdfiPredictedFilter',
	#superclass : 'GtPdfiDecodingFilter',
	#instVars : [
		'predictor'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiPredictedFilter >> pass: aByteArray name: aString [
	"PDF 32000-1 §7.4.4.4: the predictor is undone on the decompressed data, before the next filter"
	^predictor unpredict: aByteArray then: next name: aString
]

{ #category : 'accessing' }
GtPdfiPredictedFilter >> predictor [
	^predictor
]

{ #category : 'initialization' }
GtPdfiPredictedFilter >> setParameters: aDictionary next: aFilter [
	super setParameters: aDictionary next: aFilter.
	predictor := GtPdfiPredictor forParameters: aDictionary
]
