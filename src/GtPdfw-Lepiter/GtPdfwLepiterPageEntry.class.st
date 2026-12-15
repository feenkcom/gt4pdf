"
I am the chapter of one Lepiter page at a level of the table of contents.
"
Class {
	#name : 'GtPdfwLepiterPageEntry',
	#superclass : 'GtPdfwLepiterChapterEntry',
	#instVars : [
		'page',
		'level'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterPageEntry class >> page: aLePage level: anInteger [
	^self new setPage: aLePage level: anInteger
]

{ #category : 'building' }
GtPdfwLepiterPageEntry >> chapterIn: aLepiterChapterRun [
	^aLepiterChapterRun chapterOfPage: page level: level
]

{ #category : 'accessing' }
GtPdfwLepiterPageEntry >> destinationName [
	"WRITER.md §W11.2"
	^'page-' , page uid asString
]

{ #category : 'accessing' }
GtPdfwLepiterPageEntry >> level [
	^level
]

{ #category : 'accessing' }
GtPdfwLepiterPageEntry >> page [
	^page
]

{ #category : 'initialization' }
GtPdfwLepiterPageEntry >> setPage: aLePage level: anInteger [
	page := aLePage.
	level := anInteger
]

{ #category : 'accessing' }
GtPdfwLepiterPageEntry >> title [
	^page title
]
