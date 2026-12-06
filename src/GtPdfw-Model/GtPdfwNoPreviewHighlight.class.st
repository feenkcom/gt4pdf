"
I am the absent highlight of a preview: I draw nothing.
"
Class {
	#name : 'GtPdfwNoPreviewHighlight',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoPreviewHighlight >> command [
	^GtPdfwNoCommand new
]

{ #category : 'drawing' }
GtPdfwNoPreviewHighlight >> drawOn: aPreviewPainter [
	
]

{ #category : 'printing' }
GtPdfwNoPreviewHighlight >> printOn: aStream [
	aStream nextPutAll: 'no highlight'
]
