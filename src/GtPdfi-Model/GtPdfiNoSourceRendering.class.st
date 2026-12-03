"
I am the source rendering of an event or glyph that no rendering has adopted, such as one read from a dump on its own. I have no units, answer a GtPdfiNoOwner as the owner of any unit and a GtPdfiNoRendering as my rendering.
"
Class {
	#name : 'GtPdfiNoSourceRendering',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'views' }
GtPdfiNoSourceRendering >> gtDescriptionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: self printString
		on: aView
		title: 'Description'
		priority: 10)
		question: 'Why is this dump source not rendered in a document?';
		yourself
]

{ #category : 'accessing' }
GtPdfiNoSourceRendering >> ownerOf: anActualUnit [
	^GtPdfiNoOwner new
]

{ #category : 'accessing' }
GtPdfiNoSourceRendering >> ownersOfUnits: aCollection [
	^#()
]

{ #category : 'printing' }
GtPdfiNoSourceRendering >> printOn: aStream [
	aStream
		nextPutAll: 'not rendered in a document (read from a dump on its own)'
]

{ #category : 'accessing' }
GtPdfiNoSourceRendering >> rendering [
	^GtPdfiNoRendering new
]

{ #category : 'accessing' }
GtPdfiNoSourceRendering >> unitsOfEvent: anEvent [
	^#()
]

{ #category : 'accessing' }
GtPdfiNoSourceRendering >> unitsOfGlyph: aGlyph [
	^#()
]
