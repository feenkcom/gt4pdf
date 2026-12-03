"
I am an absent glyph, answered for a shown character or an expected unit that has no rendered glyph and for the units of non-text events. I am not present, my area is a GtPdfiNoArea, my descriptions are empty, characterOr: answers its default and I add no glyph use.
"
Class {
	#name : 'GtPdfiNoGlyph',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'glyphs' }
GtPdfiNoGlyph >> addGlyphUseOf: anExpectedUnit for: aFont to: aDictionary [
]

{ #category : 'printing' }
GtPdfiNoGlyph >> advanceDescription [
	^''
]

{ #category : 'accessing' }
GtPdfiNoGlyph >> area [
	^GtPdfiNoArea new
]

{ #category : 'accessing' }
GtPdfiNoGlyph >> characterOr: aCharacter [
	^aCharacter
]

{ #category : 'printing' }
GtPdfiNoGlyph >> gidDescription [
	^''
]

{ #category : 'views' }
GtPdfiNoGlyph >> gtGeometryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'No glyph: the backend rendered no glyph for this code (the unit is unrendered), or the page has no rendering because the document has no backend layer.'
		on: aView
		title: 'Geometry'
		priority: 10)
		question: 'Why is there no glyph for this unit?';
		yourself
]

{ #category : 'testing' }
GtPdfiNoGlyph >> isPresent [
	^false
]

{ #category : 'printing' }
GtPdfiNoGlyph >> originXDescription [
	^''
]

{ #category : 'printing' }
GtPdfiNoGlyph >> originYDescription [
	^''
]

{ #category : 'printing' }
GtPdfiNoGlyph >> printDetailOn: aStream [
]

{ #category : 'printing' }
GtPdfiNoGlyph >> printOn: aStream [
	aStream nextPutAll: 'no glyph'
]

{ #category : 'accessing' }
GtPdfiNoGlyph >> textOrigin [
	^'none'
]

{ #category : 'printing' }
GtPdfiNoGlyph >> unicodeDescription [
	^''
]
