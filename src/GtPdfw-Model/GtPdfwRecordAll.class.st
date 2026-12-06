"
I record every page and the document-level commands outside pages.
"
Class {
	#name : 'GtPdfwRecordAll',
	#superclass : 'GtPdfwRecordingPolicy',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwRecordAll >> description [
	^'record all'
]

{ #category : 'testing' }
GtPdfwRecordAll >> recordsDocumentCommands [
	^true
]

{ #category : 'testing' }
GtPdfwRecordAll >> recordsPageIndex: anInteger [
	^true
]
