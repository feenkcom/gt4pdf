"
I am an annotation visitor of the export that every annotation of a text reaches (WRITER.md §W11.4): the annotations of other grammars, which TLeAnnotationParseNodeVisitor does not visit (pragma, file reference, word) or does not know (symbol, object reference, picture), and error nodes end in visitAnnotation:, which my subclasses define.
"
Class {
	#name : 'GtPdfwLepiterAnnotationNodeVisitor',
	#superclass : 'Object',
	#traits : 'TLeAnnotationParseNodeVisitor',
	#classTraits : 'TLeAnnotationParseNodeVisitor classTrait',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitAnnotation: anAnnotationNode [
	self subclassResponsibility
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitFileReferenceAnnotation: anAnnotationNode [
	^self visitAnnotation: anAnnotationNode
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitObjectReferenceAnnotation: anAnnotationNode [
	^self visitAnnotation: anAnnotationNode
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitPictureAnnotation: anAnnotationNode [
	^self visitAnnotation: anAnnotationNode
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitPragmaAnnotation: anAnnotationNode [
	^self visitAnnotation: anAnnotationNode
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitSmaCCParseNode: aNode [
	"Error nodes and nodes of grammars the trait does not know"
	^self visitAnnotation: aNode
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitSymbolAnnotation: anAnnotationNode [
	^self visitAnnotation: anAnnotationNode
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationNodeVisitor >> visitWordAnnotation: anAnnotationNode [
	^self visitAnnotation: anAnnotationNode
]
