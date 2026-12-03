"
I am the lineTo element of a dumped path, written as the SVG command L with its point.
"
Class {
	#name : 'GtPdfiPathLineTo',
	#superclass : 'GtPdfiPathElement',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPathLineTo >> operationName [
	^'lineTo'
]

{ #category : 'accessing' }
GtPdfiPathLineTo >> svgLetter [
	^'L'
]
