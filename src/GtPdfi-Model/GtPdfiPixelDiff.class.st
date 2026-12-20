"
I am the pixel diff of two pages whose rasters have the same size. I keep the 16 by 16 pixel cells in which any red, green or blue value differs, map them to device space areas, draw them as a pixel cells layer and answer a GtPdfiCellDiff per cell.
"
Class {
	#name : 'GtPdfiPixelDiff',
	#superclass : 'Object',
	#instVars : [
		'pageA',
		'pageB',
		'cells'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPixelDiff class >> cellSize [
	^16
]

{ #category : 'instance creation' }
GtPdfiPixelDiff class >> differingCellsOf: aForm and: anotherForm [
	"INSTRUCTIONS §8.4.5: a pixel differs when any of R, G, B differs; cell (i, j) covers the pixels x in [16i, 16i+16), y in [16j, 16j+16)"
	| bits otherBits width cells |
	bits := (aForm asFormOfDepth: 32) bits.
	otherBits := (anotherForm asFormOfDepth: 32) bits.
	width := aForm width.
	cells := Set new.
	1 to: bits size
		do: 
			[:index |
			((bits at: index) bitAnd: 16rFFFFFF)
				= ((otherBits at: index) bitAnd: 16rFFFFFF)
					ifFalse: 
						[cells add: ((index - 1) \\ width // self cellSize)
									@ ((index - 1) // width // self cellSize)]].
	^(cells
		asSortedCollection: [:a :b | a y < b y or: [a y = b y and: [a x <= b x]]])
			asArray
]

{ #category : 'instance creation' }
GtPdfiPixelDiff class >> pageA: aPage pageB: anotherPage [
	"INSTRUCTIONS §8.4.5: only when both rasters exist with equal size"
	^aPage raster pixelDiffFrom: aPage to: anotherPage
]

{ #category : 'instance creation' }
GtPdfiPixelDiff class >> pageA: aPage pageB: anotherPage cells: aCollection [
	^self new setPageA: aPage pageB: anotherPage cells: aCollection
]

{ #category : 'areas' }
GtPdfiPixelDiff >> areaOfCell: aPoint [
	"Cells are in raster pixels; areas are in device space (pixel = device coordinate x raster scale)"
	| size scale |
	size := self class cellSize.
	scale := pageA raster scale.
	^GtPdfiArea
		rects: (Array with: (GtPdfiRect
						left: aPoint x * size / scale
						top: aPoint y * size / scale
						right: (aPoint x + 1) * size / scale
						bottom: (aPoint y + 1) * size / scale))
]

{ #category : 'areas' }
GtPdfiPixelDiff >> cellAreas [
	^cells collect: [:each | self areaOfCell: each]
]

{ #category : 'comparing' }
GtPdfiPixelDiff >> cellDiffs [
	"Both rasters are decoded once; every cell diff keeps the pixels of its cell"
	| formA formB |
	formA := pageA raster form asFormOfDepth: 32.
	formB := pageB raster form asFormOfDepth: 32.
	^cells collect: 
			[:each |
			GtPdfiCellDiff
				pixelDiff: self
				cell: each
				formA: formA
				formB: formB]
]

{ #category : 'accessing' }
GtPdfiPixelDiff >> cells [
	^cells
]

{ #category : 'views' }
GtPdfiPixelDiff >> gtCellsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Cells';
		question: 'Which cells differ, and which device area does each cover?';
		priority: 20;
		items: [cells with: self cellAreas collect: [:each :area | each -> area]];
		column: 'i'
			text: [:each | each key x printString]
			width: 50;
		column: 'j'
			text: [:each | each key y printString]
			width: 50;
		column: 'Device area' text: [:each | each value bounds printString];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfiPixelDiff >> gtCellsSideBySideFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Cells side by side';
		question: 'How does each differing cell look in A, in B and in their difference?';
		priority: 15;
		items: [self cellDiffs];
		column: 'i'
			text: [:each | each cell x printString]
			width: 40;
		column: 'j'
			text: [:each | each cell y printString]
			width: 40;
		column: 'A'
			stencil: [:each | each thumbnailA]
			width: 60;
		column: 'B'
			stencil: [:each | each thumbnailB]
			width: 60;
		column: 'Difference'
			stencil: [:each | each differenceThumbnail]
			width: 80;
		column: 'Differing pixels'
			text: [:each | each pixelDifferences size printString]
			width: 110;
		column: 'Largest difference' text: [:each | each largestDelta printString];
		exportAsDataWithPictures
]

{ #category : 'views' }
GtPdfiPixelDiff >> gtPixelCellsFor: aView [
	<gtView>
	^(self picture withActions: aView explicit)
		title: 'Pixel cells';
		question: 'Where on the two pages are the differing pixel cells?';
		priority: 10;
		stencil: [self picture element]
]

{ #category : 'accessing' }
GtPdfiPixelDiff >> pageA [
	^pageA
]

{ #category : 'accessing' }
GtPdfiPixelDiff >> pageB [
	^pageB
]

{ #category : 'views' }
GtPdfiPixelDiff >> picture [
	^GtPdfiFitDiffPicture
		pageA: pageA
		pageB: pageB
		layers: self pixelLayers
]

{ #category : 'views' }
GtPdfiPixelDiff >> pixelLayers [
	^Array with: (GtPdfiOverlayLayer
				label: 'pixel cells ' , cells size printString
				color: Color magenta
				areasInA: self cellAreas
				areasInB: self cellAreas)
]

{ #category : 'printing' }
GtPdfiPixelDiff >> printOn: aStream [
	aStream
		nextPutAll: 'pixel diff: ';
		nextPutAll: self summaryDescription
]

{ #category : 'initialization' }
GtPdfiPixelDiff >> setPageA: aPage pageB: anotherPage cells: aCollection [
	pageA := aPage.
	pageB := anotherPage.
	cells := aCollection asArray
]

{ #category : 'printing' }
GtPdfiPixelDiff >> summaryDescription [
	^cells size printString , ' differing cells'
]
