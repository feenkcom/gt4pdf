"
I stand for the decoded data of a stream left undecoded because its encoding is not supported: a filter that is not a standard filter (such as /Crypt), a filter after an image filter, or a /Predictor value that PDF does not define. During a scan I report the feature as a GtPdfiUnsupportedFeatureFinding.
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
