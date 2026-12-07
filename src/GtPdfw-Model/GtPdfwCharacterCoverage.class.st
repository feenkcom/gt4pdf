"
I am the abstract coverage of a font face: the characters the face shows (WRITER.md §W7.2). A character outside the coverage has no glyph, as if the cmap did not map it.
"
Class {
	#name : 'GtPdfwCharacterCoverage',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'testing' }
GtPdfwCharacterCoverage >> includes: aCharacter [
	self subclassResponsibility
]
