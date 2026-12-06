"
I am where an export wrote its PDF.
"
Class {
	#name : 'GtPdfwLepiterOutput',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwLepiterOutput >> bytes [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterOutput >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLepiterOutput >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'accessing' }
GtPdfwLepiterOutput >> size [
	self subclassResponsibility
]
