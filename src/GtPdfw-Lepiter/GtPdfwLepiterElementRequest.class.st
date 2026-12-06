"
I request the figures of an element snippet: one, or one per slide of a slideshow.
"
Class {
	#name : 'GtPdfwLepiterElementRequest',
	#superclass : 'GtPdfwLepiterFigureRequest',
	#instVars : [
		'kindName',
		'height'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterElementRequest class >> build: aLepiterBuild snippet: aLeSnippet kindName: aString height: aNumber [
	^(self new)
		setBuild: aLepiterBuild snippet: aLeSnippet;
		setKindName: aString height: aNumber;
		yourself
]

{ #category : 'building' }
GtPdfwLepiterElementRequest >> captionedFigures [
	"WRITER.md §W11.7: the element of the snippet element, as Lepiter's export builds it"
	^self captionedFiguresOf: (LeExportUtility newSnippetElementFor: snippet)
				snippetElement
]

{ #category : 'building' }
GtPdfwLepiterElementRequest >> captionedFiguresOf: aSnippetElement [
	"WRITER.md §W11.4: a slideshow gives one figure per slide"
	| display |
	aSnippetElement exception isNil
		ifFalse: 
			[^{(GtPdfwFigurePlaceholder reason: aSnippetElement exception description) -> ''}].
	display := aSnippetElement displayElement.
	^(display isKindOf: GtPresenterSlideShowElement)
		ifTrue: [self captionedSlidesOf: display]
		ifFalse: 
			[
			{(self
				figureOfElement: display
				height: height
				identity: self cacheKey) -> ''}]
]

{ #category : 'building' }
GtPdfwLepiterElementRequest >> captionedSlidesOf: aSlideShowElement [
	"WRITER.md §W11.4: captioned Slide k of n; a slideshow without slides is one figure of its element"
	| slides key |
	slides := aSlideShowElement slideShowViewModel slideShow slides slides.
	key := self cacheKey.
	slides isEmpty
		ifTrue: 
			[^
			{(self figureOfElement: aSlideShowElement height: height identity: key)
				-> ''}].
	^slides asArray withIndexCollect: 
			[:each :index |
			(self
				figureOfElement: each asElement
				height: height
				identity: (MD5 hashMessage: key , index printString asByteArray))
					-> ('Slide ' , index printString , ' of ' , slides size printString)]
]

{ #category : 'caching' }
GtPdfwLepiterElementRequest >> code [
	^snippet code
]

{ #category : 'accessing' }
GtPdfwLepiterElementRequest >> kindName [
	^kindName
]

{ #category : 'initialization' }
GtPdfwLepiterElementRequest >> setKindName: aString height: aNumber [
	kindName := aString.
	height := aNumber
]

{ #category : 'caching' }
GtPdfwLepiterElementRequest >> settings [
	^'height ' , height printString
]
