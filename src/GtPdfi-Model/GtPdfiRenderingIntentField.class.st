"
I am the rendering intent field of the graphics state, set by ri and used by every drawing operation.
"
Class {
	#name : 'GtPdfiRenderingIntentField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiRenderingIntentField >> name [
	^'rendering intent'
]

{ #category : 'accessing' }
GtPdfiRenderingIntentField >> valueIn: aGraphicsState [
	^aGraphicsState renderingIntent
]
