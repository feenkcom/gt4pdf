"
I am a heading of level 2 to 6 (level 1 is a chapter title, made by the layout). A heading has a destination and, at levels 2 and 3, an outline item; it stays with what follows.
"
Class {
	#name : 'GtPdfwHeadingBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'level',
		'runs'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwHeadingBlock class >> level: anInteger runs: aCollection [
	^self new setLevel: anInteger runs: aCollection asArray
]

{ #category : 'layout' }
GtPdfwHeadingBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addHeading: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwHeadingBlock >> kindName [
	^'heading'
]

{ #category : 'accessing' }
GtPdfwHeadingBlock >> level [
	^level
]

{ #category : 'accessing' }
GtPdfwHeadingBlock >> runs [
	^runs
]

{ #category : 'initialization' }
GtPdfwHeadingBlock >> setLevel: anInteger runs: anArray [
	level := anInteger.
	runs := anArray
]

{ #category : 'accessing' }
GtPdfwHeadingBlock >> summaryText [
	^'level ' , level printString , ' '
		, (GtPdfwDescriptionText quoted: (self shortened: self text))
]

{ #category : 'accessing' }
GtPdfwHeadingBlock >> text [
	^self textOfRuns: runs
]
