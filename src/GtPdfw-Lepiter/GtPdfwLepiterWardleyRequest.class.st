"
I request the figure of a Wardley map snippet.
"
Class {
	#name : 'GtPdfwLepiterWardleyRequest',
	#superclass : 'GtPdfwLepiterElementRequest',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterWardleyRequest >> captionedFiguresOf: aSnippetElement [
	"WRITER.md §W11.4: a figure of the map's element"
	^
	{(self
		figureOfElement: aSnippetElement snippetContent
		height: height
		identity: self cacheKey) -> ''}
]

{ #category : 'caching' }
GtPdfwLepiterWardleyRequest >> code [
	^snippet contentAsString
]

{ #category : 'accessing' }
GtPdfwLepiterWardleyRequest >> kindName [
	^'Wardley map'
]
