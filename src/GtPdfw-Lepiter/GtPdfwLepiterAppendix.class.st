"
I am the abstract code appendix of an export run: the classes and methods its annotations name, for the Code references chapter, or none.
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
