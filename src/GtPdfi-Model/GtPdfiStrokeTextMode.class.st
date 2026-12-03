"
I am the stroke mode of a text event read from a page dump; each glyph of such an event becomes an actual unit of kind glyph:stroke.
"
Class {
	#name : 'GtPdfiStrokeTextMode',
	#superclass : 'GtPdfiTextMode',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiStrokeTextMode >> name [
	^'stroke'
]

{ #category : 'attribution' }
GtPdfiStrokeTextMode >> unitKind [
	^GtPdfiUnitKind glyphStroke
]
