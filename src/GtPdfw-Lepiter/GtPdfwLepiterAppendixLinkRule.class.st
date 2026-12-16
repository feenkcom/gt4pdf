"
I decide which annotation links to the code appendix and answer the code reference it links to (WRITER.md §W11.4, §W11.6): a class annotation of a class that exists, a method annotation of a method that exists, and an example annotation without label and preview of a method that exists; every other annotation answers a GtPdfwLepiterNoCodeReference. The annotation visitor links what I answer and the code reference scan asks me before anything is built, so the export has an appendix exactly when a run links to it.
"
Class {
	#name : 'GtPdfwLepiterAppendixLinkRule',
	#superclass : 'GtPdfwLepiterAnnotationNodeVisitor',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'private' }
GtPdfwLepiterAppendixLinkRule >> methodReferenceOf: anAnnotationNode [
	| nameNode |
	nameNode := anAnnotationNode nameNode.
	nameNode isNil ifTrue: [^GtPdfwLepiterNoCodeReference new].
	^GtPdfwLepiterMethodReference
		methodOf: nameNode
		ifFound: 
			[:method |
			GtPdfwLepiterMethodReference method: method
				name: (GtPdfwLepiterMethodReference nameOf: nameNode)]
		ifNone: [GtPdfwLepiterNoCodeReference new]
]

{ #category : 'printing' }
GtPdfwLepiterAppendixLinkRule >> printOn: aStream [
	aStream nextPutAll: 'appendix link rule'
]

{ #category : 'querying' }
GtPdfwLepiterAppendixLinkRule >> referenceOf: anAnnotationNode [
	^anAnnotationNode acceptVisitor: self
]

{ #category : 'visiting' }
GtPdfwLepiterAppendixLinkRule >> visitAnnotation: anAnnotationNode [
	^GtPdfwLepiterNoCodeReference new
]

{ #category : 'visiting' }
GtPdfwLepiterAppendixLinkRule >> visitClassAnnotation: anAnnotationNode [
	^anAnnotationNode imageObject isNil
		ifTrue: [GtPdfwLepiterNoCodeReference new]
		ifFalse: 
			[GtPdfwLepiterClassReference referencedClass: anAnnotationNode imageObject]
]

{ #category : 'visiting' }
GtPdfwLepiterAppendixLinkRule >> visitExampleAnnotation: anAnnotationNode [
	"WRITER.md §W11.4: an example annotation with a label shows the example's value, one with a preview its figure; only the plain one links"
	^(anAnnotationNode hasLabel or: [anAnnotationNode previewExpanded])
		ifTrue: [GtPdfwLepiterNoCodeReference new]
		ifFalse: [self methodReferenceOf: anAnnotationNode]
]

{ #category : 'visiting' }
GtPdfwLepiterAppendixLinkRule >> visitMethodAnnotation: anAnnotationNode [
	^self methodReferenceOf: anAnnotationNode
]
