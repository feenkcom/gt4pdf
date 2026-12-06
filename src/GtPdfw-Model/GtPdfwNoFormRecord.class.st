"
I am the form record of a command that wrote no form.
"
Class {
	#name : 'GtPdfwNoFormRecord',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'recording' }
GtPdfwNoFormRecord >> addTo: aCollection [
	
]

{ #category : 'printing' }
GtPdfwNoFormRecord >> printOn: aStream [
	aStream nextPutAll: 'no form record'
]
