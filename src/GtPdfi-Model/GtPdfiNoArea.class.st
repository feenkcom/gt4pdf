"
I am an empty area. I have no rectangles, contain no point and answer myself as my bounding area, so code that combines or draws areas needs no nil checks; a rendered picture with no area shows its canvas uncropped.
"
Class {
	#name : 'GtPdfiNoArea',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'areas' }
GtPdfiNoArea >> boundingArea [
	^self
]

{ #category : 'areas' }
GtPdfiNoArea >> bounds [
	^GtPdfiNoRect new
]

{ #category : 'areas' }
GtPdfiNoArea >> containsPoint: aPoint [
	^false
]

{ #category : 'drawing' }
GtPdfiNoArea >> crop: aCanvas in: aRenderedPicture [
	^aRenderedPicture uncropped: aCanvas
]

{ #category : 'testing' }
GtPdfiNoArea >> isEmpty [
	^true
]

{ #category : 'printing' }
GtPdfiNoArea >> printOn: aStream [
	aStream nextPutAll: 'no area'
]

{ #category : 'accessing' }
GtPdfiNoArea >> rects [
	^#()
]

{ #category : 'areas' }
GtPdfiNoArea >> union: anArea [
	^anArea
]

{ #category : 'areas' }
GtPdfiNoArea >> unionWithArea: anArea [
	^anArea
]

{ #category : 'drawing' }
GtPdfiNoArea >> zoom: aCanvas in: aRenderedPicture [
	^aRenderedPicture zoomToPage: aCanvas
]
