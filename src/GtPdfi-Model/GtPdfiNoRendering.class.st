"
I am the rendering of a page without a backend layer or whose page dump failed, and of standalone form contents. I have no units, matches, glyphs or source renderings, answer GtPdfiNoArea for areas and GtPdfiNoOwner for owners, keep points in default user space, and show a text saying there is no rendering instead of a highlighted or layered page.
"
Class {
	#name : 'GtPdfiNoRendering',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiNoRendering >> actualUnits [
	^#()
]

{ #category : 'findings' }
GtPdfiNoRendering >> addFindingsTo: aDocument [
]

{ #category : 'attribution' }
GtPdfiNoRendering >> addGlyphUsesOf: aFont to: aDictionary [
]

{ #category : 'attribution' }
GtPdfiNoRendering >> areaOf: anOwner [
	^GtPdfiNoArea new
]

{ #category : 'drawing' }
GtPdfiNoRendering >> backdropDescription [
	^'no rendering, so no glyph boxes'
]

{ #category : 'attribution' }
GtPdfiNoRendering >> contentArea [
	^GtPdfiNoArea new
]

{ #category : 'attribution' }
GtPdfiNoRendering >> expectedUnitsOwnedBy: anOwner [
	^#()
]

{ #category : 'attribution' }
GtPdfiNoRendering >> glyphUnits [
	^#()
]

{ #category : 'attribution' }
GtPdfiNoRendering >> glyphsOf: anOwner [
	^#()
]

{ #category : 'views' }
GtPdfiNoRendering >> gtDescriptionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: self printString
		on: aView
		title: 'Description'
		priority: 10)
		question: 'Why does this page have no rendering?';
		yourself
]

{ #category : 'drawing' }
GtPdfiNoRendering >> highlightElementOf: aCollection [
	^self renderedElement
]

{ #category : 'drawing' }
GtPdfiNoRendering >> highlightElementOf: aCollection within: anArea [
	^self renderedElement
]

{ #category : 'drawing' }
GtPdfiNoRendering >> layeredElementWith: someAssociations collecting: someCollections within: anArea [
	^self renderedElement
]

{ #category : 'attribution' }
GtPdfiNoRendering >> matches [
	^#()
]

{ #category : 'attribution' }
GtPdfiNoRendering >> matchesOwnedBy: anOwner [
	^#()
]

{ #category : 'attribution' }
GtPdfiNoRendering >> ownerOf: anActualUnit [
	^GtPdfiNoOwner new
]

{ #category : 'drawing' }
GtPdfiNoRendering >> pageCanvas [
	^BlElement new
]

{ #category : 'drawing' }
GtPdfiNoRendering >> pageCanvasScale [
	^1
]

{ #category : 'geometry' }
GtPdfiNoRendering >> pageSpaceName [
	^'user space'
]

{ #category : 'geometry' }
GtPdfiNoRendering >> pageSpacePointOf: aPoint [
	"INSTRUCTIONS §14.4: without a page dump the point stays in default user space"
	^aPoint
]

{ #category : 'attribution' }
GtPdfiNoRendering >> pointQueryAt: aPoint [
	^GtPdfiPointQuery rendering: self point: aPoint
]

{ #category : 'printing' }
GtPdfiNoRendering >> printOn: aStream [
	aStream nextPutAll: 'no rendering (no backend layer for this page)'
]

{ #category : 'drawing' }
GtPdfiNoRendering >> renderedElement [
	^(BlTextElement new)
		text: self printString asRopedText;
		padding: (BlInsets all: 10);
		yourself
]

{ #category : 'text' }
GtPdfiNoRendering >> shownTextOf: anOperation [
	^'characters unknown without a backend' , String cr , anOperation codesHex
]

{ #category : 'accessing' }
GtPdfiNoRendering >> sourceRenderings [
	^#()
]

{ #category : 'attribution' }
GtPdfiNoRendering >> unattributed [
	^#()
]

{ #category : 'attribution' }
GtPdfiNoRendering >> unrendered [
	^#()
]
