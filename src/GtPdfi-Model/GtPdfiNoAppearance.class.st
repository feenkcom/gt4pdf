"
I am the absent appearance stream of an annotation, answered when neither /AP /N nor the entry of /N selected by /AS is a stream, and when a dump gives no appearance object number. I am not present, give no appearance contents, my /BBox is a GtPdfiNoRect and my object is a GtPdfiMissingObject.
"
Class {
	#name : 'GtPdfiNoAppearance',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'content' }
GtPdfiNoAppearance >> appearanceContentsFor: anAnnotation [
	^#()
]

{ #category : 'accessing' }
GtPdfiNoAppearance >> bbox [
	^GtPdfiNoRect new
]

{ #category : 'views' }
GtPdfiNoAppearance >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'The annotation has no appearance stream: the backend synthesizes an appearance or renders nothing.'
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Why does this annotation have no appearance?';
		yourself
]

{ #category : 'testing' }
GtPdfiNoAppearance >> isPresent [
	^false
]

{ #category : 'accessing' }
GtPdfiNoAppearance >> object [
	^GtPdfiMissingObject number: 0
]

{ #category : 'printing' }
GtPdfiNoAppearance >> printOn: aStream [
	aStream
		nextPutAll: 'no appearance (the backend synthesizes one or renders nothing)'
]
