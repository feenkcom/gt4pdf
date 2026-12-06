"
I am a page source for the examples: it answers the commands of each page only when asked.
"
Class {
	#name : 'GtPdfwExamplesPageSource',
	#superclass : 'GtPdfwPageSource',
	#instVars : [
		'pageTotal',
		'askedPages'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'instance creation' }
GtPdfwExamplesPageSource class >> pages: anInteger [
	^self new setPageTotal: anInteger
]

{ #category : 'accessing' }
GtPdfwExamplesPageSource >> askedPages [
	^askedPages asArray
]

{ #category : 'accessing' }
GtPdfwExamplesPageSource >> commandsOfPage: anInteger [
	askedPages add: anInteger.
	^
	{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
	GtPdfwFillCommand
		path: (GtPdfwPath rectangle: (72 @ 700 extent: (100 * anInteger) @ 50))
		color: (Color gray: anInteger / 10)
		rule: GtPdfwNonZeroRule new.
	GtPdfwDestinationCommand name: 'page-' , anInteger printString top: 800.
	GtPdfwEndPageCommand new}
]

{ #category : 'initialization' }
GtPdfwExamplesPageSource >> setPageTotal: anInteger [
	pageTotal := anInteger.
	askedPages := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwExamplesPageSource >> size [
	^pageTotal
]
