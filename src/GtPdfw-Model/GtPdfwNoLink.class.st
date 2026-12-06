"
I am the link of a run that is not inside a link run: I add no link command.
"
Class {
	#name : 'GtPdfwNoLink',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'layout' }
GtPdfwNoLink >> addLinkOver: aRectangle to: aCollection origin: anOrigin [
	
]

{ #category : 'printing' }
GtPdfwNoLink >> printOn: aStream [
	aStream nextPutAll: 'no link'
]
