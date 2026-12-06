"
I hold the chapters made with chapter:do:, built at once.
"
Class {
	#name : 'GtPdfwListChapterSource',
	#superclass : 'GtPdfwChapterSource',
	#instVars : [
		'chapters'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'building' }
GtPdfwListChapterSource >> addChapterTitled: aString style: aStyle do: aBlock [
	"WRITER.md §W8.2: the block is evaluated at once"
	| builder |
	builder := GtPdfwFlowBuilder style: aStyle chapterSource: self.
	aBlock value: builder.
	chapters add: (GtPdfwChapter
				title: aString
				level: 1
				destinationName: (self destinationNameAt: chapters size + 1)
				blocks: builder blocks)
]

{ #category : 'accessing' }
GtPdfwListChapterSource >> chapterAt: anIndex [
	"These chapters were built when chapter:do: evaluated their blocks"
	^chapters at: anIndex
]

{ #category : 'initialization' }
GtPdfwListChapterSource >> initialize [
	super initialize.
	chapters := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwListChapterSource >> levelAt: anIndex [
	^(chapters at: anIndex) level
]

{ #category : 'accessing' }
GtPdfwListChapterSource >> size [
	^chapters size
]

{ #category : 'accessing' }
GtPdfwListChapterSource >> titleAt: anIndex [
	^(chapters at: anIndex) title
]
