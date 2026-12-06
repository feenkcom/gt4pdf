"
I am one point of a simple TrueType glyph while it is turned into contours: a point in font units and whether it is on the curve.
"
Class {
	#name : 'GtPdfwOutlinePoint',
	#superclass : 'Object',
	#instVars : [
		'point',
		'isOnCurve'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwOutlinePoint class >> point: aPoint isOnCurve: aBoolean [
	^self new setPoint: aPoint isOnCurve: aBoolean
]

{ #category : 'accessing' }
GtPdfwOutlinePoint >> isOnCurve [
	^isOnCurve
]

{ #category : 'accessing' }
GtPdfwOutlinePoint >> point [
	^point
]

{ #category : 'printing' }
GtPdfwOutlinePoint >> printOn: aStream [
	aStream
		print: point;
		nextPutAll: (isOnCurve ifTrue: [' on'] ifFalse: [' off'])
]

{ #category : 'initialization' }
GtPdfwOutlinePoint >> setPoint: aPoint isOnCurve: aBoolean [
	point := aPoint.
	isOnCurve := aBoolean
]
