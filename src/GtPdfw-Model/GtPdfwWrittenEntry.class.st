"
I am a written object: its offset in the file, the MD5 of its bytes and its kind.
"
Class {
	#name : 'GtPdfwWrittenEntry',
	#superclass : 'GtPdfwObjectEntry',
	#instVars : [
		'offset',
		'md5',
		'kind'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwWrittenEntry class >> number: anInteger offset: anOffset md5: aByteArray kind: aString [
	^self new
		setNumber: anInteger
		offset: anOffset
		md5: aByteArray
		kind: aString
]

{ #category : 'checking' }
GtPdfwWrittenEntry >> ensureNotWritten [
	GtPdfwWriterError
		signal: 'Object ' , number printString , ' is written twice'
]

{ #category : 'checking' }
GtPdfwWrittenEntry >> ensureWritten [
	
]

{ #category : 'testing' }
GtPdfwWrittenEntry >> isWritten [
	^true
]

{ #category : 'accessing' }
GtPdfwWrittenEntry >> kind [
	^kind
]

{ #category : 'printing' }
GtPdfwWrittenEntry >> kindText [
	^kind
]

{ #category : 'accessing' }
GtPdfwWrittenEntry >> md5 [
	^md5
]

{ #category : 'accessing' }
GtPdfwWrittenEntry >> md5String [
	^String streamContents: 
			[:aStream |
			md5 do: [:each | aStream nextPutAll: (GtPdfwValue hexOf: each digits: 2)]]
]

{ #category : 'printing' }
GtPdfwWrittenEntry >> md5Text [
	^self md5String
]

{ #category : 'accessing' }
GtPdfwWrittenEntry >> offset [
	^offset
]

{ #category : 'printing' }
GtPdfwWrittenEntry >> offsetText [
	^offset printString
]

{ #category : 'printing' }
GtPdfwWrittenEntry >> printOn: aStream [
	aStream
		nextPutAll: 'object ';
		print: number;
		space;
		nextPutAll: kind;
		nextPutAll: ' at ';
		print: offset
]

{ #category : 'initialization' }
GtPdfwWrittenEntry >> setNumber: anInteger offset: anOffset md5: aByteArray kind: aString [
	number := anInteger.
	offset := anOffset.
	md5 := aByteArray.
	kind := aString
]

{ #category : 'printing' }
GtPdfwWrittenEntry >> sizeTextIn: aFileWriter [
	^(aFileWriter sizeOf: self) printString
]
