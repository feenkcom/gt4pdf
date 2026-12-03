"
I am the moveTo element of a dumped path, written as the SVG command M with its point.
"
Class {
	#name : 'GtPdfiPathMoveTo',
	#superclass : 'GtPdfiPathElement',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPathMoveTo >> operationName [
	^'moveTo'
]

{ #category : 'accessing' }
GtPdfiPathMoveTo >> svgLetter [
	^'M'
]
