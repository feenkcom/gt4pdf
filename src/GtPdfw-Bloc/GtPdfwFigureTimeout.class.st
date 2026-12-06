"
I am the problem of an element that did not settle in time; its figure is drawn as it was.
"
Class {
	#name : 'GtPdfwFigureTimeout',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwFigureTimeout class >> ofElement [
	^self subject: 'an element' originSummary: GtPdfwNoOrigin new summary
]

{ #category : 'testing' }
GtPdfwFigureTimeout >> allowsFigureCaching [
	"WRITER.md §W11.7: timed-out figures are not cached"
	^false
]

{ #category : 'accessing' }
GtPdfwFigureTimeout >> statement [
	^'The figure of ' , subject
		, ' did not settle within 60 seconds and is used as it was drawn'
]
