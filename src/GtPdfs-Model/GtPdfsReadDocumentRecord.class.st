"
I am the record of a document an example read: how many findings the reading had, whether it was compared with a mutool dump, and how many of its findings are mismatches with that dump.
"
Class {
	#name : 'GtPdfsReadDocumentRecord',
	#superclass : 'GtPdfsFileRecord',
	#instVars : [
		'findingCount',
		'isComparedWithMutool',
		'mismatchCount'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsReadDocumentRecord class >> facts: aFileFacts reading: anObservedReading [
	"The reading is not kept: it holds the bytes of the file"
	^self new
		setFacts: aFileFacts
		findingCount: anObservedReading findingCount
		isComparedWithMutool: anObservedReading isComparedWithMutool
		mismatchCount: anObservedReading mismatchCount
]

{ #category : 'testing' }
GtPdfsReadDocumentRecord >> hasFindings [
	"The findings of the reading in the example, with its backend"
	^findingCount > 0
]

{ #category : 'testing' }
GtPdfsReadDocumentRecord >> isComparedWithoutMismatches [
	^isComparedWithMutool and: [mismatchCount = 0]
]

{ #category : 'initialization' }
GtPdfsReadDocumentRecord >> setFacts: aFileFacts findingCount: anInteger isComparedWithMutool: aBoolean mismatchCount: anotherInteger [
	facts := aFileFacts.
	findingCount := anInteger.
	isComparedWithMutool := aBoolean.
	mismatchCount := anotherInteger
]
