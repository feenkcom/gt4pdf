"
I am the fill mode of a text event read from a page dump; each glyph of such an event becomes an actual unit of kind glyph:fill.
"
Class {
	#name : 'GtPdfiFillTextMode',
	#superclass : 'GtPdfiTextMode',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiFillTextMode >> name [
	^'fill'
]

{ #category : 'attribution' }
GtPdfiFillTextMode >> unitKind [
	^GtPdfiUnitKind glyphFill
]
