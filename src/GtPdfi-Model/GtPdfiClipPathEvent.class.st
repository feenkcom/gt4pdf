"
I represent a clipPath call recorded by the backend: a path that becomes the clip, with its bounding box and the even-odd flag. My unit kind is clipPath.
"
Class {
	#name : 'GtPdfiClipPathEvent',
	#superclass : 'GtPdfiPathEvent',
	#instVars : [
		'evenOdd'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiClipPathEvent class >> evenOdd: aBoolean path: aPath bbox: aRect [
	^(self new setPath: aPath bbox: aRect) setEvenOdd: aBoolean
]

{ #category : 'accessing' }
GtPdfiClipPathEvent >> evenOdd [
	^evenOdd
]

{ #category : 'views' }
GtPdfiClipPathEvent >> geometryItems [
	^super geometryItems , {'Even-odd' -> evenOdd}
]

{ #category : 'accessing' }
GtPdfiClipPathEvent >> kindName [
	^'clipPath'
]

{ #category : 'initialization' }
GtPdfiClipPathEvent >> setEvenOdd: aBoolean [
	evenOdd := aBoolean
]

{ #category : 'attribution' }
GtPdfiClipPathEvent >> unitKind [
	^GtPdfiUnitKind clipPath
]
