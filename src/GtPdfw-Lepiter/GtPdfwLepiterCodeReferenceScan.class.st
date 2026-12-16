"
I walk the text and block-quote snippets of the pages of a Lepiter export before anything is built, and tell whether an annotation names a class or method that exists, so that the export knows whether its code appendix has an entry (WRITER.md §W11.6).
"
Class {
	#name : 'GtPdfwLepiterCodeReferenceScan',
	#superclass : 'GtPdfwLepiterModelVisitor',
	#instVars : [
		'pages',
		'annotationScan'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterCodeReferenceScan class >> pages: aCollectionOfLePages [
	^self new setPages: aCollectionOfLePages
]

{ #category : 'accessing' }
GtPdfwLepiterCodeReferenceScan >> namesExistingCode [
	"WRITER.md §W11.6: whether an annotation of the pages names a class or method that exists, so that the appendix has an entry"
	pages do: [:each | each acceptVisitor: self].
	^annotationScan namesExistingCode
]

{ #category : 'initialization' }
GtPdfwLepiterCodeReferenceScan >> setPages: aCollectionOfLePages [
	pages := aCollectionOfLePages.
	annotationScan := GtPdfwLepiterCodeAnnotationScan new
]

{ #category : 'visiting' }
GtPdfwLepiterCodeReferenceScan >> visitBlockQuoteSnippet: aLeSnippet [
	annotationScan acceptNode: (GtPdfwLepiterTextVisitor astOf: aLeSnippet).
	^self visitSnippet: aLeSnippet
]

{ #category : 'visiting' }
GtPdfwLepiterCodeReferenceScan >> visitTextSnippet: aLeTextSnippet [
	annotationScan
		acceptNode: (GtPdfwLepiterTextVisitor astOf: aLeTextSnippet).
	^self visitSnippet: aLeTextSnippet
]
