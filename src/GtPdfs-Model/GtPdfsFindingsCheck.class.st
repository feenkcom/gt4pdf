"
I am oracle check 1: GtPdfi reads the written file without findings. I verify the file structure, the decoding filters and the stream keys /Length and /Filter.
"
Class {
	#name : 'GtPdfsFindingsCheck',
	#superclass : 'GtPdfsWriterOracleCheck',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsFindingsCheck >> number [
	^1
]

{ #category : 'accessing' }
GtPdfsFindingsCheck >> verifiedText [
	^'check 1: the file structure, the decoding filters and Stream /Length and /Filter (GtPdfi reads the file without findings)'
]

{ #category : 'testing' }
GtPdfsFindingsCheck >> verifiesEntry: anEntryName [
	^#('Stream /Length' 'Stream /Filter') includes: anEntryName
]

{ #category : 'testing' }
GtPdfsFindingsCheck >> verifiesFileStructure [
	^true
]

{ #category : 'testing' }
GtPdfsFindingsCheck >> verifiesFilter: aString [
	^self isDecodedFilter: aString
]
