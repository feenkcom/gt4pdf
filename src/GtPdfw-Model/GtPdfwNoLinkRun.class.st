"
I am the link of a run that is not inside a link run: I add no link command.
"
Class {
	#name : 'GtPdfwNoLinkRun',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'layout' }
GtPdfwNoLinkRun >> addLinkOver: aRectangle to: aCollection origin: anOrigin [
	
]

{ #category : 'printing' }
GtPdfwNoLinkRun >> printOn: aStream [
	aStream nextPutAll: 'no link'
]
