"
I am the clipStroke mode of a text event read from a page dump; each glyph of such an event becomes an actual unit of kind glyph:clipStroke.
"
Class {
	#name : 'GtPdfiClipStrokeTextMode',
	#superclass : 'GtPdfiTextMode',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiClipStrokeTextMode >> name [
	^'clipStroke'
]

{ #category : 'attribution' }
GtPdfiClipStrokeTextMode >> unitKind [
	^GtPdfiUnitKind glyphClipStroke
]
