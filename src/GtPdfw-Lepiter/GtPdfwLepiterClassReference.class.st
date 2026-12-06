"
I am a class of the code appendix: its definition and its comment.
"
Class {
	#name : 'GtPdfwLepiterClassReference',
	#superclass : 'GtPdfwLepiterCodeReference',
	#instVars : [
		'referencedClass'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterClassReference class >> referencedClass: aClass [
	^self new setReferencedClass: aClass
]

{ #category : 'building' }
GtPdfwLepiterClassReference >> codeBlocksWith: aHighlighter [
	"WRITER.md §W11.6: its definitionString, then its comment as a paragraph"
	| comment |
	comment := referencedClass instanceSide comment ifNil: [''].
	^
	{GtPdfwCodeBlock
		lines: (aHighlighter snippetLines: referencedClass definitionString)}
			, (comment isEmpty
					ifTrue: [#()]
					ifFalse: 
						[
						{GtPdfwParagraphBlock
							runs: {GtPdfwTextRun string: comment style: aHighlighter style bodyStyle}}])
]

{ #category : 'accessing' }
GtPdfwLepiterClassReference >> referencedCode [
	^referencedClass
]

{ #category : 'initialization' }
GtPdfwLepiterClassReference >> setReferencedClass: aClass [
	referencedClass := aClass.
	name := aClass name
]
