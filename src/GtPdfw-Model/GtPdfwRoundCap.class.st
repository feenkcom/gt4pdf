"
I am the round line cap (1).
"
Class {
	#name : 'GtPdfwRoundCap',
	#superclass : 'GtPdfwLineCap',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwRoundCap >> applyTo: aStrokePainter [
	aStrokePainter capRound
]

{ #category : 'printing' }
GtPdfwRoundCap >> descriptionPart [
	^' cap round'
]

{ #category : 'accessing' }
GtPdfwRoundCap >> operand [
	^1
]
