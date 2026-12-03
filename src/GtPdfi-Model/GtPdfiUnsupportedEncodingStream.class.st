"
I stand for the decoded data of a stream left undecoded because its encoding is not supported: a filter chain, a filter other than /FlateDecode, or a predictor other than none and the PNG predictors 10 to 15. During a scan I report the feature as a GtPdfiUnsupportedFeatureFinding.
"
Class {
	#name : 'GtPdfiUnsupportedEncodingStream',
	#superclass : 'GtPdfiUndecodedStream',
	#instVars : [
		'feature'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiUnsupportedEncodingStream class >> feature: aFeatureString [
	^self new setFeature: aFeatureString
]

{ #category : 'accessing' }
GtPdfiUnsupportedEncodingStream >> feature [
	^feature
]

{ #category : 'decoding' }
GtPdfiUnsupportedEncodingStream >> reportUndecodedFor: anObject to: aScanner [
	aScanner addUnsupportedFeature: feature subject: anObject
]

{ #category : 'initialization' }
GtPdfiUnsupportedEncodingStream >> setFeature: aFeatureString [
	self setReason: 'unsupported ' , aFeatureString.
	feature := aFeatureString
]
