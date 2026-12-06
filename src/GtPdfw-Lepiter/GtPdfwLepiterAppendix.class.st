"
I collect the classes and methods an export's annotations name, for the Code references chapter.
"
Class {
	#name : 'GtPdfwLepiterAppendix',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterAppendix >> chapterWith: aHighlighter [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterAppendix >> entries [
	"The chapter entries the appendix adds after the pages"
	self subclassResponsibility
]

{ #category : 'linking' }
GtPdfwLepiterAppendix >> linkRun: aRun to: aCodeReference in: aBuild [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterAppendix >> references [
	self subclassResponsibility
]
