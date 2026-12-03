"
I walk the operations of one content source and append the units they are expected to produce: fill and stroke paths, clips, glyphs collected in text runs and emitted once per paint of the run render mode, one popClip per counted clip at each Q and at the end of the source, and invoked forms or annotation appearances framed by a clipPath and a popClip.
"
Class {
	#name : 'GtPdfiExpectedUnitWalk',
	#superclass : 'Object',
	#instVars : [
		'source',
		'sourceRendering',
		'units',
		'clipCounters',
		'hasPendingClip',
		'invocations',
		'textRun',
		'textRunMode'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiExpectedUnitWalk class >> source: aContentSource sourceRendering: aSourceRendering units: aCollection [
	^self new
		setSource: aContentSource
		sourceRendering: aSourceRendering
		units: aCollection
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> add: aUnitKind owner: anOwner [
	units add: (GtPdfiExpectedUnit kind: aUnitKind owner: anOwner)
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> addFormInvocationOf: anOperation [
	"INSTRUCTIONS §7.5: a Do that phase 2 did not expand gives nothing"
	(invocations at: anOperation ifAbsent: [GtPdfiNoFormInvocation new])
		addExpectedUnitsTo: self
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> addGlyphsOf: anOperation [
	"INSTRUCTIONS §7.5: one glyph per code of every shown string, collected in the current text run; a different render mode ends the run"
	| state |
	state := anOperation stateBefore.
	(textRun notEmpty and: [textRunMode ~= state renderMode])
		ifTrue: [self endTextRun].
	textRunMode := state renderMode.
	anOperation shownStrings do: 
			[:string |
			(state font codespace codesOf: string bytes) do: 
					[:code |
					textRun add: (GtPdfiExpectedGlyphUnit
								kind: GtPdfiUnitKind glyphFill
								owner: anOperation
								font: state font
								code: code)]]
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> addInvocationOf: aContentSource ownedBy: anOwner [
	"INSTRUCTIONS §7.5: an invoked form or appearance is clipped by its box: clipPath, its units, popClip"
	self add: GtPdfiUnitKind clipPath owner: anOwner.
	(GtPdfiExpectedUnitWalk
		source: aContentSource
		sourceRendering: sourceRendering
		units: units) walk.
	self add: GtPdfiUnitKind popClip owner: anOwner
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> countClip [
	clipCounters addLast: clipCounters removeLast + 1
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> endText [
	self endTextRun
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> endTextRun [
	"INSTRUCTIONS §7.5: an ended run gives its glyphs once per paint of its render mode; a run with a clip paint is one text clip"
	| paints |
	textRun isEmpty ifTrue: [^self].
	paints := GtPdfiUnitKind glyphPaintsForRenderMode: textRunMode.
	paints
		do: [:paint | textRun do: [:each | units add: (each copyWithKind: paint)]].
	(paints includes: GtPdfiUnitKind glyphClip) ifTrue: [self countClip].
	textRun := OrderedCollection new
]

{ #category : 'walking' }
GtPdfiExpectedUnitWalk >> keepsTextRun: anOperation [
	"INSTRUCTIONS §7.5: MuPDF 1.25 ends its text run before every other operator (f15)"
	^#('Tj' 'TJ' '''' '"' 'Td' 'TD' 'Tm' 'T*' 'Tc' 'Tw' 'Tz' 'TL' 'Tf' 'Ts' 'Tr' 'q' 'i')
		includes: anOperation operator name
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> markClip [
	hasPendingClip := true
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> paint: anOperation fills: aFillsBoolean strokes: aStrokesBoolean [
	aFillsBoolean
		ifTrue: [self add: GtPdfiUnitKind fillPath owner: anOperation].
	aStrokesBoolean
		ifTrue: [self add: GtPdfiUnitKind strokePath owner: anOperation].
	hasPendingClip
		ifTrue: 
			[self add: GtPdfiUnitKind clipPath owner: anOperation.
			self countClip.
			hasPendingClip := false]
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> restore: anOperation [
	"INSTRUCTIONS §7.5: a Q with no matching q (only the base counter left) expects nothing"
	clipCounters size > 1
		ifTrue: 
			[clipCounters removeLast
				timesRepeat: [self add: GtPdfiUnitKind popClip owner: anOperation]]
]

{ #category : 'units' }
GtPdfiExpectedUnitWalk >> save [
	clipCounters addLast: 0
]

{ #category : 'initialization' }
GtPdfiExpectedUnitWalk >> setSource: aContentSource sourceRendering: aSourceRendering units: aCollection [
	"INSTRUCTIONS §7.5: one clip counter per q level, starting with one"
	source := aContentSource.
	sourceRendering := aSourceRendering.
	units := aCollection.
	clipCounters := OrderedCollection with: 0.
	hasPendingClip := false.
	textRun := OrderedCollection new.
	textRunMode := 0.
	invocations := IdentityDictionary new.
	aContentSource formInvocations
		do: [:each | invocations at: each operation put: each]
]

{ #category : 'walking' }
GtPdfiExpectedUnitWalk >> walk [
	"INSTRUCTIONS §7.5: at the end of the source, one popClip per clip still counted on any level, owned by the source"
	source operations do: 
			[:each |
			(self keepsTextRun: each) ifFalse: [self endTextRun].
			each operator addExpectedUnitsOf: each to: self].
	self endTextRun.
	(clipCounters inject: 0 into: [:sum :each | sum + each])
		timesRepeat: [self add: GtPdfiUnitKind popClip owner: source]
]
