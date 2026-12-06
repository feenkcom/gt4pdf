"
I am one closed contour of a glyph outline: a start point and line and quadratic segments.
"
Class {
	#name : 'GtPdfwGlyphContour',
	#superclass : 'Object',
	#instVars : [
		'start',
		'segments'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphContour class >> points: aCollectionOfOutlinePoints [
	"WRITER.md §W7.7: a contour that starts off-curve starts at its last point when that one is on-curve, otherwise at the midpoint of the last and the first"
	| first last |
	first := aCollectionOfOutlinePoints first.
	last := aCollectionOfOutlinePoints last.
	^first isOnCurve
		ifTrue: 
			[self start: first point through: aCollectionOfOutlinePoints allButFirst]
		ifFalse: 
			[last isOnCurve
				ifTrue: 
					[self start: last point through: aCollectionOfOutlinePoints allButLast]
				ifFalse: 
					[self start: (first point + last point) / 2
						through: aCollectionOfOutlinePoints]]
]

{ #category : 'instance creation' }
GtPdfwGlyphContour class >> start: aPoint segments: anArray [
	^self new setStart: aPoint segments: anArray
]

{ #category : 'instance creation' }
GtPdfwGlyphContour class >> start: aPoint through: aCollectionOfOutlinePoints [
	"TrueType glyf: an on-curve point is implied midway between two consecutive off-curve points; the contour closes at its start"
	| segments controls |
	segments := OrderedCollection new.
	controls := OrderedCollection new.
	(aCollectionOfOutlinePoints asArray
		copyWith: (GtPdfwOutlinePoint point: aPoint isOnCurve: true)) do: 
				[:each |
				each isOnCurve
					ifTrue: 
						[segments add: (controls isEmpty
									ifTrue: [GtPdfwGlyphLineSegment end: each point]
									ifFalse: 
										[GtPdfwGlyphQuadraticSegment control: controls removeFirst end: each point])]
					ifFalse: 
						[controls isEmpty
							ifFalse: 
								[| control |
								control := controls removeFirst.
								segments add: (GtPdfwGlyphQuadraticSegment control: control
											end: (control + each point) / 2)].
						controls add: each point]].
	^self start: aPoint segments: segments asArray
]

{ #category : 'drawing' }
GtPdfwGlyphContour >> addTo: aPathBuilder [
	aPathBuilder moveTo: start.
	segments do: [:each | each addTo: aPathBuilder].
	aPathBuilder close
]

{ #category : 'accessing' }
GtPdfwGlyphContour >> points [
	^{start} , (segments flatCollect: [:each | each points])
]

{ #category : 'printing' }
GtPdfwGlyphContour >> printOn: aStream [
	aStream
		nextPutAll: 'contour from ';
		print: start;
		nextPutAll: ', ';
		print: segments size;
		nextPutAll: ' segments'
]

{ #category : 'accessing' }
GtPdfwGlyphContour >> segments [
	^segments
]

{ #category : 'initialization' }
GtPdfwGlyphContour >> setStart: aPoint segments: anArray [
	start := aPoint.
	segments := anArray
]

{ #category : 'accessing' }
GtPdfwGlyphContour >> start [
	^start
]

{ #category : 'transforming' }
GtPdfwGlyphContour >> transformedBy: aMatrix [
	^self class start: (aMatrix transform: start)
		segments: (segments collect: [:each | each transformedBy: aMatrix])
]
