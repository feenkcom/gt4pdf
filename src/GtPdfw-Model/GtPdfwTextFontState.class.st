"
I am the text font of a tracked graphics state (WRITER.md §W6.4): the font in effect after a Tf operator, or none before the first one. A form starts from GtPdfwUnknownStateParameter instead.
"
Class {
	#name : 'GtPdfwTextFontState',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwTextFontState >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwTextFontState >> printOn: aStream [
	aStream nextPutAll: self description
]
