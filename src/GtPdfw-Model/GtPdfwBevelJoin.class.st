"
I am the bevel line join (2).
"
Class {
	#name : 'GtPdfwBevelJoin',
	#superclass : 'GtPdfwLineJoin',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwBevelJoin >> applyTo: aStrokePainter [
	aStrokePainter joinBevel
]

{ #category : 'printing' }
GtPdfwBevelJoin >> descriptionPart [
	^' join bevel'
]

{ #category : 'accessing' }
GtPdfwBevelJoin >> operand [
	^2
]
