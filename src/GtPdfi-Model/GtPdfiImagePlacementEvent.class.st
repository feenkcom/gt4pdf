"
I am the abstract event of an image placed on the page, with its transformation matrix, the bounding box of the transformed unit square and the image width and height in samples. My area is that box; subclasses are images, image masks and clip image masks.
"
Class {
	#name : 'GtPdfiImagePlacementEvent',
	#superclass : 'GtPdfiEvent',
	#instVars : [
		'ctm',
		'bbox',
		'width',
		'height'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'areas' }
GtPdfiImagePlacementEvent >> areaWithin: aPageBounds [
	^bbox asArea
]

{ #category : 'accessing' }
GtPdfiImagePlacementEvent >> bbox [
	^bbox
]

{ #category : 'accessing' }
GtPdfiImagePlacementEvent >> ctm [
	^ctm
]

{ #category : 'accessing' }
GtPdfiImagePlacementEvent >> details [
	^width printString , 'x' , height printString , ' samples'
]

{ #category : 'views' }
GtPdfiImagePlacementEvent >> drawOn: aContainer bounds: aRect [
	aContainer addChild: (bbox outlineElementColor: Color brown)
]

{ #category : 'views' }
GtPdfiImagePlacementEvent >> geometryItems [
	^super geometryItems , 
			{'CTM' -> ctm.
			'Width' -> width.
			'Height' -> height}
]

{ #category : 'accessing' }
GtPdfiImagePlacementEvent >> height [
	^height
]

{ #category : 'initialization' }
GtPdfiImagePlacementEvent >> setCtm: aMatrix bbox: aRect width: aWidth height: aHeight [
	ctm := aMatrix.
	bbox := aRect.
	width := aWidth.
	height := aHeight
]

{ #category : 'accessing' }
GtPdfiImagePlacementEvent >> width [
	^width
]
