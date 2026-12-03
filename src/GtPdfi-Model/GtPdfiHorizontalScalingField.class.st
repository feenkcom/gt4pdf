"
I am the horizontal scaling field of the graphics state, set by Tz and used by text showing operations.
"
Class {
	#name : 'GtPdfiHorizontalScalingField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiHorizontalScalingField >> name [
	^'horizontal scaling'
]

{ #category : 'accessing' }
GtPdfiHorizontalScalingField >> valueIn: aGraphicsState [
	^aGraphicsState horizontalScaling
]
