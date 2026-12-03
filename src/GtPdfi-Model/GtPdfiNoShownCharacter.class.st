"
I am the missing side of a deleted or inserted character change. My glyph is a GtPdfiNoGlyph, I describe myself as none, have an empty index description and highlight nothing.
"
Class {
	#name : 'GtPdfiNoShownCharacter',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoShownCharacter >> description [
	^'none'
]

{ #category : 'accessing' }
GtPdfiNoShownCharacter >> glyph [
	^GtPdfiNoGlyph new
]

{ #category : 'views' }
GtPdfiNoShownCharacter >> highlightIn: aText offset: anInteger [
]

{ #category : 'printing' }
GtPdfiNoShownCharacter >> indexDescription [
	^''
]

{ #category : 'printing' }
GtPdfiNoShownCharacter >> printOn: aStream [
	aStream nextPutAll: 'none'
]
