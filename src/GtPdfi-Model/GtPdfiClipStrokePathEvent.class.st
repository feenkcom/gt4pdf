"
I represent a clipStrokePath call recorded by the backend: a path whose stroke becomes the clip, with its bounding box and line width. My unit kind is clipStrokePath.
"
Class {
	#name : 'GtPdfiClipStrokePathEvent',
	#superclass : 'GtPdfiPathEvent',
	#instVars : [
		'lineWidth'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiClipStrokePathEvent class >> path: aPath bbox: aRect lineWidth: aNumber [
	^(self new setPath: aPath bbox: aRect) setLineWidth: aNumber
]

{ #category : 'views' }
GtPdfiClipStrokePathEvent >> geometryItems [
	^super geometryItems , {'Line width' -> lineWidth}
]

{ #category : 'accessing' }
GtPdfiClipStrokePathEvent >> kindName [
	^'clipStrokePath'
]

{ #category : 'accessing' }
GtPdfiClipStrokePathEvent >> lineWidth [
	^lineWidth
]

{ #category : 'initialization' }
GtPdfiClipStrokePathEvent >> setLineWidth: aNumber [
	lineWidth := aNumber
]

{ #category : 'attribution' }
GtPdfiClipStrokePathEvent >> unitKind [
	^GtPdfiUnitKind clipStrokePath
]
