"
I give one chapter of another chapter source, keeping its title, level and destination name, for GtPdfwFlowDocument>>chapterAt:.
"
Class {
	#name : 'GtPdfwSingleChapterSource',
	#superclass : 'GtPdfwChapterSource',
	#instVars : [
		'source',
		'index'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwSingleChapterSource class >> source: aChapterSource index: anIndex [
	^self new setSource: aChapterSource index: anIndex
]

{ #category : 'accessing' }
GtPdfwSingleChapterSource >> chapterAt: anIndex [
	^source chapterAt: index
]

{ #category : 'accessing' }
GtPdfwSingleChapterSource >> destinationNameAt: anIndex [
	"The chapter keeps its destination in the whole document, so links to other chapters stay undefined"
	^source destinationNameAt: index
]

{ #category : 'accessing' }
GtPdfwSingleChapterSource >> levelAt: anIndex [
	^source levelAt: index
]

{ #category : 'accessing' }
GtPdfwSingleChapterSource >> newRun [
	^GtPdfwSingleChapterSource source: source newRun index: index
]

{ #category : 'accessing' }
GtPdfwSingleChapterSource >> problems [
	^source problems
]

{ #category : 'initialization' }
GtPdfwSingleChapterSource >> setSource: aChapterSource index: anIndex [
	source := aChapterSource.
	index := anIndex
]

{ #category : 'accessing' }
GtPdfwSingleChapterSource >> size [
	^1
]

{ #category : 'accessing' }
GtPdfwSingleChapterSource >> titleAt: anIndex [
	^source titleAt: index
]
