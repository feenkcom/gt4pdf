"
I am the closePath element of a dumped path, written as the SVG command Z.
"
Class {
	#name : 'GtPdfiPathClose',
	#superclass : 'GtPdfiPathElement',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPathClose >> operationName [
	^'closePath'
]

{ #category : 'accessing' }
GtPdfiPathClose >> svgLetter [
	^'Z'
]
