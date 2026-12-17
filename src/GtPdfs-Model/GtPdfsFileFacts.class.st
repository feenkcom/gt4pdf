"
I am what the census keeps of a file: its usage and its number of findings when GtPdfi reads it without a backend.
"
Class {
	#name : 'GtPdfsFileFacts',
	#superclass : 'Object',
	#instVars : [
		'usage',
		'findingCount'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsFileFacts class >> bytes: aByteArray [
	"Read without a backend, so that only GtPdfi decides what the file contains"
	| document |
	document := GtPdfiDocument
				bytes: aByteArray
				name: 'census'
				backend: GtPdfiNoBackend new.
	^self new setUsage: (GtPdfsDocumentUsage document: document)
		findingCount: document findings size
]

{ #category : 'accessing' }
GtPdfsFileFacts >> findingCount [
	^findingCount
]

{ #category : 'initialization' }
GtPdfsFileFacts >> setUsage: aDocumentUsage findingCount: anInteger [
	usage := aDocumentUsage.
	findingCount := anInteger
]

{ #category : 'accessing' }
GtPdfsFileFacts >> usage [
	^usage
]
