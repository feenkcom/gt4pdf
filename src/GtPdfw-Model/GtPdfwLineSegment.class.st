"
I add a straight line to a point (operator l).
"
Class {
	#name : 'GtPdfwLineSegment',
	#superclass : 'GtPdfwPathSegment',
	#instVars : [
		'point'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLineSegment class >> point: aPoint [
	^self new setPoint: aPoint
]

{ #category : 'previewing' }
GtPdfwLineSegment >> addToSpartaPath: aPathBuilder [
	aPathBuilder lineTo: point asFloatPoint
]

{ #category : 'accessing' }
GtPdfwLineSegment >> coordinates [
	^
	{point x.
	point y}
]

{ #category : 'accessing' }
GtPdfwLineSegment >> operator [
	^'l'
]

{ #category : 'accessing' }
GtPdfwLineSegment >> point [
	^point
]

{ #category : 'accessing' }
GtPdfwLineSegment >> points [
	^{point}
]

{ #category : 'initialization' }
GtPdfwLineSegment >> setPoint: aPoint [
	point := aPoint
]
