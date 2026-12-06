"
I am the abstract context a deferred content is asked in: I answer the page index of a destination and the label of a page.
"
Class {
	#name : 'GtPdfwDeferredContext',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwDeferredContext >> destinationPageIndexOf: aName [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwDeferredContext >> labelTextOfPageIndex: anInteger [
	self subclassResponsibility
]
