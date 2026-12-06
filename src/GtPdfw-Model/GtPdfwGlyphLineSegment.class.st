"
I am a straight segment of a glyph contour.
"
Class {
	#name : 'GtPdfwGlyphLineSegment',
	#superclass : 'GtPdfwGlyphSegment',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphLineSegment class >> end: aPoint [
	^self new setEnd: aPoint
]

{ #category : 'drawing' }
GtPdfwGlyphLineSegment >> addTo: aPathBuilder [
	aPathBuilder lineTo: end
]

{ #category : 'accessing' }
GtPdfwGlyphLineSegment >> description [
	^'line to ' , end printString
]

{ #category : 'accessing' }
GtPdfwGlyphLineSegment >> points [
	^{end}
]

{ #category : 'initialization' }
GtPdfwGlyphLineSegment >> setEnd: aPoint [
	end := aPoint
]

{ #category : 'transforming' }
GtPdfwGlyphLineSegment >> transformedBy: aMatrix [
	^self class end: (aMatrix transform: end)
]
