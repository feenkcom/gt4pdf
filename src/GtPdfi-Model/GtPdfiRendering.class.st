"
I am the backend's rendering of one page: backend name and version, raster, and one GtPdfiSourceRendering for the page contents and for each annotation or widget source. I combine their actual units, matches, unattributed and unrendered units, and answer the area and glyphs of an owner.
"
Class {
	#name : 'GtPdfiRendering',
	#superclass : 'Object',
	#instVars : [
		'page',
		'backendName',
		'backendVersion',
		'raster',
		'sourceRenderings'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRendering class >> page: aPage pageDump: aPageDump [
	^self new setPage: aPage pageDump: aPageDump
]

{ #category : 'attribution' }
GtPdfiRendering >> actualUnits [
	^sourceRenderings flatCollect: [:each | each actualUnits]
]

{ #category : 'findings' }
GtPdfiRendering >> addFindingsTo: aDocument [
	sourceRenderings do: [:each | each addFindingsTo: aDocument]
]

{ #category : 'attribution' }
GtPdfiRendering >> addGlyphUsesOf: aFont to: aDictionary [
	self matches do: [:each | each addGlyphUseFor: aFont to: aDictionary]
]

{ #category : 'attribution' }
GtPdfiRendering >> areaOf: anOwner [
	"INSTRUCTIONS §7.7: the area of an owner is the union of the areas of the actual units matched to it"
	^(self matchesOwnedBy: anOwner) inject: GtPdfiNoArea new
		into: [:area :each | area union: each actual area]
]

{ #category : 'drawing' }
GtPdfiRendering >> backdropDescription [
	^raster backdropDescription
]

{ #category : 'accessing' }
GtPdfiRendering >> backendName [
	^backendName
]

{ #category : 'accessing' }
GtPdfiRendering >> backendVersion [
	^backendVersion
]

{ #category : 'accessing' }
GtPdfiRendering >> bounds [
	^page deviceBounds
]

{ #category : 'attribution' }
GtPdfiRendering >> contentArea [
	^self actualUnits inject: GtPdfiNoArea new
		into: [:area :each | (area union: each area) boundingArea]
]

{ #category : 'attribution' }
GtPdfiRendering >> expectedUnitsOwnedBy: anOwner [
	^sourceRenderings
		flatCollect: [:each | each expectedUnits select: [:unit | unit owner == anOwner]]
]

{ #category : 'attribution' }
GtPdfiRendering >> glyphUnits [
	^self actualUnits select: [:each | each glyph isPresent]
]

{ #category : 'attribution' }
GtPdfiRendering >> glyphsOf: anOwner [
	"INSTRUCTIONS §14.4: per expected unit of the owner, the glyph of the actual unit matched to it, or no glyph when it is unrendered"
	| matches |
	matches := self matchesOwnedBy: anOwner.
	^(self expectedUnitsOwnedBy: anOwner) collect: 
			[:unit |
			matches
				detect: [:each | each expected == unit]
				ifFound: [:each | each actual glyph]
				ifNone: [GtPdfiNoGlyph new]]
]

{ #category : 'views' }
GtPdfiRendering >> gtEventsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		actualUnits: [self actualUnits]
		of: self
		on: aView
		title: 'Events'
		priority: 20)
		question: 'Which units did the backend render on this page, and which operation owns each of them?';
		yourself
]

{ #category : 'views' }
GtPdfiRendering >> gtMatchedPairsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		matches: [self matches]
		on: aView
		title: 'Matched pairs'
		priority: 25)
		question: 'Which rendered units of this page are matched to which expected units and owners?';
		yourself
]

{ #category : 'views' }
GtPdfiRendering >> gtRasterFor: aView [
	<gtView>
	^(aView forward)
		title: 'Raster';
		question: 'What does this page look like as rendered by the backend?';
		priority: 15;
		object: [page];
		view: #gtRasterFor:
]

{ #category : 'views' }
GtPdfiRendering >> gtSourcesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Sources';
		question: 'How many units of each source of this page are rendered, attributed, unattributed and unrendered?';
		priority: 18;
		items: [sourceRenderings];
		column: 'Source'
			text: [:each | each title]
			width: 160;
		column: 'Rendered units'
			text: [:each | each actualUnits size printString]
			width: 110;
		column: 'Attributed'
			text: [:each | each matches size printString]
			width: 90;
		column: 'Unattributed'
			text: [:each | each attribution unattributed size printString]
			width: 100;
		column: 'Unrendered'
			text: [:each | each attribution unrendered size printString];
		send: [:each | each]
]

{ #category : 'views' }
GtPdfiRendering >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Page' -> page.
			'Backend' -> (backendName , ' ' , backendVersion).
			'Raster' -> raster.
			'Sources' -> sourceRenderings size.
			'Rendered units' -> self actualUnits size.
			'Attributed' -> self matches size.
			'Unattributed' -> self unattributed size.
			'Unrendered' -> self unrendered size}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which backend rendered this page, and how many of its units are attributed, unattributed and unrendered?';
		yourself
]

{ #category : 'views' }
GtPdfiRendering >> gtUnattributedFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		actualUnits: [self unattributed]
		of: self
		on: aView
		title: 'Unattributed'
		priority: 30)
		question: 'Which rendered units of this page could not be attributed to an operation?';
		yourself
]

{ #category : 'views' }
GtPdfiRendering >> gtUnrenderedFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		expectedUnits: [self unrendered]
		on: aView
		title: 'Unrendered'
		priority: 35)
		question: 'Which expected units of this page did the backend not render?';
		yourself
]

{ #category : 'drawing' }
GtPdfiRendering >> highlightElementOf: aCollection [
	^(GtPdfiRenderedPicture rendering: self highlighting: aCollection)
		highlightElement
]

{ #category : 'drawing' }
GtPdfiRendering >> highlightElementOf: aCollection within: anArea [
	^(GtPdfiRenderedPicture
		rendering: self
		highlighting: aCollection
		window: anArea) highlightElement
]

{ #category : 'drawing' }
GtPdfiRendering >> layeredElementWith: someAssociations collecting: someCollections within: anArea [
	^(GtPdfiRenderedPicture rendering: self highlighting: #() window: anArea)
		layeredElementWith: someAssociations
		collecting: someCollections
]

{ #category : 'attribution' }
GtPdfiRendering >> matches [
	^sourceRenderings flatCollect: [:each | each matches]
]

{ #category : 'attribution' }
GtPdfiRendering >> matchesOwnedBy: anOwner [
	^self matches select: [:each | each owner == anOwner]
]

{ #category : 'attribution' }
GtPdfiRendering >> ownerOf: anActualUnit [
	sourceRenderings do: 
			[:each |
			(each attribution isOwnerKnownOf: anActualUnit)
				ifTrue: [^each ownerOf: anActualUnit]].
	^GtPdfiNoOwner new
]

{ #category : 'accessing' }
GtPdfiRendering >> page [
	^page
]

{ #category : 'drawing' }
GtPdfiRendering >> pageCanvas [
	^raster backdropFor: page
]

{ #category : 'drawing' }
GtPdfiRendering >> pageCanvasScale [
	^raster canvasScale
]

{ #category : 'geometry' }
GtPdfiRendering >> pageSpaceName [
	^'device space'
]

{ #category : 'geometry' }
GtPdfiRendering >> pageSpacePointOf: aPoint [
	"INSTRUCTIONS §4.1: default user space to device space by the page's userToDevice"
	^page userToDevice transform: aPoint
]

{ #category : 'attribution' }
GtPdfiRendering >> pointQueryAt: aPoint [
	^GtPdfiPointQuery rendering: self point: aPoint
]

{ #category : 'printing' }
GtPdfiRendering >> printOn: aStream [
	aStream
		nextPutAll: 'rendering of ';
		print: page;
		nextPutAll: ' by ';
		nextPutAll: backendName;
		space;
		nextPutAll: backendVersion
]

{ #category : 'accessing' }
GtPdfiRendering >> raster [
	^raster
]

{ #category : 'drawing' }
GtPdfiRendering >> renderedElement [
	^(GtPdfiRenderedPicture rendering: self highlighting: #()) pageElement
]

{ #category : 'initialization' }
GtPdfiRendering >> setPage: aPage pageDump: aPageDump [
	"INSTRUCTIONS §4.1, §5.5: the page contents source comes first, then every annotation and widget source with the page's annotation of the same object"
	page := aPage.
	backendName := aPage document dump backendName.
	backendVersion := aPage document dump backendVersion.
	raster := aPageDump raster.
	sourceRenderings := (Array with: (GtPdfiSourceRendering
						rendering: self
						sourceDump: aPageDump pageContentsSource
						rendered: aPage contents))
				, (aPageDump annotationSources collect: 
							[:source |
							GtPdfiSourceRendering
								rendering: self
								sourceDump: source
								rendered: (aPageDump annotationRenderedBy: source on: aPage)])
						asArray
]

{ #category : 'text' }
GtPdfiRendering >> shownTextOf: anOperation [
	^GtPdfiViewSupport oneLine: anOperation text
]

{ #category : 'accessing' }
GtPdfiRendering >> sourceRenderings [
	^sourceRenderings
]

{ #category : 'attribution' }
GtPdfiRendering >> unattributed [
	^sourceRenderings flatCollect: [:each | each attribution unattributed]
]

{ #category : 'attribution' }
GtPdfiRendering >> unrendered [
	^sourceRenderings flatCollect: [:each | each attribution unrendered]
]
