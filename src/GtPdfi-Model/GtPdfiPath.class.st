"
I am a path as the rendering backend reported it in a page dump event: a sequence of path elements (moveTo, lineTo, curveTo, closePath). I answer it as an SVG path string for drawing.
"
Class {
	#name : 'GtPdfiPath',
	#superclass : 'Object',
	#instVars : [
		'elements'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPath class >> elements: aCollection [
	^self new setElements: aCollection
]

{ #category : 'accessing' }
GtPdfiPath >> elements [
	^elements
]

{ #category : 'testing' }
GtPdfiPath >> isEmpty [
	^elements isEmpty
]

{ #category : 'printing' }
GtPdfiPath >> printOn: aStream [
	aStream
		nextPutAll: 'path (';
		print: elements size;
		nextPutAll: ' elements)'
]

{ #category : 'initialization' }
GtPdfiPath >> setElements: aCollection [
	elements := aCollection asArray
]

{ #category : 'accessing' }
GtPdfiPath >> svgPathString [
	^' ' join: (elements collect: [:each | each svgCommand])
]
