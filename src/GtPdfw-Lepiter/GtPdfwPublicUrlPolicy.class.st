"
I decide whether links to pages that are not exported point to a public web site.
"
Class {
	#name : 'GtPdfwPublicUrlPolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwPublicUrlPolicy >> description [
	self subclassResponsibility
]

{ #category : 'linking' }
GtPdfwPublicUrlPolicy >> linkRunTo: aFileName label: aString style: anInlineStyle ifNone: aBlock [
	"WRITER.md §W11.5: the run of a link to a page that is not exported"
	self subclassResponsibility
]

{ #category : 'linking' }
GtPdfwPublicUrlPolicy >> linksToDatabases: aCollectionOfDatabases [
	"The page links LeExportPageLinksBuilder gives the pages of these databases"
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwPublicUrlPolicy >> printOn: aStream [
	aStream nextPutAll: self description
]
