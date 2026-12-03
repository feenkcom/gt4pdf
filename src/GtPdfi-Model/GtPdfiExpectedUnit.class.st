"
I represent a unit that the content of a source is expected to make the backend render, with its GtPdfiUnitKind and its owner, the operation or source that produces it. GtPdfiAttribution matches me against the actual units.
"
Class {
	#name : 'GtPdfiExpectedUnit',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'owner'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiExpectedUnit class >> kind: aUnitKind owner: anOwner [
	^self new setKind: aUnitKind owner: anOwner
]

{ #category : 'glyphs' }
GtPdfiExpectedUnit >> addGlyphUseOf: aGlyph for: aFont to: aDictionary [
]

{ #category : 'agreement' }
GtPdfiExpectedUnit >> addTextComparisonOf: anActualUnit to: aTextAgreement [
]

{ #category : 'accessing' }
GtPdfiExpectedUnit >> description [
	^kind name
]

{ #category : 'views' }
GtPdfiExpectedUnit >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self summaryItems]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What kind of unit is expected here, and which operation or source owns it?';
		yourself
]

{ #category : 'accessing' }
GtPdfiExpectedUnit >> kind [
	^kind
]

{ #category : 'accessing' }
GtPdfiExpectedUnit >> owner [
	^owner
]

{ #category : 'printing' }
GtPdfiExpectedUnit >> printOn: aStream [
	aStream
		nextPutAll: self description;
		nextPutAll: ' expected from ';
		print: owner
]

{ #category : 'initialization' }
GtPdfiExpectedUnit >> setKind: aUnitKind owner: anOwner [
	kind := aUnitKind.
	owner := anOwner
]

{ #category : 'views' }
GtPdfiExpectedUnit >> summaryItems [
	^
	{'Kind' -> kind.
	'Owner' -> owner}
]
