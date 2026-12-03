"
I am the text leading field of the graphics state, set by TL and used by text showing operations.
"
Class {
	#name : 'GtPdfiLeadingField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiLeadingField >> name [
	^'leading'
]

{ #category : 'accessing' }
GtPdfiLeadingField >> valueIn: aGraphicsState [
	^aGraphicsState leading
]
