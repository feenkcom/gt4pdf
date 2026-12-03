"
I am an abstract element of a dumped path, holding its points. Subclasses name the backend operation (moveTo, lineTo, curveTo, closePath) and the SVG command letter used to write me in an SVG path string.
"
Class {
	#name : 'GtPdfiPathElement',
	#superclass : 'Object',
	#instVars : [
		'points'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPathElement class >> points: aCollection [
	^self new setPoints: aCollection
]

{ #category : 'accessing' }
GtPdfiPathElement >> operationName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiPathElement >> points [
	^points
]

{ #category : 'printing' }
GtPdfiPathElement >> printOn: aStream [
	aStream nextPutAll: self operationName.
	points do: 
			[:each |
			aStream
				space;
				print: each]
]

{ #category : 'initialization' }
GtPdfiPathElement >> setPoints: aCollection [
	points := aCollection asArray
]

{ #category : 'accessing' }
GtPdfiPathElement >> svgCommand [
	^String streamContents: 
			[:stream |
			stream nextPutAll: self svgLetter.
			points do: 
					[:each |
					stream
						space;
						nextPutAll: (each x asFloat printShowingDecimalPlaces: 3);
						space;
						nextPutAll: (each y asFloat printShowingDecimalPlaces: 3)]]
]

{ #category : 'accessing' }
GtPdfiPathElement >> svgLetter [
	^self subclassResponsibility
]
