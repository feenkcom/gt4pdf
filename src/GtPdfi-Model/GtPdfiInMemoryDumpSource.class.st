"
I am a dump source that holds the files of a dump in a dictionary from relative name to bytes. I can be read from a directory and answer copies with one file added, replaced or removed, which the examples use to build variants of a fixture dump, invalid ones or one with a failed page.
"
Class {
	#name : 'GtPdfiInMemoryDumpSource',
	#superclass : 'GtPdfiDumpSource',
	#instVars : [
		'files'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInMemoryDumpSource class >> fromDirectory: aFileReference [
	| files |
	files := Dictionary new.
	aFileReference files
		do: [:each | files at: each basename put: each binaryContents].
	aFileReference directories do: 
			[:directory |
			directory files do: 
					[:each |
					files at: directory basename , '/' , each basename put: each binaryContents]].
	^self on: files
]

{ #category : 'instance creation' }
GtPdfiInMemoryDumpSource class >> on: aDictionary [
	^self new setFiles: aDictionary
]

{ #category : 'accessing' }
GtPdfiInMemoryDumpSource >> bytesOf: aName [
	^files at: aName
]

{ #category : 'accessing' }
GtPdfiInMemoryDumpSource >> files [
	^files
]

{ #category : 'accessing' }
GtPdfiInMemoryDumpSource >> includesFile: aName [
	^files includesKey: aName
]

{ #category : 'printing' }
GtPdfiInMemoryDumpSource >> printOn: aStream [
	aStream
		nextPutAll: 'dump in memory (';
		print: files size;
		nextPutAll: ' files)'
]

{ #category : 'initialization' }
GtPdfiInMemoryDumpSource >> setFiles: aDictionary [
	files := aDictionary
]

{ #category : 'accessing' }
GtPdfiInMemoryDumpSource >> sizeOf: aName [
	^(files at: aName) size
]

{ #category : 'copying' }
GtPdfiInMemoryDumpSource >> withFile: aName bytes: aByteArray [
	^self class on: ((files copy)
				at: aName put: aByteArray;
				yourself)
]

{ #category : 'copying' }
GtPdfiInMemoryDumpSource >> withoutFile: aName [
	^self class on: ((files copy)
				removeKey: aName ifAbsent: [];
				yourself)
]
