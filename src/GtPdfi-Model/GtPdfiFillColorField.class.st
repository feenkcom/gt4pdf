"
I am the fill colour field of the graphics state, set by the nonstroking colour operators and used by filling and text showing operations.
"
Class {
	#name : 'GtPdfiFillColorField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiFillColorField >> name [
	^'fill colour'
]

{ #category : 'accessing' }
GtPdfiFillColorField >> valueIn: aGraphicsState [
	^aGraphicsState fillColor
]
