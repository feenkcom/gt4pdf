"
I am a PDF file written by an execution or a document writer, as the examples check it: its bytes, MD5, document ID, xref offset and trailer, and its objects in writing order. I am the one place for these checks, so every example checks a written file the same way.
"
Class {
	#name : 'GtPdfwWrittenFile',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'fileWriter'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'instance creation' }
GtPdfwWrittenFile class >> bytes: aByteArray fileWriter: aFileWriter [
	^self new setBytes: aByteArray fileWriter: aFileWriter
]

{ #category : 'accessing' }
GtPdfwWrittenFile class >> md5Of: aByteArray [
	"The MD5 as the examples and EXPECTED-FACTS write it: upper-case hex"
	^(MD5 hashMessage: aByteArray) hex asUppercase
]

{ #category : 'instance creation' }
GtPdfwWrittenFile class >> of: anExecution [
	^self bytes: anExecution bytes
		fileWriter: anExecution target documentWriter fileWriter
]

{ #category : 'instance creation' }
GtPdfwWrittenFile class >> ofDocumentWriter: aDocumentWriter [
	^self bytes: aDocumentWriter fileWriter sink contents
		fileWriter: aDocumentWriter fileWriter
]

{ #category : 'asserting' }
GtPdfwWrittenFile >> assertObject: aNumber md5: aString [
	self assert: (self md5OfObject: aNumber) equals: aString
]

{ #category : 'asserting' }
GtPdfwWrittenFile >> assertObjects: anArray [
	"anArray holds, in writing order, {number. kind. offset. object MD5}"
	self assert: self writtenObjects equals: anArray
]

{ #category : 'asserting' }
GtPdfwWrittenFile >> assertSize: anInteger md5: aString id: anIdString [
	self assert: bytes size equals: anInteger.
	self assert: self md5 equals: aString.
	self assert: self documentIdHex equals: anIdString
]

{ #category : 'asserting' }
GtPdfwWrittenFile >> assertSize: anInteger md5: aString id: anIdString startxref: anOffset [
	"The exact trailer of a document without information: the size of the xref table and the document ID, then startxref and the offset"
	self assertSize: anInteger md5: aString id: anIdString.
	self assert: self xrefOffset equals: anOffset.
	self assert: self trailerLines
		equals: 
			{'<< /Size ' , (fileWriter entryCount + 1) printString
				, ' /Root 1 0 R /ID [<' , anIdString
				, '> <' , anIdString
				, '>] >>'.
			'startxref'.
			anOffset printString}
]

{ #category : 'asserting' }
GtPdfwWrittenFile >> assertWrites: anArray [
	"anArray holds, in writing order, {number. kind}"
	self assert: self writtenKinds equals: anArray
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> bytesOfObject: aNumber [
	"The bytes of an object, from its number to the LF after endobj, read back from the file"
	| entries entry index stop |
	entries := fileWriter writtenEntries.
	entry := self entryOfObject: aNumber.
	index := entries indexOf: entry.
	stop := index < entries size
				ifTrue: [(entries at: index + 1) offset]
				ifFalse: [fileWriter xrefOffset].
	^bytes copyFrom: entry offset + 1 to: stop
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> documentIdHex [
	^fileWriter documentId hex asUppercase
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> entryOfObject: aNumber [
	^fileWriter writtenEntries detect: [:each | each number = aNumber]
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> fileWriter [
	^fileWriter
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> md5 [
	^self class md5Of: bytes
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> md5OfObject: aNumber [
	^(self entryOfObject: aNumber) md5String
]

{ #category : 'printing' }
GtPdfwWrittenFile >> printOn: aStream [
	aStream
		nextPutAll: 'written file of ';
		print: bytes size;
		nextPutAll: ' bytes'
]

{ #category : 'initialization' }
GtPdfwWrittenFile >> setBytes: aByteArray fileWriter: aFileWriter [
	bytes := aByteArray.
	fileWriter := aFileWriter
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> textOfObject: aNumber [
	^(self bytesOfObject: aNumber) asString
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> trailerLines [
	"The trailer dictionary, startxref and the xref offset"
	^((bytes asString lines last: 4) first: 3) asArray
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> writtenKinds [
	"In writing order, {number. kind}"
	^(fileWriter writtenEntries collect: 
			[:each |
			
			{each number.
			each kind}])
		asArray
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> writtenObjects [
	"In writing order, {number. kind. offset. object MD5}"
	^(fileWriter writtenEntries collect: 
			[:each |
			
			{each number.
			each kind.
			each offset.
			each md5String}])
		asArray
]

{ #category : 'accessing' }
GtPdfwWrittenFile >> xrefOffset [
	^fileWriter xrefOffset
]
