"
I am the miter limit field of the graphics state, set by M and by the /ML entry of an ExtGState, and used by stroking operations.
"
Class {
	#name : 'GtPdfiMiterLimitField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMiterLimitField >> extGStateKey [
	^'ML'
]

{ #category : 'accessing' }
GtPdfiMiterLimitField >> name [
	^'miter limit'
]

{ #category : 'accessing' }
GtPdfiMiterLimitField >> valueIn: aGraphicsState [
	^aGraphicsState miterLimit
]
