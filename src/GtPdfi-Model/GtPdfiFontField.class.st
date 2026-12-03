"
I am the font field of the graphics state, set by Tf and by the /Font entry of an ExtGState. Two states have the same font only when they hold the same font object.
"
Class {
	#name : 'GtPdfiFontField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiFontField >> extGStateKey [
	^'Font'
]

{ #category : 'comparing' }
GtPdfiFontField >> isEqualIn: aGraphicsState and: anotherGraphicsState [
	"INSTRUCTIONS §14.3: the font compares as the same object"
	^(self valueIn: aGraphicsState) == (self valueIn: anotherGraphicsState)
]

{ #category : 'accessing' }
GtPdfiFontField >> name [
	^'font'
]

{ #category : 'accessing' }
GtPdfiFontField >> valueIn: aGraphicsState [
	^aGraphicsState font
]
