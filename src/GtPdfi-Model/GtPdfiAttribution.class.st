"
I align the expected units and the actual units of one GtPdfiSourceRendering with a Myers diff on their unit kinds. I answer the matches as GtPdfiUnitMatch, the unattributed actual units, the unrendered expected units, and the owner of each matched actual unit.
"
Class {
	#name : 'GtPdfiAttribution',
	#superclass : 'Object',
	#instVars : [
		'sourceRendering',
		'expected',
		'actual',
		'matches',
		'unattributed',
		'unrendered',
		'owners'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiAttribution class >> sourceRendering: aSourceRendering expected: anExpectedCollection actual: anActualCollection [
	^self new
		setSourceRendering: aSourceRendering
		expected: anExpectedCollection
		actual: anActualCollection
]

{ #category : 'accessing' }
GtPdfiAttribution >> actual [
	^actual
]

{ #category : 'accessing' }
GtPdfiAttribution >> expected [
	^expected
]

{ #category : 'views' }
GtPdfiAttribution >> gtEventsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		actualUnits: [actual]
		of: self
		on: aView
		title: 'Events'
		priority: 20)
		question: 'Which units did the backend render for this source, and which operation owns each of them?';
		yourself
]

{ #category : 'views' }
GtPdfiAttribution >> gtMatchedPairsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		matches: [matches]
		on: aView
		title: 'Matched pairs'
		priority: 25)
		question: 'Which rendered unit is matched to which expected unit, and who owns it?';
		yourself
]

{ #category : 'views' }
GtPdfiAttribution >> gtRasterFor: aView [
	<gtView>
	^(aView forward)
		title: 'Raster';
		question: 'What does the page of this attribution look like as rendered by the backend?';
		priority: 15;
		object: [sourceRendering rendering page];
		view: #gtRasterFor:
]

{ #category : 'views' }
GtPdfiAttribution >> gtUnattributedFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		actualUnits: [unattributed]
		of: self
		on: aView
		title: 'Unattributed'
		priority: 30)
		question: 'Which rendered units of this source could not be attributed to an operation?';
		yourself
]

{ #category : 'views' }
GtPdfiAttribution >> gtUnrenderedFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		expectedUnits: [unrendered]
		on: aView
		title: 'Unrendered'
		priority: 35)
		question: 'Which expected units of this source did the backend not render?';
		yourself
]

{ #category : 'accessing' }
GtPdfiAttribution >> isOwnerKnownOf: anActualUnit [
	^owners includesKey: anActualUnit
]

{ #category : 'accessing' }
GtPdfiAttribution >> matches [
	^matches
]

{ #category : 'accessing' }
GtPdfiAttribution >> ownerOf: anActualUnit [
	^owners at: anActualUnit ifAbsent: [GtPdfiNoOwner new]
]

{ #category : 'printing' }
GtPdfiAttribution >> printOn: aStream [
	aStream
		nextPutAll: 'attribution: ';
		print: matches size;
		nextPutAll: ' matched, ';
		print: unattributed size;
		nextPutAll: ' unattributed, ';
		print: unrendered size;
		nextPutAll: ' unrendered'
]

{ #category : 'initialization' }
GtPdfiAttribution >> setSourceRendering: aSourceRendering expected: anExpectedCollection actual: anActualCollection [
	"INSTRUCTIONS §7.5: Myers on the two sequences of unit kinds"
	| matchedExpected matchedActual |
	sourceRendering := aSourceRendering.
	expected := anExpectedCollection asArray.
	actual := anActualCollection asArray.
	matches := (GtPdfiMyers from: (expected collect: [:each | each kind])
				to: (actual collect: [:each | each kind])) matchedPairs
				collect: 
					[:each |
					GtPdfiUnitMatch expected: (expected at: each key)
						actual: (actual at: each value)].
	matchedExpected := IdentitySet
				withAll: (matches collect: [:each | each expected]).
	matchedActual := IdentitySet
				withAll: (matches collect: [:each | each actual]).
	unattributed := actual reject: [:each | matchedActual includes: each].
	unrendered := expected reject: [:each | matchedExpected includes: each].
	owners := IdentityDictionary new.
	matches do: [:each | owners at: each actual put: each owner]
]

{ #category : 'accessing' }
GtPdfiAttribution >> sourceRendering [
	^sourceRendering
]

{ #category : 'accessing' }
GtPdfiAttribution >> unattributed [
	^unattributed
]

{ #category : 'accessing' }
GtPdfiAttribution >> unrendered [
	^unrendered
]
