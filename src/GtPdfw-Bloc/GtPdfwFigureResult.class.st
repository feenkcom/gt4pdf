"
I am what building a figure answers (WRITER.md §W11.7): a GtPdfwFigure drawn from an element or read from a picture, or a GtPdfwFailedFigure when no figure could be made. Both give the blocks of the flow and their problems, and say whether they may be cached.
"
Class {
	#name : 'GtPdfwFigureResult',
	#superclass : 'Object',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'counting' }
GtPdfwFigureResult >> addTo: aFigureCounts [
	"WRITER.md §W11.9: counted as raster, vector or failed"
	self subclassResponsibility
]

{ #category : 'flow' }
GtPdfwFigureResult >> blocksWithCaption: aCollectionOfRuns style: aStyle [
	"The blocks of the flow that show this result with its caption"
	self subclassResponsibility
]

{ #category : 'testing' }
GtPdfwFigureResult >> isCacheable [
	"WRITER.md §W11.7: failed and timed-out figures are not cached"
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwFigureResult >> problems [
	self subclassResponsibility
]

{ #category : 'copying' }
GtPdfwFigureResult >> withCommandOrigin: anOrigin [
	self subclassResponsibility
]

{ #category : 'copying' }
GtPdfwFigureResult >> withProblems: aCollection [
	"A copy with aCollection added to its problems"
	self subclassResponsibility
]
