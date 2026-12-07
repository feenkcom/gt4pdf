"
I write as /ID the MD5 of the per-object MD5s, twice, so the identifier changes only when the content does. I am the default.
"
Class {
	#name : 'GtPdfwContentDocumentId',
	#superclass : 'GtPdfwDocumentIdRule',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwContentDocumentId >> addTo: aTrailer contentId: aByteArray [
	"WRITER.md §W4.3: the MD5 of the per-object MD5s, twice"
	self addId: aByteArray to: aTrailer
]

{ #category : 'printing' }
GtPdfwContentDocumentId >> printOn: aStream [
	aStream nextPutAll: 'MD5 of the content'
]

{ #category : 'testing' }
GtPdfwContentDocumentId >> writesId [
	^true
]
