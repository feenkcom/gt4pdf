"
I am what the census recorder keeps of a document read during an example: its bytes, its finding count, whether a mutool dump with all pages read was compared, and the number of mismatches the comparison found. I keep the counts, not the document.
"
Class {
	#name : 'GtPdfsObservedReading',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'isComparedWithMutool',
		'findingCount',
		'mismatchCount'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsObservedReading class >> document: aDocument [
	"A mutool dump compares the objects, the streams and the operator names of the pages with GtPdfi; a dump with a failed page compares less"
	| dump |
	dump := aDocument dump.
	^self new
		setBytes: aDocument file bytes
		isComparedWithMutool: (dump isPresent
				and: [dump pages allSatisfy: [:each | each isFailed not]])
		findingCount: aDocument findings size
		mismatchCount: (aDocument findings
				select: [:each | each pdfsIsMutoolMismatch]) size
]

{ #category : 'accessing' }
GtPdfsObservedReading >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfsObservedReading >> findingCount [
	^findingCount
]

{ #category : 'testing' }
GtPdfsObservedReading >> isComparedWithMutool [
	^isComparedWithMutool
]

{ #category : 'accessing' }
GtPdfsObservedReading >> mismatchCount [
	^mismatchCount
]

{ #category : 'initialization' }
GtPdfsObservedReading >> setBytes: aByteArray isComparedWithMutool: aBoolean findingCount: anInteger mismatchCount: anotherInteger [
	bytes := aByteArray.
	isComparedWithMutool := aBoolean.
	findingCount := anInteger.
	mismatchCount := anotherInteger
]
