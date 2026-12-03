"
I am the flatness tolerance field of the graphics state, set by i and used by path painting operations.
"
Class {
	#name : 'GtPdfiFlatnessField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiFlatnessField >> name [
	^'flatness'
]

{ #category : 'accessing' }
GtPdfiFlatnessField >> valueIn: aGraphicsState [
	^aGraphicsState flatness
]
