"
I am the round line join (1).
"
Class {
	#name : 'GtPdfwRoundJoin',
	#superclass : 'GtPdfwLineJoin',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwRoundJoin >> applyTo: aStrokePainter [
	aStrokePainter joinRound
]

{ #category : 'printing' }
GtPdfwRoundJoin >> descriptionPart [
	^' join round'
]

{ #category : 'accessing' }
GtPdfwRoundJoin >> operand [
	^1
]
