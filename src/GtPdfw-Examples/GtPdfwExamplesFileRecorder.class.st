"
I am a recorder for examples: I keep the file writers a recording hands me.
"
Class {
	#name : 'GtPdfwExamplesFileRecorder',
	#superclass : 'Object',
	#instVars : [
		'fileWriters'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'accessing' }
GtPdfwExamplesFileRecorder >> fileWriters [
	^fileWriters asArray
]

{ #category : 'initialization' }
GtPdfwExamplesFileRecorder >> initialize [
	super initialize.
	fileWriters := OrderedCollection new
]

{ #category : 'recording' }
GtPdfwExamplesFileRecorder >> recordCheck: anOracleCheck ofBytes: aByteArray [
	
]

{ #category : 'recording' }
GtPdfwExamplesFileRecorder >> recordFileWriter: aFileWriter [
	fileWriters add: aFileWriter
]
