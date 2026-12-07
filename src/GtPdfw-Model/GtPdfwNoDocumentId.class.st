"
I write no /ID.
"
Class {
	#name : 'GtPdfwNoDocumentId',
	#superclass : 'GtPdfwDocumentIdRule',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwNoDocumentId >> addTo: aTrailer contentId: aByteArray [
	
]

{ #category : 'printing' }
GtPdfwNoDocumentId >> printOn: aStream [
	aStream nextPutAll: 'none'
]

{ #category : 'testing' }
GtPdfwNoDocumentId >> writesId [
	^false
]
