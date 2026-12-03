"
I am one pair of an expected unit and the actual unit GtPdfiAttribution matched to it. My owner is the owner of the expected unit, and I add the glyph use of the pair to the per-font counts.
"
Class {
	#name : 'GtPdfiUnitMatch',
	#superclass : 'Object',
	#instVars : [
		'expected',
		'actual'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiUnitMatch class >> expected: anExpectedUnit actual: anActualUnit [
	^self new setExpected: anExpectedUnit actual: anActualUnit
]

{ #category : 'accessing' }
GtPdfiUnitMatch >> actual [
	^actual
]

{ #category : 'glyphs' }
GtPdfiUnitMatch >> addGlyphUseFor: aFont to: aDictionary [
	actual glyph addGlyphUseOf: expected for: aFont to: aDictionary
]

{ #category : 'accessing' }
GtPdfiUnitMatch >> expected [
	^expected
]

{ #category : 'views' }
GtPdfiUnitMatch >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Rendered unit' -> actual.
			'Expected unit' -> expected.
			'Owner' -> self owner.
			'Event' -> actual event.
			'Area' -> actual area}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which rendered unit is matched to which expected unit, and which operation owns it?';
		yourself
]

{ #category : 'accessing' }
GtPdfiUnitMatch >> owner [
	^expected owner
]

{ #category : 'printing' }
GtPdfiUnitMatch >> printOn: aStream [
	aStream
		print: actual;
		nextPutAll: ' <- ';
		print: expected owner
]

{ #category : 'initialization' }
GtPdfiUnitMatch >> setExpected: anExpectedUnit actual: anActualUnit [
	expected := anExpectedUnit.
	actual := anActualUnit
]
