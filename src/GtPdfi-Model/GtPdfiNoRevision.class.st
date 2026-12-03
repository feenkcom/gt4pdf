"
I am the revision of what belongs to no revision: segments after the last %%EOF, and objects read from a dump or missing from the file. I keep no segments, have index 0 and label none.
"
Class {
	#name : 'GtPdfiNoRevision',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'building' }
GtPdfiNoRevision >> addSegment: aSegment [
	^aSegment
]

{ #category : 'accessing' }
GtPdfiNoRevision >> index [
	^0
]

{ #category : 'building' }
GtPdfiNoRevision >> isRevision [
	^false
]

{ #category : 'printing' }
GtPdfiNoRevision >> label [
	^'none'
]

{ #category : 'printing' }
GtPdfiNoRevision >> printOn: aStream [
	aStream nextPutAll: 'no revision'
]

{ #category : 'accessing' }
GtPdfiNoRevision >> segments [
	^#()
]
