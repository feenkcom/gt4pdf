"
I am the command a preview outlines in red, with the transform of the groups open where it runs.
"
Class {
	#name : 'GtPdfwPreviewHighlight',
	#superclass : 'Object',
	#instVars : [
		'command',
		'matrix'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPreviewHighlight class >> command: aCommand matrix: aMatrix [
	^self new setCommand: aCommand matrix: aMatrix
]

{ #category : 'accessing' }
GtPdfwPreviewHighlight >> command [
	^command
]

{ #category : 'drawing' }
GtPdfwPreviewHighlight >> drawOn: aPreviewPainter [
	aPreviewPainter drawHighlightOf: command bounds under: matrix
]

{ #category : 'accessing' }
GtPdfwPreviewHighlight >> matrix [
	^matrix
]

{ #category : 'printing' }
GtPdfwPreviewHighlight >> printOn: aStream [
	aStream
		nextPutAll: 'highlight of ';
		nextPutAll: command description
]

{ #category : 'initialization' }
GtPdfwPreviewHighlight >> setCommand: aCommand matrix: aMatrix [
	command := aCommand.
	matrix := aMatrix
]
