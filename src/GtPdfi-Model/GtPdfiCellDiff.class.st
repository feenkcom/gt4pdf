"
I am one differing 16 by 16 cell of a pixel diff, with its pixels in both rasters; cells at the right and bottom edges can be smaller. I answer a GtPdfiPixelComparison per pixel, and my views show the magnified cell in A, in B and their difference, the differing pixels, and the page around the cell.
"
Class {
	#name : 'GtPdfiCellDiff',
	#superclass : 'Object',
	#instVars : [
		'pixelDiff',
		'cell',
		'extent',
		'pixelsA',
		'pixelsB'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiCellDiff class >> pixelDiff: aPixelDiff cell: aPoint formA: aForm formB: anotherForm [
	"aForm and anotherForm are the whole rasters at depth 32; cells at the right and bottom edges can be smaller"
	| size origin extent |
	size := GtPdfiPixelDiff cellSize.
	origin := aPoint * size.
	extent := size @ size min: aForm extent - origin.
	^self new
		setPixelDiff: aPixelDiff
		cell: aPoint
		extent: extent
		pixelsA: (self pixelsOf: aForm at: origin extent: extent)
		pixelsB: (self pixelsOf: anotherForm at: origin extent: extent)
]

{ #category : 'instance creation' }
GtPdfiCellDiff class >> pixelsOf: aForm at: aPoint extent: anExtent [
	"The pixel words of the rectangle, row by row"
	| bits width |
	bits := aForm bits.
	width := aForm width.
	^(0 to: anExtent y - 1) flatCollect: 
			[:y |
			(0 to: anExtent x - 1)
				collect: [:x | bits at: (aPoint y + y) * width + aPoint x + x + 1]]
]

{ #category : 'areas' }
GtPdfiCellDiff >> area [
	^pixelDiff areaOfCell: cell
]

{ #category : 'accessing' }
GtPdfiCellDiff >> cell [
	^cell
]

{ #category : 'comparing' }
GtPdfiCellDiff >> comparisonAt: anIndex [
	^GtPdfiPixelComparison
		point: self origin + (self pointAt: anIndex)
		valueA: (pixelsA at: anIndex)
		valueB: (pixelsB at: anIndex)
]

{ #category : 'drawing' }
GtPdfiCellDiff >> comparisonUnder: aGridPoint [
	| point |
	point := (aGridPoint // self pixelSize max: 0 @ 0) min: extent - 1.
	^self comparisonAt: point y * extent x + point x + 1
]

{ #category : 'comparing' }
GtPdfiCellDiff >> comparisons [
	^(1 to: pixelsA size) collect: [:each | self comparisonAt: each]
]

{ #category : 'drawing' }
GtPdfiCellDiff >> contextElement [
	"The page around the cell in A and in B, the cell outlined, scaled together to fit the view"
	^(BlScalableElement on: ((BlElement new)
				layout: BlLinearLayout horizontal;
				constraintsDo: 
						[:constraints |
						constraints horizontal fitContent.
						constraints vertical fitContent];
				addChild: (self
							paneOf: (pixelDiff pageA rendering highlightElementOf: (Array with: self)
									within: self area)
							title: 'A');
				addChild: (self
							paneOf: (pixelDiff pageB rendering highlightElementOf: (Array with: self)
									within: self area)
							title: 'B');
				yourself))
		fitAll;
		background: Color white;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		yourself
]

{ #category : 'drawing' }
GtPdfiCellDiff >> differenceThumbnail [
	^self thumbnailOf: self differenceWords
]

{ #category : 'comparing' }
GtPdfiCellDiff >> differenceWords [
	^self comparisons collect: [:each | each differenceWord]
]

{ #category : 'comparing' }
GtPdfiCellDiff >> differingPoints [
	"The points in the cell of the differing pixels"
	^((1 to: pixelsA size) reject: [:each | (self comparisonAt: each) isSame])
		collect: [:each | self pointAt: each]
]

{ #category : 'accessing' }
GtPdfiCellDiff >> extent [
	"In raster pixels; smaller than a whole cell at the right and bottom edges of the page"
	^extent
]

{ #category : 'drawing' }
GtPdfiCellDiff >> formOf: someWords [
	| form |
	form := Form extent: extent depth: 32.
	someWords
		doWithIndex: [:each :index | form bits at: index put: (each bitOr: 16rFF000000)].
	^form
]

{ #category : 'drawing' }
GtPdfiCellDiff >> gridOf: someWords outlining: somePoints readout: aReadout [
	"someWords at pixelSize, the pixels at somePoints outlined; aReadout describes the pixel under the pointer, a click opens its comparison"
	| grid |
	grid := ((self formOf: someWords) magnifyBy: self pixelSize) asElement.
	grid addChildren: (somePoints collect: [:each | self outlineAt: each]).
	grid when: BlMouseMoveEvent
		do: 
			[:anEvent |
			aReadout
				text: (self comparisonUnder: anEvent localPosition) description asRopedText].
	grid when: BlClickEvent
		do: 
			[:anEvent |
			anEvent consumed: true.
			grid phlow spawnObject: (self comparisonUnder: anEvent localPosition)].
	^grid
]

{ #category : 'views' }
GtPdfiCellDiff >> gtContextFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Context';
		question: 'Where is this pixel cell on page A and on page B?';
		priority: 3;
		stencil: [self contextElement]
]

{ #category : 'views' }
GtPdfiCellDiff >> gtPixelsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Pixels';
		question: 'Which pixels of this cell differ, and by how much in red, green and blue?';
		priority: 2;
		items: [self pixelDifferences];
		column: 'x (px)'
			text: [:each | each point x printString]
			width: 60;
		column: 'y (px)'
			text: [:each | each point y printString]
			width: 60;
		column: 'A'
			stencil: [:each | each swatchA]
			width: 30;
		column: 'A value'
			text: [:each | each hexA]
			width: 80;
		column: 'B'
			stencil: [:each | each swatchB]
			width: 30;
		column: 'B value'
			text: [:each | each hexB]
			width: 80;
		column: 'B - A' text: [:each | each deltaDescription];
		exportAsDataWithPictures
]

{ #category : 'views' }
GtPdfiCellDiff >> gtSideBySideFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Side by side';
		question: 'How do the pixels of this cell look in A, in B and in their difference?';
		priority: 1;
		stencil: [self sideBySideElement]
]

{ #category : 'comparing' }
GtPdfiCellDiff >> largestDelta [
	^self pixelDifferences inject: 0
		into: [:max :each | max max: each largestDelta]
]

{ #category : 'accessing' }
GtPdfiCellDiff >> origin [
	"The top left pixel of the cell in the raster"
	^cell * GtPdfiPixelDiff cellSize
]

{ #category : 'drawing' }
GtPdfiCellDiff >> outlineAt: aPoint [
	^(BlElement new)
		relocate: aPoint * self pixelSize;
		size: self pixelSize asPoint;
		border: (BlBorder paint: Color magenta width: 1);
		yourself
]

{ #category : 'drawing' }
GtPdfiCellDiff >> paneOf: anElement title: aString [
	"anElement under its title, in a light frame so that the edge of a white cell shows"
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal fitContent.
				constraints vertical fitContent];
		padding: (BlInsets all: 8);
		addChild: ((BrLabel new)
					aptitude: BrGlamorousLabelAptitude;
					text: aString;
					yourself);
		addChild: ((BlElement new)
					layout: BlLinearLayout vertical;
					constraintsDo: 
							[:constraints |
							constraints horizontal fitContent.
							constraints vertical fitContent];
					padding: (BlInsets all: 1);
					border: (BlBorder paint: Color veryLightGray width: 1);
					addChild: anElement;
					yourself);
		yourself
]

{ #category : 'accessing' }
GtPdfiCellDiff >> pixelDiff [
	^pixelDiff
]

{ #category : 'comparing' }
GtPdfiCellDiff >> pixelDifferences [
	^self comparisons reject: [:each | each isSame]
]

{ #category : 'drawing' }
GtPdfiCellDiff >> pixelSize [
	"Screen pixels per raster pixel, before the view scales the comparison to fit"
	^16
]

{ #category : 'accessing' }
GtPdfiCellDiff >> pixelsA [
	^pixelsA
]

{ #category : 'accessing' }
GtPdfiCellDiff >> pixelsB [
	^pixelsB
]

{ #category : 'comparing' }
GtPdfiCellDiff >> pointAt: anIndex [
	"The point in the cell of the pixel at anIndex"
	^((anIndex - 1) \\ extent x) @ ((anIndex - 1) // extent x)
]

{ #category : 'printing' }
GtPdfiCellDiff >> printOn: aStream [
	aStream
		nextPutAll: 'cell ';
		print: cell x;
		nextPutAll: ', ';
		print: cell y;
		nextPutAll: ': ';
		print: self pixelDifferences size;
		nextPutAll: ' of ';
		print: pixelsA size;
		nextPutAll: ' pixels differ'
]

{ #category : 'initialization' }
GtPdfiCellDiff >> setPixelDiff: aPixelDiff cell: aPoint extent: anExtent pixelsA: someWords pixelsB: otherWords [
	pixelDiff := aPixelDiff.
	cell := aPoint.
	extent := anExtent.
	pixelsA := someWords asArray.
	pixelsB := otherWords asArray
]

{ #category : 'drawing' }
GtPdfiCellDiff >> sideBySideElement [
	"A, B and their difference at one scale, scaled together to fit the view, with one pointer readout over the bottom right corner"
	| readout differing |
	readout := (BlTextElement new)
				text: 'move the pointer over a pixel' asRopedText;
				background: (Color white alpha: 0.85);
				padding: (BlInsets all: 6);
				constraintsDo: 
						[:constraints |
						constraints frame horizontal alignRight.
						constraints frame vertical alignBottom];
				yourself.
	differing := self differingPoints.
	^(BlElement new)
		layout: BlFrameLayout new;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		background: Color white;
		addChild: ((BlScalableElement on: ((BlElement new)
							layout: BlLinearLayout horizontal;
							constraintsDo: 
									[:constraints |
									constraints horizontal fitContent.
									constraints vertical fitContent];
							addChild: (self
										paneOf: (self gridOf: pixelsA outlining: differing readout: readout)
										title: 'A');
							addChild: (self
										paneOf: (self gridOf: pixelsB outlining: differing readout: readout)
										title: 'B');
							addChild: (self paneOf: (self
												gridOf: self differenceWords
												outlining: #()
												readout: readout)
										title: 'difference');
							yourself))
					fitAll;
					constraintsDo: 
							[:constraints |
							constraints horizontal matchParent.
							constraints vertical matchParent];
					yourself);
		addChild: readout;
		yourself
]

{ #category : 'drawing' }
GtPdfiCellDiff >> thumbnailA [
	^self thumbnailOf: pixelsA
]

{ #category : 'drawing' }
GtPdfiCellDiff >> thumbnailB [
	^self thumbnailOf: pixelsB
]

{ #category : 'drawing' }
GtPdfiCellDiff >> thumbnailOf: someWords [
	"Magnified without smoothing, so that every pixel stays a sharp square"
	^((self formOf: someWords) magnifyBy: 3) asElement
]
