"
I am the abstract line cap of strokes; my subclasses know their PDF operand and description.
"
Class {
	#name : 'GtPdfwLineCap',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'comparing' }
GtPdfwLineCap >> = anObject [
	^self class = anObject class
]

{ #category : 'previewing' }
GtPdfwLineCap >> applyTo: aStrokePainter [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLineCap >> descriptionPart [
	self subclassResponsibility
]

{ #category : 'comparing' }
GtPdfwLineCap >> hash [
	^self class hash
]

{ #category : 'accessing' }
GtPdfwLineCap >> operand [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLineCap >> printOn: aStream [
	aStream
		nextPutAll: 'cap ';
		print: self operand
]
