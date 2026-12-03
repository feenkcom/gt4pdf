"
I am the text rendering mode field of the graphics state, set by Tr and used by text showing operations.
"
Class {
	#name : 'GtPdfiRenderModeField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiRenderModeField >> name [
	^'render mode'
]

{ #category : 'accessing' }
GtPdfiRenderModeField >> valueIn: aGraphicsState [
	^aGraphicsState renderMode
]
