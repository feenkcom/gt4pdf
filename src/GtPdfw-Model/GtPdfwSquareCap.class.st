"
I am the projecting square line cap (2).
"
Class {
	#name : 'GtPdfwSquareCap',
	#superclass : 'GtPdfwLineCap',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwSquareCap >> applyTo: aStrokePainter [
	aStrokePainter capSquare
]

{ #category : 'printing' }
GtPdfwSquareCap >> descriptionPart [
	^' cap square'
]

{ #category : 'accessing' }
GtPdfwSquareCap >> operand [
	^2
]
