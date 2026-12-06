"
I am a PDF written into a file.
"
Class {
	#name : 'GtPdfwLepiterFileOutput',
	#superclass : 'GtPdfwLepiterOutput',
	#instVars : [
		'file'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterFileOutput class >> file: aFileReference [
	^self new setFile: aFileReference
]

{ #category : 'accessing' }
GtPdfwLepiterFileOutput >> bytes [
	^file binaryContents
]

{ #category : 'accessing' }
GtPdfwLepiterFileOutput >> description [
	^file fullName , ' (' , file size printString , ' bytes)'
]

{ #category : 'accessing' }
GtPdfwLepiterFileOutput >> file [
	^file
]

{ #category : 'initialization' }
GtPdfwLepiterFileOutput >> setFile: aFileReference [
	file := aFileReference
]

{ #category : 'accessing' }
GtPdfwLepiterFileOutput >> size [
	^file size
]
