"
I am the problem of a figure that failed; I keep the reason.
"
Class {
	#name : 'GtPdfwFigureFailed',
	#superclass : 'GtPdfwProblem',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwFigureFailed class >> ofElementReason: aString [
	^self
		subject: 'an element'
		reason: aString
		originSummary: GtPdfwNoOrigin new summary
]

{ #category : 'instance creation' }
GtPdfwFigureFailed class >> subject: anObject reason: aString originSummary: anOriginSummary [
	^(self subject: anObject originSummary: anOriginSummary)
		setReason: aString
]

{ #category : 'testing' }
GtPdfwFigureFailed >> allowsFigureCaching [
	"WRITER.md §W11.7: failed figures are not cached"
	^false
]

{ #category : 'testing' }
GtPdfwFigureFailed >> identifyingKey [
	"Another failure of the same snippet, for another reason, is another problem"
	^super identifyingKey , {reason}
]

{ #category : 'accessing' }
GtPdfwFigureFailed >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfwFigureFailed >> setReason: aString [
	reason := aString
]

{ #category : 'accessing' }
GtPdfwFigureFailed >> statement [
	^'The figure of ' , subject , ' failed: ' , reason
]
