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

{ #category : 'testing' }
GtPdfwNoPublicUrl >> isEmpty [
	"publicBaseUrl: takes this or a URL string; this stands for no URL, like an empty string"
	^true
]

{ #category : 'linking' }
GtPdfwNoPublicUrl >> linkRunTo: aFileName label: aString style: anInlineStyle ifNone: aBlock [
	^aBlock value
]

{ #category : 'linking' }
GtPdfwNoPublicUrl >> linksToDatabases: aCollectionOfDatabases [
	^#()
]
