"
I am the Tf operator, which selects a font of the resources and its size. I set the GtPdfiFontField and the GtPdfiFontSizeField, and my operations are GtPdfiFontOperation instances.
"
Class {
	#name : 'GtPdfiFontOperator',
	#superclass : 'GtPdfiTextStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiFontOperator >> fieldsSet [
	^Array with: GtPdfiFontField new with: GtPdfiFontSizeField new
]

{ #category : 'interpreting' }
GtPdfiFontOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setFont: anOperation
]

{ #category : 'accessing' }
GtPdfiFontOperator >> operandMeanings [
	^#('name of the font in the resources' 'font size (text space; pt when the text matrix does not scale)')
]

{ #category : 'operation types' }
GtPdfiFontOperator >> operationClass [
	^GtPdfiFontOperation
]
