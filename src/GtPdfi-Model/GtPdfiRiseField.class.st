"
I am the text rise field of the graphics state, set by Ts and used by text showing operations.
"
Class {
	#name : 'GtPdfiRiseField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiRiseField >> name [
	^'rise'
]

{ #category : 'accessing' }
GtPdfiRiseField >> valueIn: aGraphicsState [
	^aGraphicsState rise
]
