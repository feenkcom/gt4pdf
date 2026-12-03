"
I am a dump source whose files are in a directory on disk, resolved by their relative names. GtPdfiMutoolRunner reads the dump it wrote and GtPdfiFixtures reads the fixture dumps through me; I convert to a GtPdfiInMemoryDumpSource.
"
Class {
	#name : 'GtPdfiDirectoryDumpSource',
	#superclass : 'GtPdfiDumpSource',
	#instVars : [
		'directory'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDirectoryDumpSource class >> on: aFileReference [
	^self new setDirectory: aFileReference
]

{ #category : 'accessing' }
GtPdfiDirectoryDumpSource >> bytesOf: aName [
	^(self fileNamed: aName) binaryContents
]

{ #category : 'accessing' }
GtPdfiDirectoryDumpSource >> directory [
	^directory
]

{ #category : 'accessing' }
GtPdfiDirectoryDumpSource >> fileNamed: aName [
	^directory resolveString: aName
]

{ #category : 'accessing' }
GtPdfiDirectoryDumpSource >> includesFile: aName [
	^(self fileNamed: aName) isFile
]

{ #category : 'printing' }
GtPdfiDirectoryDumpSource >> printOn: aStream [
	aStream
		nextPutAll: 'dump in ';
		nextPutAll: directory fullName
]

{ #category : 'initialization' }
GtPdfiDirectoryDumpSource >> setDirectory: aFileReference [
	directory := aFileReference asFileReference
]

{ #category : 'accessing' }
GtPdfiDirectoryDumpSource >> sizeOf: aName [
	^(self fileNamed: aName) size
]
