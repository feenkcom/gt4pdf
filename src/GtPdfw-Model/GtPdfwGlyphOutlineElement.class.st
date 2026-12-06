"
I draw a glyph outline on a Sparta canvas, scaled by the units per em, with the baseline at three quarters of my height; the Glyphs views show me in a grid.
"
Class {
	#name : 'GtPdfwGlyphOutlineElement',
	#superclass : 'BlElement',
	#instVars : [
		'outline',
		'unitsPerEm'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphOutlineElement class >> outline: aGlyphOutline unitsPerEm: anInteger [
	^self new setOutline: aGlyphOutline unitsPerEm: anInteger
]

{ #category : 'drawing' }
GtPdfwGlyphOutlineElement >> drawOnSpartaCanvas: aCanvas [
	super drawOnSpartaCanvas: aCanvas.
	outline isEmpty ifFalse: [self drawOutlineOn: aCanvas]
]

{ #category : 'drawing' }
GtPdfwGlyphOutlineElement >> drawOutlineOn: aCanvas [
	"Font units are y up; the element is y down, with the baseline at three quarters of its height"
	| scale |
	scale := self height * 0.6 / unitsPerEm.
	aCanvas transform by: 
			[:aTransform |
			aTransform
				translateBy: (self width / 2 - (outline bounds center x * scale))
							@ (self height * 0.75);
				scaleBy: scale @ scale negated]
		during: 
			[(aCanvas fill)
				paint: Color black;
				path: (outline pathOn: aCanvas);
				draw]
]

{ #category : 'accessing' }
GtPdfwGlyphOutlineElement >> outline [
	^outline
]

{ #category : 'initialization' }
GtPdfwGlyphOutlineElement >> setOutline: aGlyphOutline unitsPerEm: anInteger [
	outline := aGlyphOutline.
	unitsPerEm := anInteger.
	self
		size: 44 @ 52;
		margin: (BlInsets all: 2);
		background: Color white;
		border: (BlBorder paint: (Color gray: 0.85) width: 1)
]
