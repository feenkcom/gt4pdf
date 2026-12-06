"
I am the absence of a code appendix: annotation runs link nowhere.
"
Class {
	#name : 'GtPdfwLepiterNoAppendix',
	#superclass : 'GtPdfwLepiterAppendix',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterNoAppendix >> chapterWith: aHighlighter [
	GtPdfwWriterError signal: 'This export has no code appendix'
]

{ #category : 'accessing' }
GtPdfwLepiterNoAppendix >> entries [
	^#()
]

{ #category : 'linking' }
GtPdfwLepiterNoAppendix >> linkRun: aRun to: aCodeReference in: aBuild [
	^aRun
]

{ #category : 'accessing' }
GtPdfwLepiterNoAppendix >> references [
	^#()
]
