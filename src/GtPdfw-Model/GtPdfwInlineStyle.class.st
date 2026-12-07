"
I am the value an inline run draws with: a face, a font size, a colour and a background (a Color or a GtPdfwNoBackground). I measure characters exactly and make the text commands of a fragment.
"
Class {
	#name : 'GtPdfwInlineStyle',
	#superclass : 'Object',
	#instVars : [
		'face',
		'size',
		'color',
		'background'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwInlineStyle class >> face: aFace size: aNumber color: aColor [
	^self
		face: aFace
		size: aNumber
		color: aColor
		background: GtPdfwNoBackground new
]

{ #category : 'instance creation' }
GtPdfwInlineStyle class >> face: aFace size: aNumber color: aColor background: aColorOrNoBackground [
	^self new
		setFace: aFace
		size: aNumber
		color: aColor
		background: aColorOrNoBackground
]

{ #category : 'commands' }
GtPdfwInlineStyle >> addBackgroundOver: aRectangle to: aCollection origin: anOrigin [
	"A transparent background, or none, draws nothing"
	background isTransparent ifTrue: [^self].
	aCollection
		add: ((GtPdfwFillCommand
				path: (GtPdfwPath rectangle: aRectangle)
				color: background
				rule: GtPdfwNonZeroRule new) withOrigin: anOrigin)
]

{ #category : 'measuring' }
GtPdfwInlineStyle >> ascent [
	"WRITER.md §W8.3: hhea ascender / unitsPerEm × size"
	^face ascender * size / 1000
]

{ #category : 'accessing' }
GtPdfwInlineStyle >> background [
	^background
]

{ #category : 'measuring' }
GtPdfwInlineStyle >> baselineAt: aTop height: aHeight [
	"WRITER.md §W8.3: top + (height - size) / 2 + ascent"
	^aTop + ((aHeight - size) / 2) + self ascent
]

{ #category : 'accessing' }
GtPdfwInlineStyle >> color [
	^color
]

{ #category : 'measuring' }
GtPdfwInlineStyle >> cut: aString toWidth: aNumber [
	"WRITER.md §W8.5, §W8.7: one line (a chapter title in the header or the table of contents), cut after the last character that fits together with the ellipsis"
	| line ellipsis count |
	line := self singleLineOf: aString.
	(self widthOfString: line) <= aNumber ifTrue: [^line].
	ellipsis := String with: (Character value: 16r2026).
	count := line size.
	
	[count > 0 and: 
			[(self widthOfString: (line first: count)) + (self widthOfString: ellipsis)
				> aNumber]]
			whileTrue: [count := count - 1].
	^(line first: count) , ellipsis
]

{ #category : 'accessing' }
GtPdfwInlineStyle >> face [
	^face
]

{ #category : 'accessing' }
GtPdfwInlineStyle >> fontSize [
	^size
]

{ #category : 'commands' }
GtPdfwInlineStyle >> glyphRunFor: aString [
	^face glyphRunFor: aString size: size
]

{ #category : 'printing' }
GtPdfwInlineStyle >> printOn: aStream [
	aStream
		nextPutAll: face postScriptName;
		space;
		nextPutAll: (GtPdfwDescriptionText real: size)
]

{ #category : 'initialization' }
GtPdfwInlineStyle >> setFace: aFace size: aNumber color: aColor background: aColorOrNoBackground [
	face := aFace.
	size := aNumber.
	color := aColor.
	background := aColorOrNoBackground
]

{ #category : 'measuring' }
GtPdfwInlineStyle >> singleLineOf: aString [
	"As the line breaker treats a title on its page (WRITER.md §W8.3), but on one line: line ends and tabs become a space, other characters below U+0020 are dropped"
	^aString select: 
			[:each |
			each asInteger >= 16r20
				or: [each = Character tab or: [each = Character cr or: [each = Character lf]]]]
		thenCollect: 
			[:each |
			each asInteger < 16r20 ifTrue: [Character space] ifFalse: [each]]
]

{ #category : 'commands' }
GtPdfwInlineStyle >> textCommand: aString at: aPoint origin: anOrigin [
	^(GtPdfwTextCommand
		glyphRun: (self glyphRunFor: aString)
		at: aPoint
		color: color) withOrigin: anOrigin
]

{ #category : 'measuring' }
GtPdfwInlineStyle >> widthOf: aCharacter [
	"WRITER.md §W8.1: widths are the whole thousandths of §W7.2 × size / 1000"
	^(face widthOfGlyph: (face glyphOf: aCharacter)) * size / 1000
]

{ #category : 'measuring' }
GtPdfwInlineStyle >> widthOfString: aString [
	^aString inject: 0 into: [:sum :each | sum + (self widthOf: each)]
]

{ #category : 'copying' }
GtPdfwInlineStyle >> withColor: aColor [
	^GtPdfwInlineStyle
		face: face
		size: size
		color: aColor
		background: background
]

{ #category : 'copying' }
GtPdfwInlineStyle >> withFace: aFace [
	^GtPdfwInlineStyle
		face: aFace
		size: size
		color: color
		background: background
]
