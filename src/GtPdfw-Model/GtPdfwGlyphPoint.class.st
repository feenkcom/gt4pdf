"
I am one point of a simple TrueType glyph while it is turned into contours: a point in font units and whether it is on the curve.
"
Class {
	#name : 'GtPdfwGlyphPoint',
	#superclass : 'Object',
	#instVars : [
		'point',
		'isOnCurve'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphPoint class >> point: aPoint isOnCurve: aBoolean [
	^self new setPoint: aPoint isOnCurve: aBoolean
]

{ #category : 'accessing' }
GtPdfwGlyphPoint >> isOnCurve [
	^isOnCurve
]

{ #category : 'accessing' }
GtPdfwGlyphPoint >> point [
	^point
]

{ #category : 'printing' }
GtPdfwGlyphPoint >> printOn: aStream [
	aStream
		print: point;
		nextPutAll: (isOnCurve ifTrue: [' on'] ifFalse: [' off'])
]

{ #category : 'initialization' }
GtPdfwGlyphPoint >> setPoint: aPoint isOnCurve: aBoolean [
	point := aPoint.
	isOnCurve := aBoolean
]
