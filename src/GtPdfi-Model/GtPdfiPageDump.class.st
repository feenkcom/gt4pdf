"
I am the backend's dump of one page: its number and page object number, device bounds, user-to-device matrix, raster and sources, the page contents first, then annotations and widgets. I create the page's GtPdfiRendering and cross-check the backend's operator names against the tokenized page contents.
"
Class {
	#name : 'GtPdfiPageDump',
	#superclass : 'Object',
	#instVars : [
		'number',
		'objectNum',
		'bounds',
		'userToDevice',
		'raster',
		'sources'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPageDump class >> number: aNumber objectNum: anObjectNum bounds: aRect userToDevice: aMatrix raster: aRaster sources: aCollection [
	^self new
		setNumber: aNumber
		objectNum: anObjectNum
		bounds: aRect
		userToDevice: aMatrix
		raster: aRaster
		sources: aCollection
]

{ #category : 'cross-check' }
GtPdfiPageDump >> addCrossCheckOf: aPageContents to: aDocument [
	"INSTRUCTIONS §7.6: the filtered tokenized names must equal the dump's operatorNames"
	| ours theirs common index |
	ours := aPageContents reportedOperatorNames.
	theirs := (sources detect: [:each | each isPageContents] ifNone: [^self])
				operatorNames asArray.
	ours = theirs ifTrue: [^self].
	common := ours size min: theirs size.
	index := (1 to: common)
				detect: [:each | (ours at: each) ~= (theirs at: each)]
				ifNone: [common + 1].
	aDocument addFinding: (GtPdfiOperatorCrossCheckFinding
				subject: aPageContents
				range: GtPdfiNoRange new
				description: 'tokenized operators differ from the backend''s operatorNames at index '
						, (index - 1) printString , ' ('
						, ours size printString , ' tokenized names after filtering, '
						, theirs size printString , ' reported by the backend)')
]

{ #category : 'document' }
GtPdfiPageDump >> addFindingsFor: aPage to: aDocument [
]

{ #category : 'document' }
GtPdfiPageDump >> annotation: anAnnotation renderedFor: aPage [
	^self annotationSources
		detect: [:each | each annotsIndex = anAnnotation annotsIndex]
		ifFound: 
			[:source |
			anAnnotation renderedAs: source kind
				appearance: (source appearanceObjectNum appearanceIn: aPage document)]
		ifNone: [anAnnotation]
]

{ #category : 'document' }
GtPdfiPageDump >> annotationRenderedBy: aSourceDump on: aPage [
	^aPage annotations
		detect: [:each | each annotsIndex = aSourceDump annotsIndex]
		ifNone: 
			[| object |
			object := aPage document table resolve: aSourceDump objectNum.
			GtPdfiAnnotation
				document: aPage document
				page: aPage
				object: object
				dictionary: object value
				annotsIndex: aSourceDump annotsIndex
				kind: aSourceDump kind
				appearance: (aSourceDump appearanceObjectNum appearanceIn: aPage document)]
]

{ #category : 'accessing' }
GtPdfiPageDump >> annotationSources [
	^sources reject: [:each | each isPageContents]
]

{ #category : 'document' }
GtPdfiPageDump >> annotationsFor: aPage [
	"§5.5: the page's /Annots in order; MuPDF does not report every annotation (links, for one), so the dump only adds what it rendered"
	^(aPage document annotationsFromAnnotsOf: aPage)
		collect: [:each | self annotation: each renderedFor: aPage]
]

{ #category : 'accessing' }
GtPdfiPageDump >> bounds [
	^bounds
]

{ #category : 'document' }
GtPdfiPageDump >> deviceBoundsFor: aPage [
	^bounds
]

{ #category : 'accessing' }
GtPdfiPageDump >> events [
	^sources flatCollect: [:each | each events]
]

{ #category : 'views' }
GtPdfiPageDump >> gtEventsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		events: [self events]
		on: aView
		priority: 20)
		question: 'Which drawing events did the backend report for this page, over all its sources?';
		yourself
]

{ #category : 'views' }
GtPdfiPageDump >> gtSourcesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Sources';
		question: 'Which sources (page contents, annotations, widgets) did the backend render on this page, and how many events does each have?';
		priority: 15;
		items: [sources];
		column: 'Kind'
			text: [:each | each kind]
			width: 100;
		column: 'Object'
			text: [:each | each objectNum printString]
			width: 60;
		column: 'Annotation type'
			text: [:each | each annotationType gtDisplayString]
			width: 110;
		column: 'Appearance'
			text: [:each | each appearanceObjectNum printString]
			width: 80;
		column: 'Events' text: [:each | each events size printString]
]

{ #category : 'views' }
GtPdfiPageDump >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Number' -> number.
			'Object number' -> objectNum.
			'Bounds' -> bounds.
			'User to device' -> userToDevice.
			'Raster' -> raster.
			'Sources' -> sources size}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What bounds, user to device transform and raster does the backend report for this page?';
		yourself
]

{ #category : 'testing' }
GtPdfiPageDump >> isFailed [
	^false
]

{ #category : 'accessing' }
GtPdfiPageDump >> number [
	^number
]

{ #category : 'accessing' }
GtPdfiPageDump >> objectNum [
	^objectNum
]

{ #category : 'accessing' }
GtPdfiPageDump >> pageContentsSource [
	^sources detect: [:each | each isPageContents]
]

{ #category : 'document' }
GtPdfiPageDump >> pageFor: aDocument walked: aCollection [
	^GtPdfiPage
		document: aDocument
		number: number
		object: (aDocument table resolve: objectNum)
		pageDump: self
]

{ #category : 'printing' }
GtPdfiPageDump >> printOn: aStream [
	aStream
		nextPutAll: 'page dump ';
		print: number;
		nextPutAll: ' (object ';
		print: objectNum;
		nextPutAll: ', ';
		print: sources size;
		nextPutAll: ' sources)'
]

{ #category : 'accessing' }
GtPdfiPageDump >> raster [
	^raster
]

{ #category : 'rendering' }
GtPdfiPageDump >> renderingFor: aPage [
	^GtPdfiRendering page: aPage pageDump: self
]

{ #category : 'initialization' }
GtPdfiPageDump >> setNumber: aNumber objectNum: anObjectNum bounds: aRect userToDevice: aMatrix raster: aRaster sources: aCollection [
	number := aNumber.
	objectNum := anObjectNum.
	bounds := aRect.
	userToDevice := aMatrix.
	raster := aRaster.
	sources := aCollection asArray
]

{ #category : 'accessing' }
GtPdfiPageDump >> sources [
	^sources
]

{ #category : 'accessing' }
GtPdfiPageDump >> userToDevice [
	^userToDevice
]

{ #category : 'document' }
GtPdfiPageDump >> userToDeviceFor: aPage [
	^userToDevice
]
