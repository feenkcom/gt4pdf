"
I am the font size field of the graphics state, set by Tf and by the /Font entry of an ExtGState.
"
Class {
	#name : 'GtPdfiFontSizeField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiFontSizeField >> extGStateKey [
	^'Font'
]

{ #category : 'accessing' }
GtPdfiFontSizeField >> name [
	^'font size'
]

{ #category : 'accessing' }
GtPdfiFontSizeField >> valueIn: aGraphicsState [
	^aGraphicsState fontSize
]
