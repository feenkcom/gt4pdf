"
I am the owner of a rendered unit that no content operation owns, answered by GtPdfiAttribution, GtPdfiRendering, GtPdfiNoRendering and GtPdfiNoSourceRendering. I only print myself, as unattributed.
"
Class {
	#name : 'GtPdfiNoOwner',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoOwner >> printOn: aStream [
	aStream nextPutAll: 'no owner (unattributed)'
]
