"
I am the even-odd rule (f*, W*).
"
Class {
	#name : 'GtPdfwEvenOddRule',
	#superclass : 'GtPdfwFillRule',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwEvenOddRule >> clipOperator [
	^'W*'
]

{ #category : 'printing' }
GtPdfwEvenOddRule >> descriptionPart [
	^' even-odd'
]

{ #category : 'accessing' }
GtPdfwEvenOddRule >> fillOperator [
	^'f*'
]
