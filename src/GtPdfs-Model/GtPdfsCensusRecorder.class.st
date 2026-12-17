"
I am the file recorder of the census while one example runs: I keep the bytes of the files written, the readings of the documents read, and for each written bytes the numbers of the oracle checks that passed on them.
"
Class {
	#name : 'GtPdfsCensusRecorder',
	#superclass : 'Object',
	#instVars : [
		'fileBytes',
		'readings',
		'passedChecks'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'recording' }
GtPdfsCensusRecorder >> during: aBlock [
	GtPdfwCurrentFileRecorder value: self
		during: [GtPdfiCurrentDocumentRecorder value: self during: aBlock]
]

{ #category : 'accessing' }
GtPdfsCensusRecorder >> fileBytes [
	^fileBytes
]

{ #category : 'initialization' }
GtPdfsCensusRecorder >> initialize [
	super initialize.
	fileBytes := OrderedCollection new.
	readings := OrderedCollection new.
	passedChecks := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfsCensusRecorder >> passedChecksOf: aByteArray [
	^((passedChecks select: [:each | each key = aByteArray])
		collect: [:each | each value]) asSet
]

{ #category : 'accessing' }
GtPdfsCensusRecorder >> readings [
	^readings
]

{ #category : 'recording' }
GtPdfsCensusRecorder >> recordCheck: anOracleCheck ofBytes: aByteArray [
	anOracleCheck isSuccess
		ifTrue: [passedChecks add: aByteArray -> anOracleCheck number]
]

{ #category : 'recording' }
GtPdfsCensusRecorder >> recordDocument: aDocument backend: aBackend [
	readings add: (GtPdfsObservedReading document: aDocument)
]

{ #category : 'recording' }
GtPdfsCensusRecorder >> recordFileWriter: aFileWriter [
	fileBytes add: aFileWriter sink contents
]
