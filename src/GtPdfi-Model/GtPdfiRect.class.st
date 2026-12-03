"
I am an axis-aligned rectangle given by left, top, right and bottom. I compare by my coordinates, contain points between my edges, answer the bounding rectangle of my corners transformed by a matrix, and convert to a GtPdfiArea.
"
Class {
	#name : 'GtPdfiRect',
	#superclass : 'Object',
	#instVars : [
		'left',
		'top',
		'right',
		'bottom'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRect class >> left: aLeft top: aTop right: aRight bottom: aBottom [
	^self new
		setLeft: aLeft
		top: aTop
		right: aRight
		bottom: aBottom
]

{ #category : 'comparing' }
GtPdfiRect >> = anObject [
	^self class = anObject class and: [self asArray = anObject asArray]
]

{ #category : 'areas' }
GtPdfiRect >> asArea [
	^GtPdfiArea rects: (Array with: self)
]

{ #category : 'accessing' }
GtPdfiRect >> asArray [
	^Array
		with: left
		with: top
		with: right
		with: bottom
]

{ #category : 'accessing' }
GtPdfiRect >> bottom [
	^bottom
]

{ #category : 'areas' }
GtPdfiRect >> containsPoint: aPoint [
	^(aPoint x between: left and: right)
		and: [aPoint y between: top and: bottom]
]

{ #category : 'comparing' }
GtPdfiRect >> hash [
	^self asArray hash
]

{ #category : 'accessing' }
GtPdfiRect >> height [
	^bottom - top
]

{ #category : 'testing' }
GtPdfiRect >> isPresent [
	^true
]

{ #category : 'accessing' }
GtPdfiRect >> left [
	^left
]

{ #category : 'converting' }
GtPdfiRect >> normalized [
	^GtPdfiRect
		left: (left min: right)
		top: (top min: bottom)
		right: (left max: right)
		bottom: (top max: bottom)
]

{ #category : 'views' }
GtPdfiRect >> outlineElementColor: aColor [
	^(BlElement new)
		relocate: left @ top;
		size: (self width max: 1) @ (self height max: 1);
		border: (BlBorder paint: aColor width: 1);
		background: (aColor alpha: 0.08)
]

{ #category : 'printing' }
GtPdfiRect >> printOn: aStream [
	aStream nextPut: $[.
	self asArray do: [:each | aStream print: each] separatedBy: [aStream space].
	aStream nextPut: $]
]

{ #category : 'accessing' }
GtPdfiRect >> right [
	^right
]

{ #category : 'initialization' }
GtPdfiRect >> setLeft: aLeft top: aTop right: aRight bottom: aBottom [
	left := aLeft.
	top := aTop.
	right := aRight.
	bottom := aBottom
]

{ #category : 'accessing' }
GtPdfiRect >> top [
	^top
]

{ #category : 'converting' }
GtPdfiRect >> transformedBy: aMatrix [
	| corners xs ys |
	corners := (Array
				with: left @ top
				with: right @ top
				with: right @ bottom
				with: left @ bottom) collect: [:each | aMatrix transform: each].
	xs := corners collect: [:each | each x].
	ys := corners collect: [:each | each y].
	^GtPdfiRect
		left: xs min
		top: ys min
		right: xs max
		bottom: ys max
]

{ #category : 'accessing' }
GtPdfiRect >> width [
	^right - left
]
