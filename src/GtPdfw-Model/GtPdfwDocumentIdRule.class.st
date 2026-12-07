"
I am the abstract rule of a write mode for the /ID of the trailer (WRITER.md §W4.3).
"
Class {
	#name : 'GtPdfwDocumentIdRule',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'private' }
GtPdfwDocumentIdRule >> addId: aByteArray to: aTrailer [
	| id |
	id := GtPdfwHexString bytes: aByteArray.
	aTrailer at: 'ID' put: (GtPdfwArray withAll: 
					{id.
					id})
]

{ #category : 'writing' }
GtPdfwDocumentIdRule >> addTo: aTrailer contentId: aByteArray [
	self subclassResponsibility
]

{ #category : 'testing' }
GtPdfwDocumentIdRule >> writesId [
	self subclassResponsibility
]
