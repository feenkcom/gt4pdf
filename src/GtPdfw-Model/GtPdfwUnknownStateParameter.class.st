"
I am the value of a tracked graphics-state parameter that is not known yet, as at the start of a form. No value that can be written equals me, so the first value is always written.
"
Class {
	#name : 'GtPdfwUnknownStateParameter',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwUnknownStateParameter >> description [
	^'unknown'
]

{ #category : 'printing' }
GtPdfwUnknownStateParameter >> printOn: aStream [
	aStream nextPutAll: 'unknown'
]
