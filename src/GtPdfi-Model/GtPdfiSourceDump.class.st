"
I am the backend's dump of one rendered source of a page: its kind (page contents, annotation or widget), object number, /Annots index, annotation type, appearance stream object number, the operator names the backend reported and the recorded events, which give the actual units.
"
Class {
	#name : 'GtPdfiSourceDump',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'objectNum',
		'annotsIndex',
		'annotationType',
		'appearanceObjectNum',
		'operatorNames',
		'events'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiSourceDump class >> kind: aKindString objectNum: aNumber annotsIndex: anIndex annotationType: aType appearanceObjectNum: anObjectNumber operatorNames: aCollection events: anotherCollection [
	^self new
		setKind: aKindString
		objectNum: aNumber
		annotsIndex: anIndex
		annotationType: aType
		appearanceObjectNum: anObjectNumber
		operatorNames: aCollection
		events: anotherCollection
]

{ #category : 'attribution' }
GtPdfiSourceDump >> actualUnitsWithin: aPageBounds [
	"INSTRUCTIONS §7.5: a text event gives one unit per glyph, a popClip marker a popClip, other markers nothing"
	| units |
	units := OrderedCollection new.
	events do: [:each | each addActualUnitsTo: units within: aPageBounds].
	^units asArray
]

{ #category : 'accessing' }
GtPdfiSourceDump >> annotationType [
	^annotationType
]

{ #category : 'accessing' }
GtPdfiSourceDump >> annotsIndex [
	^annotsIndex
]

{ #category : 'accessing' }
GtPdfiSourceDump >> appearanceObjectNum [
	^appearanceObjectNum
]

{ #category : 'accessing' }
GtPdfiSourceDump >> eventCounts [
	| counts |
	counts := Dictionary new.
	events
		do: [:each | counts at: each factKey put: (counts at: each factKey ifAbsent: [0]) + 1].
	^counts
]

{ #category : 'accessing' }
GtPdfiSourceDump >> events [
	^events
]

{ #category : 'accessing' }
GtPdfiSourceDump >> glyphs [
	^events flatCollect: [:each | each glyphs]
]

{ #category : 'views' }
GtPdfiSourceDump >> gtEventsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		events: [events]
		on: aView
		priority: 20)
		question: 'Which drawing events did the backend report for this source?';
		yourself
]

{ #category : 'views' }
GtPdfiSourceDump >> gtOperatorNamesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Operator names';
		question: 'Which content stream operators did the backend report for this source, in order?';
		priority: 30;
		items: [operatorNames withIndexCollect: [:each :index | index -> each]];
		column: 'Index'
			text: [:each | (each key - 1) printString]
			width: 50;
		column: 'Operator' text: [:each | each value]
]

{ #category : 'views' }
GtPdfiSourceDump >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Kind' -> kind.
			'Object number' -> objectNum.
			'Annots index' -> annotsIndex.
			'Annotation type' -> annotationType.
			'Appearance object number' -> appearanceObjectNum.
			'Operator names' -> operatorNames size.
			'Events' -> events size.
			'Glyphs' -> self glyphs size}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What kind of source is this, which object is it, and how many operators, events and glyphs does it have?';
		yourself
]

{ #category : 'testing' }
GtPdfiSourceDump >> isPageContents [
	^kind = 'pageContents'
]

{ #category : 'accessing' }
GtPdfiSourceDump >> kind [
	^kind
]

{ #category : 'accessing' }
GtPdfiSourceDump >> objectNum [
	^objectNum
]

{ #category : 'accessing' }
GtPdfiSourceDump >> operatorNames [
	^operatorNames
]

{ #category : 'printing' }
GtPdfiSourceDump >> printOn: aStream [
	aStream
		nextPutAll: kind;
		nextPutAll: ' (object ';
		print: objectNum;
		nextPutAll: ', ';
		print: events size;
		nextPutAll: ' events)'
]

{ #category : 'initialization' }
GtPdfiSourceDump >> setKind: aKindString objectNum: aNumber annotsIndex: anIndex annotationType: aType appearanceObjectNum: anObjectNumber operatorNames: aCollection events: anotherCollection [
	kind := aKindString.
	objectNum := aNumber.
	annotsIndex := anIndex.
	annotationType := aType.
	appearanceObjectNum := anObjectNumber.
	operatorNames := aCollection asArray.
	events := anotherCollection asArray
]
