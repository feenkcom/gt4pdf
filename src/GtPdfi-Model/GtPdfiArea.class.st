"
I am a region of a rendered page made of one or more GtPdfiRect. I contain a point when any of my rects does, answer an area with the rects of both for a union, and ask a rendered picture to crop or zoom its canvas to my bounds.
"
Class {
	#name : 'GtPdfiArea',
	#superclass : 'Object',
	#instVars : [
		'rects'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiArea class >> rects: aCollection [
	^self new setRects: aCollection
]

{ #category : 'areas' }
GtPdfiArea >> boundingArea [
	^GtPdfiArea rects: (Array with: self bounds)
]

{ #category : 'areas' }
GtPdfiArea >> bounds [
	^GtPdfiRect
		left: (rects collect: [:each | each left]) min
		top: (rects collect: [:each | each top]) min
		right: (rects collect: [:each | each right]) max
		bottom: (rects collect: [:each | each bottom]) max
]

{ #category : 'areas' }
GtPdfiArea >> containsPoint: aPoint [
	^rects anySatisfy: [:each | each containsPoint: aPoint]
]

{ #category : 'drawing' }
GtPdfiArea >> crop: aCanvas in: aRenderedPicture [
	^aRenderedPicture crop: aCanvas to: self bounds
]

{ #category : 'views' }
GtPdfiArea >> gtRectsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Rects';
		question: 'Which rectangles make up this area?';
		priority: 10;
		items: [rects];
		column: 'Left'
			text: [:each | each left printString]
			width: 100;
		column: 'Top'
			text: [:each | each top printString]
			width: 100;
		column: 'Right'
			text: [:each | each right printString]
			width: 100;
		column: 'Bottom' text: [:each | each bottom printString]
]

{ #category : 'testing' }
GtPdfiArea >> isEmpty [
	^false
]

{ #category : 'printing' }
GtPdfiArea >> printOn: aStream [
	aStream
		nextPutAll: 'area ';
		print: self bounds;
		nextPutAll: ' (';
		print: rects size;
		nextPutAll: ' rects)'
]

{ #category : 'accessing' }
GtPdfiArea >> rects [
	^rects
]

{ #category : 'initialization' }
GtPdfiArea >> setRects: aCollection [
	rects := aCollection asArray
]

{ #category : 'areas' }
GtPdfiArea >> union: anArea [
	^anArea unionWithArea: self
]

{ #category : 'areas' }
GtPdfiArea >> unionWithArea: anArea [
	^GtPdfiArea rects: anArea rects , rects
]

{ #category : 'drawing' }
GtPdfiArea >> zoom: aCanvas in: aRenderedPicture [
	^aRenderedPicture zoom: aCanvas to: self bounds
]
