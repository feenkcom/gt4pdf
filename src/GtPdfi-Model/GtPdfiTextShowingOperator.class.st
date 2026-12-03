"
I am the family of text showing operators: Tj, TJ, the single-quote and the double-quote operator. I answer the strings an operation shows, those of its last operand, and add its glyphs to the GtPdfiExpectedUnitWalk; my operations are GtPdfiTextShowingOperation instances.
"
Class {
	#name : 'GtPdfiTextShowingOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiTextShowingOperator class >> familyName [
	^'text showing'
]

{ #category : 'vocabulary' }
GtPdfiTextShowingOperator class >> operators [
	"INSTRUCTIONS §4.3: the backend never reports the double-quote operator"
	^
	{GtPdfiShowTextOperator
		name: 'Tj'
		description: 'show a string'
		operands: 'string'.
	GtPdfiShowTextOperator
		name: 'TJ'
		description: 'show strings with individual glyph positioning'
		operands: 'array'.
	GtPdfiNextLineShowTextOperator
		name: (String with: $')
		description: 'move to the next line and show a string'
		operands: 'string'.
	GtPdfiNextLineShowTextWithSpacingOperator
		name: (String with: $")
		description: 'set word and character spacing, move to the next line and show a string'
		operands: 'wordSpacing charSpacing string'
		blockRole: GtPdfiNoBlockRole new
		reportedNames: #()}
]

{ #category : 'attribution' }
GtPdfiTextShowingOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk addGlyphsOf: anOperation
]

{ #category : 'operation types' }
GtPdfiTextShowingOperator >> operationClass [
	^GtPdfiTextShowingOperation
]

{ #category : 'content' }
GtPdfiTextShowingOperator >> shownStringsOf: anOperation [
	"PDF 32000-1 §9.4.3: every text-showing operator shows the strings of its last operand (for TJ the strings in its array)"
	| strings |
	strings := OrderedCollection new.
	anOperation operands
		ifNotEmpty: [:items | items last addStringsTo: strings].
	^strings asArray
]
