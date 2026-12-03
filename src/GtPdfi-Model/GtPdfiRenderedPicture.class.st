"
I build the Bloc elements that show a GtPdfiRendering: the page raster, or the drawn event geometry when there is no raster, with unit areas as overlays. The page element has one toggleable overlay group per unit kind and spawns a point query on a click; I also zoom highlighted units to their area and crop coloured area layers to a window.
"
Class {
	#name : 'GtPdfiRenderedPicture',
	#superclass : 'Object',
	#instVars : [
		'rendering',
		'highlighted',
		'window'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRenderedPicture class >> rendering: aRendering highlighting: aCollection [
	^self new setRendering: aRendering highlighting: aCollection
]

{ #category : 'instance creation' }
GtPdfiRenderedPicture class >> rendering: aRendering highlighting: aCollection window: anArea [
	^self new setRendering: aRendering highlighting: aCollection window: anArea
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> canvas [
	^rendering raster canvasFor: rendering page
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> colorOf: aUnitKind [
	| colors |
	colors :=
			{Color blue.
			Color green darker.
			Color gray.
			Color gray.
			Color red.
			Color orange.
			Color magenta.
			Color magenta.
			Color cyan.
			Color brown.
			Color brown.
			Color gray.
			Color purple.
			Color gray}.
	^colors at: (GtPdfiUnitKind all indexOf: aUnitKind)
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> crop: aCanvas to: aRect [
	"Shows aRect with a margin of 10 points at the size the whole page is shown"
	^self
		show: aCanvas
		within: (self marginRectOf: aRect)
		by: rendering raster displayScale
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> groupElementOf: someAreas color: aColor [
	^(BlElement new)
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		addChildren: (someAreas
					flatCollect: [:each | self overlayOf: each color: aColor]);
		yourself
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> highlightElement [
	| canvas |
	canvas := self canvas.
	canvas addChildren: (highlighted
				flatCollect: [:each | self overlayOf: each area color: Color orange]).
	^window zoom: canvas in: self
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> kindGroups [
	"One overlay group per unit kind with drawable units, so that each kind can be shown or hidden"
	| units |
	units := rendering actualUnits reject: [:each | each area isEmpty].
	^(GtPdfiUnitKind all
		select: [:kind | units anySatisfy: [:each | each kind = kind]]) collect: 
				[:kind |
				kind
					-> (self groupElementOf: ((units select: [:each | each kind = kind])
									collect: [:each | each area])
							color: (self colorOf: kind))]
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> layeredElementWith: someAssociations collecting: someCollections [
	"The page with one overlay element per association (areas -> colour), cropped to the window; each overlay element is also added to the collection at the same position"
	| canvas |
	canvas := self canvas.
	someAssociations with: someCollections
		do: 
			[:each :elements |
			canvas
				addChild: (elements add: (self groupElementOf: each key color: each value))].
	^window crop: canvas in: self
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> marginRectOf: aRect [
	"aRect with a margin of 10 points, within the page"
	| bounds left top |
	bounds := rendering bounds.
	left := aRect left - 10 max: bounds left.
	top := aRect top - 10 max: bounds top.
	^left @ top extent: ((aRect right + 10 min: bounds right) - left max: 1)
				@ ((aRect bottom + 10 min: bounds bottom) - top max: 1)
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> overlayOf: anArea color: aColor [
	^anArea rects collect: 
			[:each |
			(BlElement new)
				relocate: each left @ each top * self scale;
				size: (each width max: 0.5) @ (each height max: 0.5) * self scale;
				border: (BlBorder paint: aColor width: 1);
				background: (aColor alpha: 0.15);
				yourself]
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> pageElement [
	"§10: the raster with an overlay per event kind that can be shown or hidden; a click answers the point query at that device point"
	| canvas groups |
	canvas := self canvas.
	groups := self kindGroups.
	groups do: [:each | canvas addChild: each value].
	canvas when: BlClickEvent
		do: 
			[:anEvent |
			anEvent consumed: true.
			canvas phlow
				spawnObject: (rendering pointQueryAt: anEvent localPosition / self scale)].
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		addChild: ((BlElement new)
					layout: BlFlowLayout horizontal;
					constraintsDo: 
							[:constraints |
							constraints horizontal matchParent.
							constraints vertical fitContent];
					addChildren: (groups collect: [:each | self toggleFor: each]);
					yourself);
		addChild: (rendering raster displayOf: canvas for: rendering page)
					asScrollableElement;
		yourself
]

{ #category : 'accessing' }
GtPdfiRenderedPicture >> scale [
	"Canvas units per device unit: the raster scale, or 1 for the drawn geometry (§10: overlays at area x raster.scale)"
	^rendering raster canvasScale
]

{ #category : 'initialization' }
GtPdfiRenderedPicture >> setRendering: aRendering highlighting: aCollection [
	self
		setRendering: aRendering
		highlighting: aCollection
		window: (aCollection inject: GtPdfiNoArea new
				into: [:area :each | area union: each area])
]

{ #category : 'initialization' }
GtPdfiRenderedPicture >> setRendering: aRendering highlighting: aCollection window: anArea [
	rendering := aRendering.
	highlighted := aCollection asArray.
	window := anArea
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> show: aCanvas within: aRectangle by: aFactor [
	aCanvas transformDo: 
			[:each |
			each
				topLeftOrigin;
				scaleBy: aFactor / self scale].
	aCanvas relocate: aRectangle origin * aFactor negated.
	^(BlElement new)
		size: aRectangle extent * aFactor;
		clipChildren: true;
		addChild: aCanvas;
		yourself
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> toggleFor: anAssociation [
	^(BrButton new)
		aptitude: BrGlamorousButtonWithLabelAptitude;
		label: anAssociation key name;
		margin: (BlInsets all: 2);
		action: 
				[anAssociation value visibility: (anAssociation value isVisible
							ifTrue: [BlVisibility hidden]
							ifFalse: [BlVisibility visible])];
		yourself
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> uncropped: aCanvas [
	^rendering raster displayOf: aCanvas for: rendering page
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> zoom: aCanvas to: aRect [
	"Shows aRect with a margin of 10 points, scaled so that its larger side is about 400 pixels"
	| shown |
	shown := self marginRectOf: aRect.
	^self
		show: aCanvas
		within: shown
		by: ((400 / (shown width max: shown height) min: 8) max: 1)
]

{ #category : 'drawing' }
GtPdfiRenderedPicture >> zoomToPage: aCanvas [
	^(rendering raster displayOf: aCanvas for: rendering page)
		asScrollableElement
]
