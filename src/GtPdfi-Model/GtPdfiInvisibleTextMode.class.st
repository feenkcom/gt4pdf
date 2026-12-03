"
I am the invisible mode of a text event read from a page dump; each glyph of such an event becomes an actual unit of kind glyph:invisible.
"
Class {
	#name : 'GtPdfiInvisibleTextMode',
	#superclass : 'GtPdfiTextMode',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiInvisibleTextMode >> name [
	^'invisible'
]

{ #category : 'attribution' }
GtPdfiInvisibleTextMode >> unitKind [
	^GtPdfiUnitKind glyphInvisible
]
