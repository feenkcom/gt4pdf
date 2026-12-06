"
I tell which PDF pages one Lepiter page fills in an export.
"
Class {
	#name : 'GtPdfwLepiterChapterPages',
	#superclass : 'Object',
	#instVars : [
		'page',
		'title',
		'level',
		'firstPage',
		'lastPage'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterChapterPages class >> page: aLePage title: aString level: anInteger firstPage: aFirstIndex lastPage: aLastIndex [
	^self new
		setPage: aLePage
		title: aString
		level: anInteger
		firstPage: aFirstIndex
		lastPage: aLastIndex
]

{ #category : 'accessing' }
GtPdfwLepiterChapterPages >> firstPage [
	^firstPage
]

{ #category : 'accessing' }
GtPdfwLepiterChapterPages >> lastPage [
	^lastPage
]

{ #category : 'accessing' }
GtPdfwLepiterChapterPages >> level [
	^level
]

{ #category : 'accessing' }
GtPdfwLepiterChapterPages >> page [
	^page
]

{ #category : 'accessing' }
GtPdfwLepiterChapterPages >> pageCount [
	^lastPage - firstPage + 1
]

{ #category : 'printing' }
GtPdfwLepiterChapterPages >> printOn: aStream [
	aStream
		nextPutAll: (GtPdfwDescriptionText quoted: title);
		nextPutAll: ' pages ';
		print: firstPage;
		nextPutAll: '-';
		print: lastPage
]

{ #category : 'initialization' }
GtPdfwLepiterChapterPages >> setPage: aLePage title: aString level: anInteger firstPage: aFirstIndex lastPage: aLastIndex [
	page := aLePage.
	title := aString.
	level := anInteger.
	firstPage := aFirstIndex.
	lastPage := aLastIndex
]

{ #category : 'accessing' }
GtPdfwLepiterChapterPages >> title [
	^title
]
