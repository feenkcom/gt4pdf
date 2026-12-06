"
I am the abstract segment of a glyph contour, ending at a point in font units.
"
Class {
	#name : 'GtPdfwGlyphSegment',
	#superclass : 'Object',
	#instVars : [
		'end'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'drawing' }
GtPdfwGlyphSegment >> addTo: aPathBuilder [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwGlyphSegment >> description [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwGlyphSegment >> end [
	^end
]

{ #category : 'accessing' }
GtPdfwGlyphSegment >> points [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwGlyphSegment >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'transforming' }
GtPdfwGlyphSegment >> transformedBy: aMatrix [
	self subclassResponsibility
]
