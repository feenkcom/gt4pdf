"
I am the clip mode of a text event read from a page dump; each glyph of such an event becomes an actual unit of kind glyph:clip.
"
Class {
	#name : 'GtPdfiClipTextMode',
	#superclass : 'GtPdfiTextMode',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiClipTextMode >> name [
	^'clip'
]

{ #category : 'attribution' }
GtPdfiClipTextMode >> unitKind [
	^GtPdfiUnitKind glyphClip
]
