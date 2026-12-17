"
I am the dynamic variable that holds the recorder of the documents the reader reads. My default is a GtPdfiNoDocumentRecorder, so that reading records nothing outside a recording; GtPdfiDocument>>#setFile:backend: hands every read document and its backend to my current value.
"
Class {
	#name : 'GtPdfiCurrentDocumentRecorder',
	#superclass : 'DynamicVariable',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiCurrentDocumentRecorder >> default [
	^GtPdfiNoDocumentRecorder new
]
