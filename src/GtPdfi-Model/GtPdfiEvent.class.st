"
I am the abstract drawing call that the backend records while it renders a page or an annotation. Subclasses provide the kind name, the unit kind, the area and the geometry of paths, text, images, shadings and markers; the default area is GtPdfiNoArea, which markers keep. After adoption I know my GtPdfiSourceRendering, which gives my owners and my Rendered view.
"
Class {
	#name : 'GtPdfiEvent',
	#superclass : 'Object',
	#instVars : [
		'sourceRendering'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiEvent >> addActualUnitsTo: aCollection within: aPageBounds [
	aCollection add: (GtPdfiActualUnit
				kind: self unitKind
				event: self
				glyph: GtPdfiNoGlyph new
				area: (self areaWithin: aPageBounds))
]

{ #category : 'attribution' }
GtPdfiEvent >> adoptRendering: aSourceRendering [
	sourceRendering := aSourceRendering
]

{ #category : 'areas' }
GtPdfiEvent >> areaWithin: aPageBounds [
	"INSTRUCTIONS §7.7: markers have no area"
	^GtPdfiNoArea new
]

{ #category : 'accessing' }
GtPdfiEvent >> bbox [
	^GtPdfiNoRect new
]

{ #category : 'accessing' }
GtPdfiEvent >> details [
	^''
]

{ #category : 'views' }
GtPdfiEvent >> drawOn: aContainer bounds: aRect [
]

{ #category : 'accessing' }
GtPdfiEvent >> factKey [
	^self kindName
]

{ #category : 'views' }
GtPdfiEvent >> geometryItems [
	^
	{'Kind' -> self factKey.
	'BBox' -> self bbox}
]

{ #category : 'accessing' }
GtPdfiEvent >> glyphs [
	^#()
]

{ #category : 'views' }
GtPdfiEvent >> gtGeometryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self geometryItems]
		on: aView
		title: 'Geometry'
		priority: 10)
		question: 'What kind, bounding box and drawing properties does this backend event have?';
		yourself
]

{ #category : 'views' }
GtPdfiEvent >> gtOwnerFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		owners: [self owners]
		on: aView
		title: 'Owner'
		priority: 25)
		question: 'Which operations own the units rendered by this event?';
		yourself
]

{ #category : 'views' }
GtPdfiEvent >> gtRenderedFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Rendered';
		question: 'Where on the rendered page does this event draw?';
		priority: 20;
		stencil: 
				[sourceRendering rendering
					highlightElementOf: (sourceRendering unitsOfEvent: self)]
]

{ #category : 'initialization' }
GtPdfiEvent >> initialize [
	super initialize.
	sourceRendering := GtPdfiNoSourceRendering new
]

{ #category : 'accessing' }
GtPdfiEvent >> kindName [
	^self subclassResponsibility
]

{ #category : 'attribution' }
GtPdfiEvent >> owners [
	^sourceRendering ownersOfUnits: (sourceRendering unitsOfEvent: self)
]

{ #category : 'printing' }
GtPdfiEvent >> printOn: aStream [
	aStream
		nextPutAll: self factKey;
		space;
		print: self bbox
]

{ #category : 'attribution' }
GtPdfiEvent >> sourceRendering [
	^sourceRendering
]

{ #category : 'attribution' }
GtPdfiEvent >> unitKind [
	^self subclassResponsibility
]
