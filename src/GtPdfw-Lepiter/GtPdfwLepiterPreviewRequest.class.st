"
I request the figure of an example's preview, for an example snippet or annotation.
"
Class {
	#name : 'GtPdfwLepiterPreviewRequest',
	#superclass : 'GtPdfwLepiterFigureRequest',
	#instVars : [
		'kindName',
		'method',
		'previewSelector',
		'height',
		'location',
		'exampleName'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterPreviewRequest class >> build: aLepiterBuild method: aCompiledMethod name: aString previewSelector: aSymbol height: aNumber location: aLocationString kindName: aKindName [
	^(self new)
		setBuild: aLepiterBuild snippet: aLepiterBuild snippet;
		setMethod: aCompiledMethod
			name: aString
			previewSelector: aSymbol
			height: aNumber
			location: aLocationString
			kindName: aKindName;
		yourself
]

{ #category : 'instance creation' }
GtPdfwLepiterPreviewRequest class >> build: aLepiterBuild method: aCompiledMethod name: aString settingsOf: aLepiterNode location: aLocationString kindName: aKindName [
	"WRITER.md §W11.7: the preview selector and height of an example snippet or annotation; Lepiter answers nil for the defaults"
	^self
		build: aLepiterBuild
		method: aCompiledMethod
		name: aString
		previewSelector: (aLepiterNode previewShowSelector ifNil: [#gtViewsFor:])
		height: (aLepiterNode previewHeight ifNil: [300])
		location: aLocationString
		kindName: aKindName
]

{ #category : 'building' }
GtPdfwLepiterPreviewRequest >> captionedFigures [
	"WRITER.md §W11.7: the example is run and its preview built with Phlow, as LeExampleToPngExporter does"
	| result |
	result := method gtExample run.
	result isSuccess
		ifFalse: 
			[^
			{(GtPdfwFigurePlaceholder reason: 'the example ' , self exampleName , ' failed')
				-> ''}].
	^
	{(self
		figureOfElement: (self previewElementOf: result returnValue)
		height: height
		identity: self cacheKey) -> ''}
]

{ #category : 'caching' }
GtPdfwLepiterPreviewRequest >> code [
	^method sourceCode
]

{ #category : 'accessing' }
GtPdfwLepiterPreviewRequest >> exampleName [
	"As the snippet or annotation names it (an inherited example under its subclass), as the skip list and the figure log do"
	^exampleName
]

{ #category : 'testing' }
GtPdfwLepiterPreviewRequest >> isSkippedIn: aLepiterExport [
	"WRITER.md §W11.7: a skipped example gives Figure skipped without running anything"
	^(super isSkippedIn: aLepiterExport)
		or: [aLepiterExport skippedExamples includes: self exampleName]
]

{ #category : 'accessing' }
GtPdfwLepiterPreviewRequest >> kindName [
	^kindName
]

{ #category : 'caching' }
GtPdfwLepiterPreviewRequest >> location [
	^location
]

{ #category : 'building' }
GtPdfwLepiterPreviewRequest >> previewElementOf: anObject [
	| element |
	element := BlElement new.
	(GtPhlowView empty on: anObject perform: previewSelector)
		asElementDo: [:each | element := each].
	^element
]

{ #category : 'initialization' }
GtPdfwLepiterPreviewRequest >> setMethod: aCompiledMethod name: aString previewSelector: aSymbol height: aNumber location: aLocationString kindName: aKindName [
	method := aCompiledMethod.
	exampleName := aString.
	previewSelector := aSymbol.
	height := aNumber.
	location := aLocationString , ' ' , aString.
	kindName := aKindName
]

{ #category : 'caching' }
GtPdfwLepiterPreviewRequest >> settings [
	^previewSelector printString , ' height ' , height printString
]
