"
I am the abstract policy of a face for characters without a glyph (not mapped by the cmap, or outside the coverage): I give such a character's glyph entry, its advance for the layout, and whether its text command records a missing glyph.
"
Class {
	#name : 'GtPdfwMissingGlyphPolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'glyph runs' }
GtPdfwMissingGlyphPolicy >> advanceIn: aFace [
	self subclassResponsibility
]

{ #category : 'glyph runs' }
GtPdfwMissingGlyphPolicy >> entryFor: aCharacter of: aFace missing: aCollection [
	"Answer the glyph entry of aCharacter, which aFace's cmap does not map; add aCharacter to aCollection when its text command must record a missing glyph"
	self subclassResponsibility
]
