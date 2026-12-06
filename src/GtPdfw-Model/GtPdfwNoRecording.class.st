"
I record nothing.
"
Class {
	#name : 'GtPdfwNoRecording',
	#superclass : 'GtPdfwRecordingPolicy',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwNoRecording >> description [
	^'no recording'
]

{ #category : 'testing' }
GtPdfwNoRecording >> recordsPageIndex: anInteger [
	^false
]
