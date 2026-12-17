"
I am the dynamic variable that holds the recorder of the files the writer finishes. My default is a GtPdfwNoFileRecorder, so that writing records nothing outside a recording; GtPdfwFileWriter>>#finishWithRoot:info: hands every finished file writer to my current value.
"
Class {
	#name : 'GtPdfwCurrentFileRecorder',
	#superclass : 'DynamicVariable',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwCurrentFileRecorder >> default [
	^GtPdfwNoFileRecorder new
]
