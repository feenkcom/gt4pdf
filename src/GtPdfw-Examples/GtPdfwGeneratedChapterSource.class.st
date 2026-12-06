"
I generate chapters on demand, each about two pages long, and keep a weak reference to every chapter I built, so examples can check that finished chapters are not kept.
"
Class {
	#name : 'GtPdfwGeneratedChapterSource',
	#superclass : 'GtPdfwChapterSource',
	#instVars : [
		'chapterCount',
		'style',
		'built'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'instance creation' }
GtPdfwGeneratedChapterSource class >> chapters: anInteger [
	^self new setChapterCount: anInteger style: GtPdfwStyle default
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> addParagraphs: anInterval of: anIndex to: aFlowBuilder [
	anInterval do: 
			[:each |
			aFlowBuilder paragraph: 
					[:paragraph |
					paragraph
						text: 'Paragraph ' , each printString , ' of chapter '
								, anIndex printString , ' is one short line.']]
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> aliveChaptersBefore: anIndex [
	"The chapters built before the one at anIndex that are still referenced"
	^((built first: anIndex - 1) select: [:each | each first notNil]) size
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> builtCount [
	^built size
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> chapterAt: anIndex [
	"About two A4 pages: three headings (levels 2, 3, 4) and 40 one-line paragraphs; every chapter uses every digit in each face, so later chapters add no font codes"
	| builder chapter |
	builder := GtPdfwFlowBuilder style: style chapterSource: self.
	builder heading: 'Section ' , anIndex printString , '.1' level: 2.
	self
		addParagraphs: (1 to: 14)
		of: anIndex
		to: builder.
	builder heading: 'Section ' , anIndex printString , '.1.1' level: 3.
	self
		addParagraphs: (15 to: 28)
		of: anIndex
		to: builder.
	builder heading: 'Detail 0123456789 of chapter ' , anIndex printString
		level: 4.
	self
		addParagraphs: (29 to: 40)
		of: anIndex
		to: builder.
	chapter := GtPdfwChapter
				title: (self titleAt: anIndex)
				level: 1
				destinationName: (self destinationNameAt: anIndex)
				blocks: builder blocks.
	built add: (WeakArray with: chapter).
	^chapter
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> headingsPerChapter [
	^3
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> outlineHeadingsPerChapter [
	"Headings of levels 2 and 3"
	^2
]

{ #category : 'initialization' }
GtPdfwGeneratedChapterSource >> setChapterCount: anInteger style: aStyle [
	chapterCount := anInteger.
	style := aStyle.
	built := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> size [
	^chapterCount
]

{ #category : 'accessing' }
GtPdfwGeneratedChapterSource >> titleAt: anIndex [
	^'Chapter ' , anIndex printString
]
