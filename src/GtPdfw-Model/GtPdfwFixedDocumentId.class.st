"
I write the bytes I was given as /ID, twice.
"
Class {
	#name : 'GtPdfwFixedDocumentId',
	#superclass : 'GtPdfwDocumentIdRule',
	#instVars : [
		'bytes'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFixedDocumentId class >> bytes: aByteArray [
	aByteArray isEmpty
		ifTrue: [GtPdfwWriterError signal: 'A document /ID needs at least one byte'].
	^self new setBytes: aByteArray asByteArray copy
]

{ #category : 'writing' }
GtPdfwFixedDocumentId >> addTo: aTrailer contentId: aByteArray [
	self addId: bytes to: aTrailer
]

{ #category : 'accessing' }
GtPdfwFixedDocumentId >> bytes [
	^bytes
]

{ #category : 'printing' }
GtPdfwFixedDocumentId >> printOn: aStream [
	aStream
		nextPutAll: 'fixed ';
		nextPutAll: bytes hex asUppercase
]

{ #category : 'private' }
GtPdfwFixedDocumentId >> setBytes: aByteArray [
	bytes := aByteArray
]

{ #category : 'testing' }
GtPdfwFixedDocumentId >> writesId [
	^true
]
