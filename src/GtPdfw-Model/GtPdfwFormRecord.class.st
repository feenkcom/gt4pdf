"
I am the record of a form, made the first time it is written: its content and one command record per form command.
"
Class {
	#name : 'GtPdfwFormRecord',
	#superclass : 'GtPdfwContentRecord',
	#instVars : [
		'formReference',
		'form'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFormRecord class >> form: aForm reference: aReference [
	^self new setForm: aForm reference: aReference
]

{ #category : 'recording' }
GtPdfwFormRecord >> addTo: aCollection [
	aCollection add: self
]

{ #category : 'accessing' }
GtPdfwFormRecord >> form [
	^form
]

{ #category : 'accessing' }
GtPdfwFormRecord >> formReference [
	^formReference
]

{ #category : 'previewing' }
GtPdfwFormRecord >> previewTarget [
	^form previewTarget
]

{ #category : 'printing' }
GtPdfwFormRecord >> printOn: aStream [
	aStream
		nextPutAll: 'record of form ';
		nextPutAll: formReference pdfSummaryString;
		nextPutAll: ', ';
		print: commandRecords size;
		nextPutAll: ' commands'
]

{ #category : 'initialization' }
GtPdfwFormRecord >> setForm: aForm reference: aReference [
	form := aForm.
	formReference := aReference
]
