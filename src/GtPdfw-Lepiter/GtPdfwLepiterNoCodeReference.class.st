"
I am the code reference of an annotation that does not link to the code appendix: a run stays as it is, and nothing is linked.
"
Class {
	#name : 'GtPdfwLepiterNoCodeReference',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterNoCodeReference >> ifLinked: aBlock [
	
]

{ #category : 'building' }
GtPdfwLepiterNoCodeReference >> linkRun: aRun in: aLepiterBuild [
	^aRun
]

{ #category : 'printing' }
GtPdfwLepiterNoCodeReference >> printOn: aStream [
	aStream nextPutAll: 'no code reference'
]
