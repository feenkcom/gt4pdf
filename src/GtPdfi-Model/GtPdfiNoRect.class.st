"
I am an absent rectangle, such as a missing /Rect, /BBox or bounding box. I am not present, answer 0 for every coordinate and size, an empty array, a GtPdfiNoArea as area and myself when normalized or transformed, and draw an empty outline.
"
Class {
	#name : 'GtPdfiNoRect',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'areas' }
GtPdfiNoRect >> asArea [
	^GtPdfiNoArea new
]

{ #category : 'accessing' }
GtPdfiNoRect >> asArray [
	^#()
]

{ #category : 'accessing' }
GtPdfiNoRect >> bottom [
	^0
]

{ #category : 'accessing' }
GtPdfiNoRect >> height [
	^0
]

{ #category : 'testing' }
GtPdfiNoRect >> isPresent [
	^false
]

{ #category : 'accessing' }
GtPdfiNoRect >> left [
	^0
]

{ #category : 'converting' }
GtPdfiNoRect >> normalized [
	^self
]

{ #category : 'views' }
GtPdfiNoRect >> outlineElementColor: aColor [
	^BlElement new size: 0 @ 0
]

{ #category : 'printing' }
GtPdfiNoRect >> printOn: aStream [
	aStream nextPutAll: 'none'
]

{ #category : 'accessing' }
GtPdfiNoRect >> right [
	^0
]

{ #category : 'accessing' }
GtPdfiNoRect >> top [
	^0
]

{ #category : 'converting' }
GtPdfiNoRect >> transformedBy: aMatrix [
	^self
]

{ #category : 'accessing' }
GtPdfiNoRect >> width [
	^0
]
