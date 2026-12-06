"
I add a whole rectangle as a subpath (operator re).
"
Class {
	#name : 'GtPdfwRectangleSegment',
	#superclass : 'GtPdfwPathSegment',
	#instVars : [
		'rectangle'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwRectangleSegment class >> rectangle: aRectangle [
	^self new setRectangle: aRectangle
]

{ #category : 'previewing' }
GtPdfwRectangleSegment >> addToSpartaPath: aPathBuilder [
	aPathBuilder
		moveTo: rectangle origin asFloatPoint;
		lineTo: (rectangle corner x @ rectangle origin y) asFloatPoint;
		lineTo: rectangle corner asFloatPoint;
		lineTo: (rectangle origin x @ rectangle corner y) asFloatPoint;
		close
]

{ #category : 'accessing' }
GtPdfwRectangleSegment >> coordinates [
	^
	{rectangle origin x.
	rectangle origin y.
	rectangle width.
	rectangle height}
]

{ #category : 'testing' }
GtPdfwRectangleSegment >> isRectangle [
	^true
]

{ #category : 'accessing' }
GtPdfwRectangleSegment >> operator [
	^'re'
]

{ #category : 'accessing' }
GtPdfwRectangleSegment >> points [
	^
	{rectangle origin.
	rectangle corner}
]

{ #category : 'accessing' }
GtPdfwRectangleSegment >> rectangle [
	^rectangle
]

{ #category : 'initialization' }
GtPdfwRectangleSegment >> setRectangle: aRectangle [
	rectangle := aRectangle
]

{ #category : 'testing' }
GtPdfwRectangleSegment >> startsSubpath [
	^true
]
