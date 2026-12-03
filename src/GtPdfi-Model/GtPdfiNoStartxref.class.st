"
I am the absent startxref of a revision that has no startxref segment. My range is a GtPdfiNoRange.
"
Class {
	#name : 'GtPdfiNoStartxref',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoStartxref >> printOn: aStream [
	aStream nextPutAll: 'no startxref'
]

{ #category : 'accessing' }
GtPdfiNoStartxref >> range [
	^GtPdfiNoRange new
]
