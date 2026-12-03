"
I represent one unit the backend rendered: its GtPdfiUnitKind, the event it comes from, its glyph (GtPdfiNoGlyph for events without text) and its area. Events create me; GtPdfiAttribution matches me to an expected unit.
"
Class {
	#name : 'GtPdfiActualUnit',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'event',
		'glyph',
		'area'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiActualUnit class >> kind: aUnitKind event: anEvent glyph: aGlyph area: anArea [
	^self new
		setKind: aUnitKind
		event: anEvent
		glyph: aGlyph
		area: anArea
]

{ #category : 'accessing' }
GtPdfiActualUnit >> area [
	^area
]

{ #category : 'accessing' }
GtPdfiActualUnit >> backendText [
	^event textOfGlyph: glyph
]

{ #category : 'accessing' }
GtPdfiActualUnit >> event [
	^event
]

{ #category : 'accessing' }
GtPdfiActualUnit >> glyph [
	^glyph
]

{ #category : 'views' }
GtPdfiActualUnit >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Kind' -> kind.
			'Event' -> event.
			'Glyph' -> glyph.
			'Area' -> area.
			'Owner' -> (event sourceRendering ownerOf: self).
			'Source rendering' -> event sourceRendering}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What kind, event, glyph and area does this rendered unit have, and which operation owns it?';
		yourself
]

{ #category : 'accessing' }
GtPdfiActualUnit >> kind [
	^kind
]

{ #category : 'printing' }
GtPdfiActualUnit >> printOn: aStream [
	aStream
		print: kind;
		space.
	glyph printDetailOn: aStream.
	aStream print: area
]

{ #category : 'initialization' }
GtPdfiActualUnit >> setKind: aUnitKind event: anEvent glyph: aGlyph area: anArea [
	kind := aUnitKind.
	event := anEvent.
	glyph := aGlyph.
	area := anArea
]
