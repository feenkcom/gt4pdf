"
I am the miter line join (0), the PDF default.
"
Class {
	#name : 'GtPdfwMiterJoin',
	#superclass : 'GtPdfwLineJoin',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwMiterJoin >> applyTo: aStrokePainter [
	aStrokePainter joinMiter
]

{ #category : 'printing' }
GtPdfwMiterJoin >> descriptionPart [
	^''
]

{ #category : 'accessing' }
GtPdfwMiterJoin >> operand [
	^0
]
