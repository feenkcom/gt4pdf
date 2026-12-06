"
I write bytes to a file under a temporary .part name and rename it to the real name when finished, so that a failed export never leaves a file under the real name.
"
Class {
	#name : 'GtPdfwFileSink',
	#superclass : 'GtPdfwByteSink',
	#instVars : [
		'file',
		'partFile',
		'stream',
		'position'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFileSink class >> on: aFileReference [
	^self basicNew setFile: aFileReference asFileReference
		mode: GtPdfwReadableMode new
]

{ #category : 'instance creation' }
GtPdfwFileSink class >> on: aFileReference mode: aWriteMode [
	^self basicNew setFile: aFileReference asFileReference mode: aWriteMode
]

{ #category : 'writing' }
GtPdfwFileSink >> abandon [
	"WRITER.md §W4.3: a failed export leaves no file; closing the stream also unlocks the part file for the next export"
	stream close.
	partFile ensureDelete
]

{ #category : 'accessing' }
GtPdfwFileSink >> contents [
	"The written bytes are not kept in memory (WRITER.md §W10.6): they are read back from the finished file"
	^file binaryContents
]

{ #category : 'accessing' }
GtPdfwFileSink >> file [
	^file
]

{ #category : 'writing' }
GtPdfwFileSink >> finish [
	stream close.
	file ensureDelete.
	partFile renameTo: file basename
]

{ #category : 'writing' }
GtPdfwFileSink >> nextPut: aByte [
	stream nextPut: aByte.
	position := position + 1
]

{ #category : 'writing' }
GtPdfwFileSink >> nextPutAll: aByteArray [
	stream nextPutAll: aByteArray.
	position := position + aByteArray size
]

{ #category : 'accessing' }
GtPdfwFileSink >> position [
	^position
]

{ #category : 'printing' }
GtPdfwFileSink >> printOn: aStream [
	aStream
		nextPutAll: 'file sink ';
		nextPutAll: file basename;
		nextPutAll: ', ';
		print: position;
		nextPutAll: ' bytes'
]

{ #category : 'initialization' }
GtPdfwFileSink >> setFile: aFileReference mode: aWriteMode [
	"WRITER.md §W4.3: written under <name>.part, so a failed export never leaves a file under the real name"
	file := aFileReference.
	mode := aWriteMode.
	partFile := file parent / (file basename , '.part').
	file parent ensureCreateDirectory.
	partFile ensureDelete.
	stream := partFile binaryWriteStream.
	position := 0
]
