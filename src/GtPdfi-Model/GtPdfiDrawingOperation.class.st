"
I am an operation that draws on the page; text showing, path painting, inline image, shading and XObject operations are my subclasses. My only effect operation is myself, and I use the CTM and rendering intent fields; subclasses that use more fields answer them.
"
Class {
	#name : 'GtPdfiDrawingOperation',
	#superclass : 'GtPdfiOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'effects' }
GtPdfiDrawingOperation >> effectOperations [
	^Array with: self
]

{ #category : 'effects' }
GtPdfiDrawingOperation >> fieldsUsed [
	"INSTRUCTIONS §14.3: Do, BI and sh use the CTM and the rendering intent"
	^Array with: GtPdfiCtmField new with: GtPdfiRenderingIntentField new
]
