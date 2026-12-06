"
I am the value of a tracked graphics-state parameter that is not known, as at the start of a form; I equal nothing, so the first value is always written.
"
Class {
	#name : 'GtPdfwUnknownValue',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwUnknownValue >> printOn: aStream [
	aStream nextPutAll: 'unknown'
]
