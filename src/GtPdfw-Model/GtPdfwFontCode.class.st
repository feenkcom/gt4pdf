"
I am one code of a font resource: the glyph and text it stands for and the index of the first command that used it.
"
Class {
	#name : 'GtPdfwFontCode',
	#superclass : 'Object',
	#instVars : [
		'code',
		'glyph',
		'text',
		'firstCommandIndex'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFontCode class >> code: aCode glyph: aGlyph text: aString firstCommandIndex: anInteger [
	^self new
		setCode: aCode
		glyph: aGlyph
		text: aString
		firstCommandIndex: anInteger
]

{ #category : 'accessing' }
GtPdfwFontCode >> code [
	^code
]

{ #category : 'accessing' }
GtPdfwFontCode >> firstCommandIndex [
	^firstCommandIndex
]

{ #category : 'accessing' }
GtPdfwFontCode >> glyph [
	^glyph
]

{ #category : 'printing' }
GtPdfwFontCode >> printOn: aStream [
	aStream
		nextPutAll: 'code ';
		print: code;
		nextPutAll: ' glyph ';
		print: glyph;
		space;
		nextPutAll: (GtPdfwDescriptionText quoted: text)
]

{ #category : 'initialization' }
GtPdfwFontCode >> setCode: aCode glyph: aGlyph text: aString firstCommandIndex: anInteger [
	code := aCode.
	glyph := aGlyph.
	text := aString.
	firstCommandIndex := anInteger
]

{ #category : 'accessing' }
GtPdfwFontCode >> text [
	^text
]
