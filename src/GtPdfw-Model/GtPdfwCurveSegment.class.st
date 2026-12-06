"
I add a cubic Bezier curve to an end point through two control points (operator c).
"
Class {
	#name : 'GtPdfwCurveSegment',
	#superclass : 'GtPdfwPathSegment',
	#instVars : [
		'endPoint',
		'control1',
		'control2'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwCurveSegment class >> to: anEndPoint via: aControl1 and: aControl2 [
	^self new setEndPoint: anEndPoint control1: aControl1 control2: aControl2
]

{ #category : 'previewing' }
GtPdfwCurveSegment >> addToSpartaPath: aPathBuilder [
	"Sparta's cubic curve takes the end point last"
	aPathBuilder
		curveVia: control1 asFloatPoint
		and: control2 asFloatPoint
		to: endPoint asFloatPoint
]

{ #category : 'accessing' }
GtPdfwCurveSegment >> control1 [
	^control1
]

{ #category : 'accessing' }
GtPdfwCurveSegment >> control2 [
	^control2
]

{ #category : 'accessing' }
GtPdfwCurveSegment >> coordinates [
	"WRITER.md §W6.4: the control points, then the end point"
	^
	{control1 x.
	control1 y.
	control2 x.
	control2 y.
	endPoint x.
	endPoint y}
]

{ #category : 'accessing' }
GtPdfwCurveSegment >> endPoint [
	^endPoint
]

{ #category : 'accessing' }
GtPdfwCurveSegment >> operator [
	^'c'
]

{ #category : 'accessing' }
GtPdfwCurveSegment >> points [
	^
	{control1.
	control2.
	endPoint}
]

{ #category : 'initialization' }
GtPdfwCurveSegment >> setEndPoint: anEndPoint control1: aControl1 control2: aControl2 [
	endPoint := anEndPoint.
	control1 := aControl1.
	control2 := aControl2
]
