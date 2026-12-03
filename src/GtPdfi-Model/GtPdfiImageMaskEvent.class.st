"
I represent a fillImageMask call recorded by the backend: an image mask painted with a colour in a colour space and alpha, with its transformation matrix, bounding box and sample size. My unit kind is imageMask.
"
Class {
	#name : 'GtPdfiImageMaskEvent',
	#superclass : 'GtPdfiImagePlacementEvent',
	#instVars : [
		'colorSpace',
		'color',
		'alpha'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiImageMaskEvent class >> ctm: aMatrix bbox: aRect width: aWidth height: aHeight colorSpace: aColorSpace color: aColor alpha: anAlpha [
	^(self new
		setCtm: aMatrix
		bbox: aRect
		width: aWidth
		height: aHeight) setColorSpace: aColorSpace color: aColor alpha: anAlpha
]

{ #category : 'accessing' }
GtPdfiImageMaskEvent >> alpha [
	^alpha
]

{ #category : 'accessing' }
GtPdfiImageMaskEvent >> color [
	^color
]

{ #category : 'accessing' }
GtPdfiImageMaskEvent >> colorSpace [
	^colorSpace
]

{ #category : 'views' }
GtPdfiImageMaskEvent >> geometryItems [
	^super geometryItems , 
			{'Colour space' -> colorSpace.
			'Colour' -> color.
			'Alpha' -> alpha}
]

{ #category : 'accessing' }
GtPdfiImageMaskEvent >> kindName [
	^'imageMask'
]

{ #category : 'initialization' }
GtPdfiImageMaskEvent >> setColorSpace: aColorSpace color: aColor alpha: anAlpha [
	colorSpace := aColorSpace.
	color := aColor.
	alpha := anAlpha
]

{ #category : 'attribution' }
GtPdfiImageMaskEvent >> unitKind [
	^GtPdfiUnitKind imageMask
]
