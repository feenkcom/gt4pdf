"
I am an info finding that the inspector does not handle a feature, such as encryption, an unsupported stream encoding, a Type0 font feature or form XObjects nested too deeply. My description names the feature; the scanner adds at most one finding per feature.
"
Class {
	#name : 'GtPdfiUnsupportedFeatureFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'testing' }
GtPdfiUnsupportedFeatureFinding >> isUnsupportedFeature: aString [
	^description = aString
]

{ #category : 'accessing' }
GtPdfiUnsupportedFeatureFinding >> severity [
	^GtPdfiInfo new
]
