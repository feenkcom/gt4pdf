"
I am the abstract access to the files of a dump by their relative names. Subclasses answer whether a file exists, its bytes and its size: GtPdfiDirectoryDumpSource from a directory on disk, GtPdfiInMemoryDumpSource from a dictionary.
"
Class {
	#name : 'GtPdfiDumpSource',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiDumpSource >> bytesOf: aName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiDumpSource >> includesFile: aName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiDumpSource >> sizeOf: aName [
	^self subclassResponsibility
]
