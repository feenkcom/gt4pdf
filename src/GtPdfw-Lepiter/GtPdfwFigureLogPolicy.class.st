"
I decide whether an export logs the figures it is about to build.
"
Class {
	#name : 'GtPdfwFigureLogPolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwFigureLogPolicy >> description [
	self subclassResponsibility
]

{ #category : 'logging' }
GtPdfwFigureLogPolicy >> logFigureOf: aSnippetUidString example: aString [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwFigureLogPolicy >> printOn: aStream [
	aStream nextPutAll: self description
]
