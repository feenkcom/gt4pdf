"
I am the abstract rule that decides the inside of a path for fills and clips.
"
Class {
	#name : 'GtPdfwFillRule',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwFillRule >> clipOperator [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwFillRule >> descriptionPart [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwFillRule >> fillOperator [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwFillRule >> printOn: aStream [
	aStream
		nextPutAll: 'fill rule ';
		nextPutAll: self fillOperator
]
