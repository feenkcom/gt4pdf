"
I am the absence of a public base URL: links to pages that are not exported show their label in gray.
"
Class {
	#name : 'GtPdfwNoPublicUrl',
	#superclass : 'GtPdfwPublicUrlPolicy',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwNoPublicUrl >> description [
	^'no public URL'
]

{ #category : 'linking' }
GtPdfwNoPublicUrl >> linkRunTo: aFileName label: aString style: anInlineStyle [
	"Without a public URL no page is linked by its file name: linksToDatabases: answers none"
	self shouldNotImplement
]

{ #category : 'linking' }
GtPdfwNoPublicUrl >> linksToDatabases: aCollectionOfDatabases [
	^#()
]
