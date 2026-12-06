"
I am the background of an inline style that has none: I draw nothing.
"
Class {
	#name : 'GtPdfwNoBackground',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'testing' }
GtPdfwNoBackground >> isTransparent [
	^true
]

{ #category : 'printing' }
GtPdfwNoBackground >> printOn: aStream [
	aStream nextPutAll: 'no background'
]
