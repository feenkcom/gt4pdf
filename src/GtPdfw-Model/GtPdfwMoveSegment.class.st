"
I begin a new subpath at a point (operator m).
"
Class {
	#name : 'GtPdfwMoveSegment',
	#superclass : 'GtPdfwPathSegment',
	#instVars : [
		'point'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwMoveSegment class >> point: aPoint [
	^self new setPoint: aPoint
]

{ #category : 'previewing' }
GtPdfwMoveSegment >> addToSpartaPath: aPathBuilder [
	aPathBuilder moveTo: point asFloatPoint
]

{ #category : 'accessing' }
GtPdfwMoveSegment >> coordinates [
	^
	{point x.
	point y}
]

{ #category : 'accessing' }
GtPdfwMoveSegment >> operator [
	^'m'
]

{ #category : 'accessing' }
GtPdfwMoveSegment >> point [
	^point
]

{ #category : 'accessing' }
GtPdfwMoveSegment >> points [
	^{point}
]

{ #category : 'initialization' }
GtPdfwMoveSegment >> setPoint: aPoint [
	point := aPoint
]

{ #category : 'testing' }
GtPdfwMoveSegment >> startsSubpath [
	^true
]
