"
I am the noise rule that hides differences of the trailer /ID, at the path trailer/ID of the object diff. I am one of the default noise rules.
"
Class {
	#name : 'GtPdfiTrailerIdNoiseRule',
	#superclass : 'GtPdfiNoiseRule',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'testing' }
GtPdfiTrailerIdNoiseRule >> coversPath: aPath in: anObjectDiff [
	^aPath = 'trailer/ID'
]

{ #category : 'accessing' }
GtPdfiTrailerIdNoiseRule >> description [
	^'the trailer /ID'
]
