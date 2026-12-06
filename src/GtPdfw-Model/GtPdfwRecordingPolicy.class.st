"
I decide which pages of an execution are recorded.
"
Class {
	#name : 'GtPdfwRecordingPolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwRecordingPolicy >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwRecordingPolicy >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'testing' }
GtPdfwRecordingPolicy >> recordsDocumentCommands [
	^false
]

{ #category : 'testing' }
GtPdfwRecordingPolicy >> recordsPageIndex: anInteger [
	self subclassResponsibility
]
