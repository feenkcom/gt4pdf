"
I am the font of a page builder before a font is set; text then raises a GtPdfwCommandError.
"
Class {
	#name : 'GtPdfwNoFontChoice',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'glyph runs' }
GtPdfwNoFontChoice >> glyphRunFor: aString [
	"WRITER.md §W6.5: text without a font is misuse"
	^GtPdfwCommandError signalFor: GtPdfwNoCommand new
		reason: 'no font is set for the text '
				, (GtPdfwDescriptionText quoted: aString)
]

{ #category : 'printing' }
GtPdfwNoFontChoice >> printOn: aStream [
	aStream nextPutAll: 'no font'
]
