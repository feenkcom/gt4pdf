"
I am the outline of a glyph in font units: contours of line and quadratic segments, with composite glyphs flattened. The preview and the Glyphs views draw me.
"
Class {
	#name : 'GtPdfwGlyphOutline',
	#superclass : 'Object',
	#instVars : [
		'glyph',
		'contours'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphOutline class >> glyph: aGlyphIndex contours: anArray [
	^self new setGlyph: aGlyphIndex contours: anArray
]

{ #category : 'accessing' }
GtPdfwGlyphOutline >> bounds [
	^self isEmpty
		ifTrue: [0 @ 0 corner: 0 @ 0]
		ifFalse: [Rectangle encompassing: self points]
]

{ #category : 'accessing' }
GtPdfwGlyphOutline >> contours [
	^contours
]

{ #category : 'accessing' }
GtPdfwGlyphOutline >> glyph [
	^glyph
]

{ #category : 'views' }
GtPdfwGlyphOutline >> gtContoursFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Contours';
		question: 'Of which contours and segments, in font units, is this glyph made?';
		priority: 20;
		items: [contours];
		column: 'Start' text: [:each | each start printString];
		column: 'Segments' text: [:each | each segments size]
]

{ #category : 'views' }
GtPdfwGlyphOutline >> gtOutlineFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Outline';
		question: 'What does this glyph look like?';
		priority: 10;
		stencil: 
				[(GtPdfwGlyphOutlineElement outline: self
					unitsPerEm: ((self bounds width max: self bounds height) max: 1) * 5 / 4)
					size: 300 @ 300;
					yourself]
]

{ #category : 'testing' }
GtPdfwGlyphOutline >> isEmpty [
	^contours isEmpty
]

{ #category : 'drawing' }
GtPdfwGlyphOutline >> pathOn: aCanvas [
	| builder |
	builder := aCanvas path.
	contours do: [:each | each addTo: builder].
	^builder finish
]

{ #category : 'accessing' }
GtPdfwGlyphOutline >> points [
	^contours flatCollect: [:each | each points]
]

{ #category : 'printing' }
GtPdfwGlyphOutline >> printOn: aStream [
	aStream
		nextPutAll: 'outline of glyph ';
		print: glyph;
		nextPutAll: ', ';
		print: contours size;
		nextPutAll: ' contours'
]

{ #category : 'initialization' }
GtPdfwGlyphOutline >> setGlyph: aGlyphIndex contours: anArray [
	glyph := aGlyphIndex.
	contours := anArray asArray
]

{ #category : 'transforming' }
GtPdfwGlyphOutline >> transformedBy: aMatrix [
	^self class glyph: glyph
		contours: (contours collect: [:each | each transformedBy: aMatrix])
]
