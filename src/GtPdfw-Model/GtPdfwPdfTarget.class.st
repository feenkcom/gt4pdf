"
I write a whole document: the content of its pages, and the pages, deferred pages, destinations, links, outline, labels and information through a document writer. A GtPdfwValidatingTarget checks where each command is placed, and I answer the page count and the current page from it.
"
Class {
	#name : 'GtPdfwPdfTarget',
	#superclass : 'GtPdfwContentTarget',
	#instVars : [
		'validator'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPdfTarget class >> on: aDocumentWriter [
	^self new setDocumentWriter: aDocumentWriter
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> bytes [
	^documentWriter fileWriter sink contents
]

{ #category : 'validating' }
GtPdfwPdfTarget >> check: aCommand [
	aCommand executeOn: validator
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> contentStream [
	^documentWriter currentPage
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> currentPageIndex [
	^validator currentPageIndex
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> currentPageReference [
	^documentWriter currentPage reference
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> currentPageSize [
	^validator currentPageSize
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> deferredContext [
	^GtPdfwDocumentDeferredContext on: documentWriter
]

{ #category : 'executing' }
GtPdfwPdfTarget >> endOfSource [
	validator endOfSource
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeBeginPage: aCommand [
	super executeBeginPage: aCommand.
	documentWriter beginPage: aCommand pageSize.
	tracker := GtPdfwGraphicsStateTracker initial
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeDeferredPages: aCommand [
	super executeDeferredPages: aCommand.
	documentWriter addDeferredPages: aCommand count size: aCommand pageSize
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeDestination: aCommand [
	super executeDestination: aCommand.
	self writeCommentOf: aCommand.
	documentWriter
		defineDestination: aCommand name
		top: aCommand top
		originSummary: aCommand origin summary
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeEndPage: aCommand [
	super executeEndPage: aCommand.
	documentWriter endPage
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeInformation: aCommand [
	super executeInformation: aCommand.
	documentWriter information: aCommand information
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeLink: aCommand [
	super executeLink: aCommand.
	self writeCommentOf: aCommand.
	documentWriter
		addLink: (GtPdfwLinkAnnotation rectangle: aCommand rectangle
				target: aCommand target)
		originSummary: aCommand origin summary
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeOutline: aCommand [
	super executeOutline: aCommand.
	documentWriter
		addOutlineItemTitled: aCommand title
		level: aCommand level
		destination: aCommand destinationName
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executePageLabel: aCommand [
	super executePageLabel: aCommand.
	documentWriter pageLabel: aCommand label
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeResumeDeferredPage: aCommand [
	super executeResumeDeferredPage: aCommand.
	documentWriter resumeDeferredPage.
	tracker := GtPdfwGraphicsStateTracker initial
]

{ #category : 'executing' }
GtPdfwPdfTarget >> finish [
	documentWriter finish
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> groupDepth [
	^validator groupDepth
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> isInsidePage [
	^validator isInsidePage
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> pageCount [
	^validator pageCount
]

{ #category : 'printing' }
GtPdfwPdfTarget >> printOn: aStream [
	aStream
		nextPutAll: 'PDF target, ';
		print: documentWriter
]

{ #category : 'initialization' }
GtPdfwPdfTarget >> setDocumentWriter: aDocumentWriter [
	validator := GtPdfwValidatingTarget new.
	self setDocumentWriter: aDocumentWriter
		tracker: GtPdfwGraphicsStateTracker initial
]
