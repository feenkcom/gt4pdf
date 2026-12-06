"
I am the abstract line join of strokes; my subclasses know their PDF operand and description.
"
Class {
	#name : 'GtPdfwLineJoin',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'comparing' }
GtPdfwLineJoin >> = anObject [
	^self class = anObject class
]

{ #category : 'previewing' }
GtPdfwLineJoin >> applyTo: aStrokePainter [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLineJoin >> descriptionPart [
	self subclassResponsibility
]

{ #category : 'comparing' }
GtPdfwLineJoin >> hash [
	^self class hash
]

{ #category : 'accessing' }
GtPdfwLineJoin >> operand [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLineJoin >> printOn: aStream [
	aStream
		nextPutAll: 'join ';
		print: self operand
]
