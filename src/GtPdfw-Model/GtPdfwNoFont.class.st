"
I am the font of a page builder before a font is set; text then raises a GtPdfwCommandError.
"
Class {
	#name : 'GtPdfwNoFont',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'glyph runs' }
GtPdfwNoFont >> glyphRunFor: aString [
	"WRITER.md §W6.5: text without a font is misuse"
	^GtPdfwCommandError signalFor: GtPdfwNoCommand new
		reason: 'no font is set for the text '
				, (GtPdfwDescriptionText quoted: aString)
]

{ #category : 'printing' }
GtPdfwNoFont >> printOn: aStream [
	aStream nextPutAll: 'no font'
]
