"
I am the kind of a list: I answer the marker of an item.
"
Class {
	#name : 'GtPdfwListKind',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwListKind >> description [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwListKind >> markerAt: anIndex style: aStyle [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwListKind >> printOn: aStream [
	aStream nextPutAll: self description
]
