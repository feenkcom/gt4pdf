"
I append a line to a file before each figure is built, so that the last line names the figure when the image dies.
"
Class {
	#name : 'GtPdfwFigureLog',
	#superclass : 'GtPdfwFigureLogPolicy',
	#instVars : [
		'file'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwFigureLog class >> file: aFileReference [
	^self new setFile: aFileReference
]

{ #category : 'accessing' }
GtPdfwFigureLog >> description [
	^'figure log ' , file fullName
]

{ #category : 'accessing' }
GtPdfwFigureLog >> file [
	^file
]

{ #category : 'logging' }
GtPdfwFigureLog >> logFigureOf: aSnippetUidString example: aString [
	"WRITER.md §W11.1: written before the figure is built, so the last line names the figure when the image dies"
	file parent ensureCreateDirectory.
	file writeStreamDo: 
			[:aStream |
			aStream
				setToEnd;
				nextPutAll: aSnippetUidString.
			aString isEmpty
				ifFalse: 
					[aStream
						space;
						nextPutAll: aString].
			aStream lf]
]

{ #category : 'initialization' }
GtPdfwFigureLog >> setFile: aFileReference [
	file := aFileReference
]
