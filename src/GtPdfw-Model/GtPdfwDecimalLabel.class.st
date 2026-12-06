"
I label pages with decimal numbers (/S /D).
"
Class {
	#name : 'GtPdfwDecimalLabel',
	#superclass : 'GtPdfwPageLabel',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwDecimalLabel >> numberText: anInteger [
	^anInteger printString
]

{ #category : 'accessing' }
GtPdfwDecimalLabel >> styleDescription [
	^'decimal'
]

{ #category : 'accessing' }
GtPdfwDecimalLabel >> styleName [
	^'D'
]
