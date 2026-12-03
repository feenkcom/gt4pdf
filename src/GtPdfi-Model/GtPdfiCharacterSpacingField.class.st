"
I am the character spacing field of the graphics state, set by Tc and used by text showing operations.
"
Class {
	#name : 'GtPdfiCharacterSpacingField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiCharacterSpacingField >> name [
	^'character spacing'
]

{ #category : 'accessing' }
GtPdfiCharacterSpacingField >> valueIn: aGraphicsState [
	^aGraphicsState characterSpacing
]
