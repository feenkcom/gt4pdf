"
I am a paragraph of inline runs, broken into lines by the rules of WRITER.md §W8.3.
"
Class {
	#name : 'GtPdfwParagraphBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'runs'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwParagraphBlock class >> runs: aCollection [
	^self new setRuns: aCollection asArray
]

{ #category : 'layout' }
GtPdfwParagraphBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addParagraph: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwParagraphBlock >> kindName [
	^'paragraph'
]

{ #category : 'layout' }
GtPdfwParagraphBlock >> linesAt: aWidth [
	"WRITER.md §W8.3: the lines of this paragraph at an available width"
	^(GtPdfwLineBreaker runs: runs tabWidth: 1) linesAt: aWidth
]

{ #category : 'accessing' }
GtPdfwParagraphBlock >> runs [
	^runs
]

{ #category : 'initialization' }
GtPdfwParagraphBlock >> setRuns: anArray [
	runs := anArray
]

{ #category : 'accessing' }
GtPdfwParagraphBlock >> summaryText [
	^GtPdfwDescriptionText quoted: (self shortened: self text)
]

{ #category : 'accessing' }
GtPdfwParagraphBlock >> text [
	^self textOfRuns: runs
]
