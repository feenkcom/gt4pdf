"
I represent a fillImage call recorded by the backend: an image painted with alpha, with its transformation matrix, bounding box and sample size. My unit kind is image.
"
Class {
	#name : 'GtPdfiImageEvent',
	#superclass : 'GtPdfiImagePlacementEvent',
	#instVars : [
		'alpha'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiImageEvent class >> ctm: aMatrix bbox: aRect width: aWidth height: aHeight alpha: anAlpha [
	^(self new
		setCtm: aMatrix
		bbox: aRect
		width: aWidth
		height: aHeight) setAlpha: anAlpha
]

{ #category : 'accessing' }
GtPdfiImageEvent >> alpha [
	^alpha
]

{ #category : 'views' }
GtPdfiImageEvent >> geometryItems [
	^super geometryItems , {'Alpha' -> alpha}
]

{ #category : 'accessing' }
GtPdfiImageEvent >> kindName [
	^'image'
]

{ #category : 'initialization' }
GtPdfiImageEvent >> setAlpha: anAlpha [
	alpha := anAlpha
]

{ #category : 'attribution' }
GtPdfiImageEvent >> unitKind [
	^GtPdfiUnitKind image
]
