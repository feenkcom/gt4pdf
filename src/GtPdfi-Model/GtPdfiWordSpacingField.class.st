"
I am the word spacing field of the graphics state, set by Tw and used by text showing operations.
"
Class {
	#name : 'GtPdfiWordSpacingField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiWordSpacingField >> name [
	^'word spacing'
]

{ #category : 'accessing' }
GtPdfiWordSpacingField >> valueIn: aGraphicsState [
	^aGraphicsState wordSpacing
]
