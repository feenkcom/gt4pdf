"
I am the command that shows a glyph run at a baseline origin in a colour; the PDF target writes it as a BT ... ET block with codes of a font resource.
"
Class {
	#name : 'GtPdfwTextCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'glyphRun',
		'position',
		'color'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTextCommand class >> glyphRun: aGlyphRun at: aPoint color: aColor [
	^self new setGlyphRun: aGlyphRun position: aPoint color: aColor
]

{ #category : 'accessing' }
GtPdfwTextCommand >> bounds [
	^glyphRun boundsAt: position
]

{ #category : 'accessing' }
GtPdfwTextCommand >> color [
	^color
]

{ #category : 'accessing' }
GtPdfwTextCommand >> colorDescription [
	"WRITER.md §W6.2: opaque black is left out"
	^(color red = 0
		and: [color green = 0 and: [color blue = 0 and: [color alpha = 1]]])
			ifTrue: ['']
			ifFalse: 
				[' ' , (GtPdfwDescriptionText rgbOf: color)
					, (GtPdfwDescriptionText alphaPartOf: color)]
]

{ #category : 'accessing' }
GtPdfwTextCommand >> description [
	"WRITER.md §W6.2: the colour is described only when it is not black"
	^'text ' , (GtPdfwDescriptionText quoted: glyphRun string) , ' '
		, glyphRun face postScriptName , ' '
		, (GtPdfwDescriptionText real: glyphRun fontSize) , ' at '
		, (GtPdfwDescriptionText reals: 
					{position x.
					position y})
			, self colorDescription
]

{ #category : 'executing' }
GtPdfwTextCommand >> executeOn: aTarget [
	aTarget executeText: self
]

{ #category : 'accessing' }
GtPdfwTextCommand >> glyphRun [
	^glyphRun
]

{ #category : 'accessing' }
GtPdfwTextCommand >> glyphTexts [
	^glyphRun texts
]

{ #category : 'testing' }
GtPdfwTextCommand >> isContent [
	^true
]

{ #category : 'accessing' }
GtPdfwTextCommand >> position [
	^position
]

{ #category : 'previewing' }
GtPdfwTextCommand >> previewOn: aPreviewPainter [
	aPreviewPainter drawText: self
]

{ #category : 'initialization' }
GtPdfwTextCommand >> setGlyphRun: aGlyphRun position: aPoint color: aColor [
	glyphRun := aGlyphRun.
	position := aPoint.
	color := aColor
]
