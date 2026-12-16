"
I am the abstract document an author writes: a GtPdfwScript at the drawing level or a GtPdfwFlowDocument at the flow level. I write myself from my command source (PDF bytes, an execution, a file); the subclasses say what the command source is.
"
Class {
	#name : 'GtPdfwDocument',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwDocument >> commandSource [
	^self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwDocument >> execution [
	^GtPdfwExecution recordedRunOf: self commandSource
]

{ #category : 'building' }
GtPdfwDocument >> information: aDocumentInformation [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwDocument >> materializedScript [
	"WRITER.md §W10.3: the commands a player steps through, with the problems found while they were made"
	^self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwDocument >> pdfBytes [
	^self pdfBytesIn: GtPdfwReadableMode new
]

{ #category : 'writing' }
GtPdfwDocument >> pdfBytesIn: aWriteMode [
	^(GtPdfwExecution unrecordedRunOf: self commandSource mode: aWriteMode)
		bytes
]

{ #category : 'building' }
GtPdfwDocument >> title: aString [
	self information: (GtPdfwDocumentInformation title: aString)
]

{ #category : 'writing' }
GtPdfwDocument >> writeTo: aFileReference [
	^GtPdfwExecution runOf: self commandSource toFile: aFileReference
]

{ #category : 'writing' }
GtPdfwDocument >> writeTo: aFileReference mode: aWriteMode [
	^GtPdfwExecution
		runOf: self commandSource
		toFile: aFileReference
		mode: aWriteMode
]
