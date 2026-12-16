"
I visit the texts of the snippets a GtPdfwLepiterCodeReferenceScan hands me, all its pages together, and note whether an annotation links to the code appendix, as GtPdfwLepiterAppendixLinkRule decides.
"
Class {
	#name : 'GtPdfwLepiterCodeAnnotationScan',
	#superclass : 'Object',
	#traits : 'TLeContentNodeVisitor',
	#classTraits : 'TLeContentNodeVisitor classTrait',
	#instVars : [
		'namesExistingCode'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'initialization' }
GtPdfwLepiterCodeAnnotationScan >> initialize [
	super initialize.
	namesExistingCode := false
]

{ #category : 'accessing' }
GtPdfwLepiterCodeAnnotationScan >> namesExistingCode [
	^namesExistingCode
]

{ #category : 'visiting' }
GtPdfwLepiterCodeAnnotationScan >> visitDocumenterAnnotation: aDocumenterAnnotationNode [
	(GtPdfwLepiterAppendixLinkRule new
		referenceOf: aDocumenterAnnotationNode annotation)
			ifLinked: [:aCodeReference | namesExistingCode := true]
]
