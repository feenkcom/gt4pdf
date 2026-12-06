"
I am a quadratic segment of a glyph contour, with its control point.
"
Class {
	#name : 'GtPdfwGlyphQuadraticSegment',
	#superclass : 'GtPdfwGlyphSegment',
	#instVars : [
		'control'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphQuadraticSegment class >> control: aControlPoint end: anEndPoint [
	^self new setControl: aControlPoint end: anEndPoint
]

{ #category : 'drawing' }
GtPdfwGlyphQuadraticSegment >> addTo: aPathBuilder [
	aPathBuilder curveVia: control to: end
]

{ #category : 'accessing' }
GtPdfwGlyphQuadraticSegment >> control [
	^control
]

{ #category : 'accessing' }
GtPdfwGlyphQuadraticSegment >> description [
	^'quadratic via ' , control printString , ' to ' , end printString
]

{ #category : 'accessing' }
GtPdfwGlyphQuadraticSegment >> points [
	^
	{control.
	end}
]

{ #category : 'initialization' }
GtPdfwGlyphQuadraticSegment >> setControl: aControlPoint end: anEndPoint [
	control := aControlPoint.
	end := anEndPoint
]

{ #category : 'transforming' }
GtPdfwGlyphQuadraticSegment >> transformedBy: aMatrix [
	^self class control: (aMatrix transform: control)
		end: (aMatrix transform: end)
]
