"
I am a glyph with a negative gid in a MuPDF page dump: MuPDF reports one for every extra character of a code that /ToUnicode maps to several characters. I continue the previous glyph, so I add no actual unit and my area is empty.
"
Class {
	#name : 'GtPdfiCharacterContinuation',
	#superclass : 'GtPdfiGlyph',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiCharacterContinuation >> addActualUnitOf: aTextEvent kind: aUnitKind to: aCollection [
	"§7.5: MuPDF adds a gid -1 glyph for every extra character of a code that /ToUnicode maps to several characters; it continues the previous glyph and is not a unit"
]

{ #category : 'areas' }
GtPdfiCharacterContinuation >> area [
	^GtPdfiNoArea new
]

{ #category : 'testing' }
GtPdfiCharacterContinuation >> isCharacterContinuation [
	^true
]

{ #category : 'printing' }
GtPdfiCharacterContinuation >> printOn: aStream [
	aStream
		nextPutAll: 'character continuation ';
		nextPut: self character;
		nextPutAll: ' at ';
		print: origin
]
