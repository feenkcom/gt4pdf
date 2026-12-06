"
I am an object number that has been reserved but not written yet.
"
Class {
	#name : 'GtPdfwReservedEntry',
	#superclass : 'GtPdfwObjectEntry',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'checking' }
GtPdfwReservedEntry >> ensureNotWritten [
	
]

{ #category : 'checking' }
GtPdfwReservedEntry >> ensureWritten [
	GtPdfwWriterError
		signal: 'Object ' , number printString , ' was reserved but never written'
]

{ #category : 'testing' }
GtPdfwReservedEntry >> isWritten [
	^false
]

{ #category : 'printing' }
GtPdfwReservedEntry >> kindText [
	^'reserved'
]

{ #category : 'printing' }
GtPdfwReservedEntry >> md5Text [
	^''
]

{ #category : 'printing' }
GtPdfwReservedEntry >> offsetText [
	^''
]

{ #category : 'printing' }
GtPdfwReservedEntry >> printOn: aStream [
	aStream
		nextPutAll: 'object ';
		print: number;
		nextPutAll: ' reserved'
]

{ #category : 'printing' }
GtPdfwReservedEntry >> sizeTextIn: aFileWriter [
	^''
]
