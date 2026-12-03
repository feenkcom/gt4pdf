"
I am the absent %%EOF marker of a revision that has no EOF segment. My range is a GtPdfiNoRange.
"
Class {
	#name : 'GtPdfiNoEof',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoEof >> printOn: aStream [
	aStream nextPutAll: 'no %%EOF'
]

{ #category : 'accessing' }
GtPdfiNoEof >> range [
	^GtPdfiNoRange new
]
