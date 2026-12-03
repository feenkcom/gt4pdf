"
I am the abstract backend event of a path, with the path segments and the bounding box the backend reported; the box is also my area. Subclasses are fill, stroke, clip and clip stroke path events.
"
Class {
	#name : 'GtPdfiPathEvent',
	#superclass : 'GtPdfiEvent',
	#instVars : [
		'path',
		'bbox'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'areas' }
GtPdfiPathEvent >> areaWithin: aPageBounds [
	^bbox asArea
]

{ #category : 'accessing' }
GtPdfiPathEvent >> bbox [
	^bbox
]

{ #category : 'views' }
GtPdfiPathEvent >> geometryItems [
	^super geometryItems , {'Path' -> path svgPathString}
]

{ #category : 'accessing' }
GtPdfiPathEvent >> path [
	^path
]

{ #category : 'initialization' }
GtPdfiPathEvent >> setPath: aPath bbox: aRect [
	path := aPath.
	bbox := aRect
]
