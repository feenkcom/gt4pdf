"
I am the content source of a GtPdfiContentTokenizer that tokenizes without one. I accept syntax findings and keep none of them.
"
Class {
	#name : 'GtPdfiNoContentSource',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'adding' }
GtPdfiNoContentSource >> addFinding: aFinding [
	^aFinding
]

{ #category : 'printing' }
GtPdfiNoContentSource >> printOn: aStream [
	aStream nextPutAll: 'no content source'
]
