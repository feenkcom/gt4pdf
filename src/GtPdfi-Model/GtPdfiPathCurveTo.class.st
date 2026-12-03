"
I am the curveTo element of a dumped path, written as the SVG command C with its points.
"
Class {
	#name : 'GtPdfiPathCurveTo',
	#superclass : 'GtPdfiPathElement',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPathCurveTo >> operationName [
	^'curveTo'
]

{ #category : 'accessing' }
GtPdfiPathCurveTo >> svgLetter [
	^'C'
]
