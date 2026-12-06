"
I am the problem of a picture that is neither PNG nor JPEG.
"
Class {
	#name : 'GtPdfwUnsupportedImageFormat',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwUnsupportedImageFormat >> statement [
	^'The picture ' , subject
		, ' is neither PNG nor JPEG; a placeholder stands for it'
]

{ #category : 'copying' }
GtPdfwUnsupportedImageFormat >> withFigureSubject: aSnippetUidString originSummary: anOriginSummary [
	"WRITER.md §W12: the subject stays the file name"
	^self withSubject: subject originSummary: anOriginSummary
]
