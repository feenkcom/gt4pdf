"
I am the ri operator, which sets the rendering intent, how colours are converted between colour spaces. I set the GtPdfiRenderingIntentField.
"
Class {
	#name : 'GtPdfiRenderingIntentOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiRenderingIntentOperator >> fieldsSet [
	^Array with: GtPdfiRenderingIntentField new
]

{ #category : 'interpreting' }
GtPdfiRenderingIntentOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setRenderingIntent: anOperation
]

{ #category : 'accessing' }
GtPdfiRenderingIntentOperator >> operandMeanings [
	^#('how colours are converted between colour spaces')
]
