"
I am the fill colour space field of the graphics state, set by the nonstroking colour operators and used by filling and text showing operations.
"
Class {
	#name : 'GtPdfiFillColorSpaceField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiFillColorSpaceField >> name [
	^'fill colour space'
]

{ #category : 'accessing' }
GtPdfiFillColorSpaceField >> valueIn: aGraphicsState [
	^aGraphicsState fillColorSpace
]
