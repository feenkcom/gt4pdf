"
I represent a clipImageMask call recorded by the backend: an image mask used as a clip, with its transformation matrix, bounding box and sample size. My unit kind is clipImageMask.
"
Class {
	#name : 'GtPdfiClipImageMaskEvent',
	#superclass : 'GtPdfiImagePlacementEvent',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiClipImageMaskEvent class >> ctm: aMatrix bbox: aRect width: aWidth height: aHeight [
	^self new
		setCtm: aMatrix
		bbox: aRect
		width: aWidth
		height: aHeight
]

{ #category : 'accessing' }
GtPdfiClipImageMaskEvent >> kindName [
	^'clipImageMask'
]

{ #category : 'attribution' }
GtPdfiClipImageMaskEvent >> unitKind [
	^GtPdfiUnitKind clipImageMask
]
