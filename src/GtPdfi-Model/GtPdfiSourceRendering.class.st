"
I pair one source dump with the page contents or annotation it renders: I hold the expected units of the rendered object, the actual units of the events, their GtPdfiAttribution and my findings, about unattributed and unrendered units and those the rendered object adds. The events of the source dump adopt me when I am created.
"
Class {
	#name : 'GtPdfiSourceRendering',
	#superclass : 'Object',
	#instVars : [
		'rendering',
		'sourceDump',
		'rendered',
		'expectedUnits',
		'actualUnits',
		'attribution',
		'findings'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiSourceRendering class >> rendering: aRendering sourceDump: aSourceDump rendered: anObject [
	^self new
		setRendering: aRendering
		sourceDump: aSourceDump
		rendered: anObject
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> actualUnits [
	^actualUnits
]

{ #category : 'findings' }
GtPdfiSourceRendering >> addAttributionFindings [
	"INSTRUCTIONS §7.5: one finding per source, with the count"
	attribution unattributed ifNotEmpty: 
			[:units |
			findings add: (GtPdfiUnattributedEventsFinding
						subject: self
						range: GtPdfiNoRange new
						description: units size printString , ' rendered units of ' , self title
								, ' are not attributed to an operation')].
	attribution unrendered ifNotEmpty: 
			[:units |
			findings add: (GtPdfiUnrenderedOperationsFinding
						subject: self
						range: GtPdfiNoRange new
						description: units size printString , ' expected units of ' , self title
								, ' were not rendered by the backend')]
]

{ #category : 'findings' }
GtPdfiSourceRendering >> addFinding: aFinding [
	findings add: aFinding
]

{ #category : 'findings' }
GtPdfiSourceRendering >> addFindingsTo: aDocument [
	findings do: [:each | aDocument addFinding: each]
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> attribution [
	^attribution
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> expectedUnits [
	^expectedUnits
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> findings [
	^findings
]

{ #category : 'views' }
GtPdfiSourceRendering >> gtEventsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Events';
		question: 'Which units did the backend render for this source, and which operation owns each of them?';
		priority: 20;
		object: [attribution];
		view: #gtEventsFor:
]

{ #category : 'views' }
GtPdfiSourceRendering >> gtFindingsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		findings: [findings]
		on: aView
		priority: 40)
		question: 'Which findings did attributing the rendering of this source produce?';
		yourself
]

{ #category : 'views' }
GtPdfiSourceRendering >> gtMatchedPairsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Matched pairs';
		question: 'Which rendered units of this source are matched to which expected units?';
		priority: 25;
		object: [attribution];
		view: #gtMatchedPairsFor:
]

{ #category : 'views' }
GtPdfiSourceRendering >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Source dump' -> sourceDump.
			'Rendered object' -> rendered.
			'Rendering' -> rendering.
			'Expected units' -> expectedUnits size.
			'Rendered units' -> actualUnits size.
			'Attribution' -> attribution.
			'Findings' -> findings size}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which source dump and rendered object does this rendering compare, and how many expected and rendered units does it have?';
		yourself
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> matches [
	^attribution matches
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> ownerOf: anActualUnit [
	^attribution ownerOf: anActualUnit
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> ownersOfUnits: aCollection [
	| result |
	result := OrderedCollection new.
	aCollection do: 
			[:each |
			| owner |
			owner := self ownerOf: each.
			(result anySatisfy: [:found | found == owner])
				ifFalse: [result add: owner]].
	^result asArray
]

{ #category : 'printing' }
GtPdfiSourceRendering >> printOn: aStream [
	aStream
		nextPutAll: self title;
		nextPutAll: ' rendering (';
		print: attribution matches size;
		nextPut: $/;
		print: actualUnits size;
		nextPutAll: ' units attributed)'
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> rendered [
	^rendered
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> rendering [
	^rendering
]

{ #category : 'initialization' }
GtPdfiSourceRendering >> setRendering: aRendering sourceDump: aSourceDump rendered: anObject [
	"Events and glyphs are adopted once, as values adopt their owner"
	rendering := aRendering.
	sourceDump := aSourceDump.
	rendered := anObject.
	findings := OrderedCollection new.
	expectedUnits := (anObject expectedUnitsFor: self) asArray.
	actualUnits := aSourceDump actualUnitsWithin: aRendering bounds.
	attribution := GtPdfiAttribution
				sourceRendering: self
				expected: expectedUnits
				actual: actualUnits.
	self addAttributionFindings.
	anObject addRenderingFindingsOf: self to: findings.
	aSourceDump events do: [:each | each adoptRendering: self]
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> sourceDump [
	^sourceDump
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> title [
	^sourceDump kind , ' ' , sourceDump objectNum printString
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> unitsOfEvent: anEvent [
	^actualUnits select: [:each | each event == anEvent]
]

{ #category : 'accessing' }
GtPdfiSourceRendering >> unitsOfGlyph: aGlyph [
	^actualUnits select: [:each | each glyph == aGlyph]
]
