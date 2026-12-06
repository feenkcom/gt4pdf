"
I am the butt line cap (0), the PDF default.
"
Class {
	#name : 'GtPdfwButtCap',
	#superclass : 'GtPdfwLineCap',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwButtCap >> applyTo: aStrokePainter [
	aStrokePainter capButt
]

{ #category : 'printing' }
GtPdfwButtCap >> descriptionPart [
	^''
]

{ #category : 'accessing' }
GtPdfwButtCap >> operand [
	^0
]
