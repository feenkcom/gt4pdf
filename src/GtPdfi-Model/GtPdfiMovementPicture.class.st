"
I am a picture of the move of a changed text positioning operation: a window of the page at a scale, with a grid, the boxes of the glyphs it positions and the line origins in A and B, and an arrow for the move. As an overview I also show both page renderings half transparent and draw a move shorter than 8 pixels longer; I answer panned, zoomed and recentred copies of myself.
"
Class {
	#name : 'GtPdfiMovementPicture',
	#superclass : 'Object',
	#instVars : [
		'change',
		'center',
		'factor',
		'extent'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMovementPicture class >> change: aChange center: aPoint factor: aNumber extent: anExtent [
	^self new
		setChange: aChange
		center: aPoint
		factor: aNumber
		extent: anExtent
]

{ #category : 'instance creation' }
GtPdfiMovementPicture class >> closeUpOf: aChange [
	"The move takes about a quarter of the width, at least 1 pt is shown"
	| width |
	width := aChange movement r * 4 max: 1.
	^self
		change: aChange
		center: (aChange lineOriginInA + aChange lineOriginInB) / 2
		factor: 500 / width
		extent: 500 @ 250
]

{ #category : 'drawing' }
GtPdfiMovementPicture class >> label: aString [
	^(BrLabel new)
		aptitude: BrGlamorousLabelAptitude;
		margin: (BlInsets top: 4 bottom: 2);
		text: aString;
		yourself
]

{ #category : 'drawing' }
GtPdfiMovementPicture class >> niceNumberAtLeast: aNumber [
	| magnitude |
	magnitude := 10 raisedTo: aNumber log floor.
	^(#(1 2 5 10) collect: [:each | each * magnitude])
		detect: [:each | each >= aNumber]
]

{ #category : 'instance creation' }
GtPdfiMovementPicture class >> overviewOf: aChange [
	"At least 60 pt of the page around the moved text, in 700 pixels, so that a short word keeps its neighbours"
	| content width factor |
	content := (Rectangle encompassing: (self pointsOf: aChange)) expandBy: 10.
	width := content width max: 60.
	factor := 700 / width.
	^self
		change: aChange
		center: content center
		factor: factor
		extent: width @ content height * factor
]

{ #category : 'drawing' }
GtPdfiMovementPicture class >> pointsOf: aChange [
	^(Array with: aChange lineOriginInA with: aChange lineOriginInB)
		, (aChange effectAreaInA rects , aChange effectAreaInB rects
				flatCollect: [:each | Array with: each left @ each top with: each right @ each bottom])
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> arrowScale [
	"A move shorter than 8 pixels is drawn longer by a round factor, so that it can be seen"
	| pixels |
	pixels := change movement r * factor.
	^(pixels >= 8 or: [pixels = 0])
		ifTrue: [1]
		ifFalse: [self class niceNumberAtLeast: 40 / pixels]
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> arrowScaleDescription [
	^self arrowScale = 1
		ifTrue: ['to scale']
		ifFalse: [self arrowScale printString , ' times longer than the move']
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> arrowScaled: aNumber [
	| from |
	from := self stagePointOf: change lineOriginInA.
	^(BlLineElement new)
		fromAnchor: (BlAbsolutePositionAnchor position: from);
		toAnchor: (BlAbsolutePositionAnchor
					position: from + (change movement * aNumber * factor));
		border: (BlBorder paint: Color red width: 2);
		toHead: (BlArrowheadSimpleArrow new
					border: (BlBorder paint: Color red width: 2));
		yourself
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> boxesOf: someUnits color: aColor [
	^(someUnits flatCollect: [:each | each area rects]) collect: 
			[:each |
			(BlElement new)
				relocate: (self stagePointOf: each left @ each top);
				size: each width @ each height * factor;
				border: (BlBorder paint: aColor width: 1);
				yourself]
]

{ #category : 'accessing' }
GtPdfiMovementPicture >> centeredAt: aPagePoint [
	^self class
		change: change
		center: aPagePoint
		factor: factor
		extent: extent
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> closeUpElement [
	^self stageAround: (self drawingWith: (self drawingWithArrowScale: 1))
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> colorA [
	^Color blue
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> colorB [
	^Color orange
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> crossAt: aPagePoint color: aColor [
	| center |
	center := self stagePointOf: aPagePoint.
	^Array with: ((BlElement new)
				relocate: center - (8 @ 0);
				size: 17 @ 2;
				background: aColor;
				yourself)
		with: ((BlElement new)
				relocate: center - (0 @ 8);
				size: 2 @ 17;
				background: aColor;
				yourself)
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> drawingWith: someElements [
	^(BlElement new)
		size: extent;
		addChildren: someElements;
		yourself
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> drawingWithArrowScale: aNumber [
	| elements |
	elements := OrderedCollection new.
	elements addAll: self gridElements.
	elements
		addAll: (self boxesOf: change operationA effectUnits color: self colorA).
	elements
		addAll: (self boxesOf: change operationB effectUnits color: self colorB).
	elements addAll: (self crossAt: change lineOriginInA color: self colorA).
	elements addAll: (self crossAt: change lineOriginInB color: self colorB).
	change movement r > 0 ifTrue: [elements add: (self arrowScaled: aNumber)].
	^elements asArray
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> factorDescription [
	^'1 pt = ' , (GtPdfiValue keyOfNumber: factor) , ' px'
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> gridElements [
	| window step elements |
	window := self window.
	step := self class niceNumberAtLeast: window width / 8.
	elements := OrderedCollection new.
	(window left / step) ceiling to: (window right / step) floor
		do: [:each | elements addAll: (self verticalGridLineAt: each * step)].
	(window top / step) ceiling to: (window bottom / step) floor
		do: [:each | elements addAll: (self horizontalGridLineAt: each * step)].
	^elements
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> gridLabel: aNumber [
	^BlTextElement new text: (((GtPdfiValue keyOfNumber: aNumber) asRopedText)
				fontSize: 9;
				foreground: Color gray;
				yourself)
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> horizontalGridLineAt: aNumber [
	| position |
	position := (self stagePointOf: 0 @ aNumber) y.
	^Array with: ((BlElement new)
				relocate: 0 @ position;
				size: extent x @ 1;
				background: (Color gray alpha: 0.3);
				yourself)
		with: ((self gridLabel: aNumber)
				relocate: 2 @ (position + 1);
				yourself)
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> overviewElementFor: aMap [
	"Dragging moves the drawing; when the drag ends, aMap shows the window moved by that distance"
	| drawing stage |
	drawing := self drawingWith: self overviewElements.
	drawing addEventHandler: BlPullHandler new.
	drawing when: BlPullEndEvent
		do: [:anEvent | aMap panBy: (drawing constraints position / factor) negated].
	stage := self stageAround: drawing.
	stage when: BlDoubleClickEvent
		do: [:anEvent | aMap recenterOn: (self pagePointOf: anEvent localPosition)].
	^stage
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> overviewElements [
	^(Array with: (self rasterOf: change operationA opacity: 0.5)
		with: (self rasterOf: change operationB opacity: 0.5))
			, (self drawingWithArrowScale: self arrowScale)
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> pagePointOf: aStagePoint [
	^self window origin + (aStagePoint / factor)
]

{ #category : 'accessing' }
GtPdfiMovementPicture >> pannedBy: aPageDelta [
	^self centeredAt: center + aPageDelta
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> rasterOf: anOperation opacity: aNumber [
	| canvas |
	canvas := anOperation rendering pageCanvas.
	canvas transformDo: 
			[:each |
			each
				topLeftOrigin;
				scaleBy: factor / anOperation rendering pageCanvasScale].
	canvas relocate: (self stagePointOf: 0 @ 0).
	canvas opacity: aNumber.
	^canvas
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> readoutElement [
	^(BlTextElement new)
		text: (self readoutText: 'move the pointer over the picture');
		background: (Color white alpha: 0.85);
		padding: (BlInsets all: 3);
		constraintsDo: 
				[:constraints |
				constraints frame horizontal alignRight.
				constraints frame vertical alignBottom];
		yourself
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> readoutText: aString [
	^(aString asRopedText)
		fontSize: 10;
		foreground: Color darkGray;
		yourself
]

{ #category : 'initialization' }
GtPdfiMovementPicture >> setChange: aChange center: aPoint factor: aNumber extent: anExtent [
	change := aChange.
	center := aPoint.
	factor := aNumber.
	extent := anExtent
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> showPointerAt: aStagePoint in: aReadout [
	| point |
	point := self pagePointOf: aStagePoint.
	aReadout text: (self
				readoutText: (GtPdfiViewSupport pointText: point) , ' pt, '
						, (GtPdfiViewSupport pointText: point - change lineOriginInA)
							, ' from A''s line origin')
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> stageAround: aDrawing [
	"The drawing with the pointer readout over its bottom right corner; every stage has its own readout"
	| readout stage |
	readout := self readoutElement.
	stage := (BlElement new)
				layout: BlFrameLayout new;
				size: extent;
				background: Color white;
				border: (BlBorder paint: Color veryLightGray width: 1);
				clipChildren: true;
				addChild: aDrawing;
				addChild: readout;
				yourself.
	stage when: BlMouseMoveEvent
		do: [:anEvent | self showPointerAt: anEvent localPosition in: readout].
	^stage
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> stagePointOf: aPagePoint [
	^(aPagePoint - self window origin) * factor
]

{ #category : 'drawing' }
GtPdfiMovementPicture >> verticalGridLineAt: aNumber [
	| position |
	position := (self stagePointOf: aNumber @ 0) x.
	^Array with: ((BlElement new)
				relocate: position @ 0;
				size: 1 @ extent y;
				background: (Color gray alpha: 0.3);
				yourself)
		with: ((self gridLabel: aNumber)
				relocate: (position + 2) @ 1;
				yourself)
]

{ #category : 'accessing' }
GtPdfiMovementPicture >> window [
	^Rectangle origin: center - (extent / factor / 2) extent: extent / factor
]

{ #category : 'accessing' }
GtPdfiMovementPicture >> zoomedBy: aNumber [
	^self class
		change: change
		center: center
		factor: factor * aNumber
		extent: extent
]
