"
I write one PDF file as it is produced: the header, numbered objects at recorded offsets, the cross-reference table and the trailer with its /ID. Per object I keep only its offset, the MD5 of its bytes and its kind.
"
Class {
	#name : 'GtPdfwFileWriter',
	#superclass : 'Object',
	#instVars : [
		'sink',
		'mode',
		'entries',
		'writingOrder',
		'xrefOffset',
		'documentId'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFileWriter class >> on: aByteSink [
	^self on: aByteSink mode: aByteSink mode
]

{ #category : 'instance creation' }
GtPdfwFileWriter class >> on: aByteSink mode: aWriteMode [
	^self new setSink: aByteSink mode: aWriteMode
]

{ #category : 'accessing' }
GtPdfwFileWriter >> documentId [
	^documentId
]

{ #category : 'accessing' }
GtPdfwFileWriter >> entries [
	^entries asArray
]

{ #category : 'private' }
GtPdfwFileWriter >> entryAt: anInteger [
	(anInteger between: 1 and: entries size)
		ifFalse: 
			[GtPdfwWriterError
				signal: 'Object ' , anInteger printString , ' was never reserved'].
	^entries at: anInteger
]

{ #category : 'accessing' }
GtPdfwFileWriter >> entryCount [
	^entries size
]

{ #category : 'writing' }
GtPdfwFileWriter >> finishWithRoot: aReference info: aReferenceOrNoInfo [
	entries do: [:each | each ensureWritten].
	xrefOffset := sink position.
	self writeXref.
	documentId := MD5 hashMessage: (ByteArray
						streamContents: [:aStream | writingOrder do: [:each | aStream nextPutAll: each md5]]).
	self writeTrailerWithRoot: aReference info: aReferenceOrNoInfo.
	sink finish
]

{ #category : 'views' }
GtPdfwFileWriter >> gtObjectsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Objects';
		question: 'Which objects has this writer written or reserved, where, of which kind and size?';
		priority: 10;
		items: [self writtenEntries , (self entries reject: [:each | each isWritten])];
		column: 'Number'
			text: [:each | each number]
			width: 60;
		column: 'Offset'
			text: [:each | each offsetText]
			width: 80;
		column: 'Kind'
			text: [:each | each kindText]
			width: 120;
		column: 'Size'
			text: [:each | each sizeTextIn: self]
			width: 60;
		column: 'MD5' text: [:each | each md5Text]
]

{ #category : 'testing' }
GtPdfwFileWriter >> isFinished [
	^documentId notEmpty
]

{ #category : 'accessing' }
GtPdfwFileWriter >> mode [
	^mode
]

{ #category : 'printing' }
GtPdfwFileWriter >> printOn: aStream [
	aStream
		nextPutAll: 'file writer, ';
		nextPutAll: mode description;
		nextPutAll: ', ';
		print: writingOrder size;
		nextPutAll: ' objects written'
]

{ #category : 'writing' }
GtPdfwFileWriter >> reserve [
	| reference |
	reference := GtPdfwReference number: entries size + 1.
	entries add: (GtPdfwReservedEntry number: reference number).
	^reference
]

{ #category : 'initialization' }
GtPdfwFileWriter >> setSink: aByteSink mode: aWriteMode [
	sink := aByteSink.
	mode := aWriteMode.
	entries := OrderedCollection new.
	writingOrder := OrderedCollection new.
	xrefOffset := 0.
	documentId := ByteArray new.
	self writeHeader
]

{ #category : 'accessing' }
GtPdfwFileWriter >> sink [
	^sink
]

{ #category : 'accessing' }
GtPdfwFileWriter >> sizeOf: aWrittenEntry [
	| index |
	index := writingOrder indexOf: aWrittenEntry.
	index < writingOrder size
		ifTrue: [^(writingOrder at: index + 1) offset - aWrittenEntry offset].
	^self isFinished
		ifTrue: [xrefOffset - aWrittenEntry offset]
		ifFalse: [sink position - aWrittenEntry offset]
]

{ #category : 'writing' }
GtPdfwFileWriter >> write: aValue as: aReference kind: aString [
	| bytes entry |
	(self entryAt: aReference number) ensureNotWritten.
	bytes := (GtPdfwIndirectObject reference: aReference value: aValue)
				pdfBytesIn: mode.
	aValue markWritten.
	entry := GtPdfwWrittenEntry
				number: aReference number
				offset: sink position
				md5: (MD5 hashMessage: bytes)
				kind: aString.
	entries at: aReference number put: entry.
	writingOrder add: entry.
	sink nextPutAll: bytes.
	^aReference
]

{ #category : 'writing' }
GtPdfwFileWriter >> writeHeader [
	"WRITER.md §W4.3: the second line has four bytes above 127, so that tools treat the file as binary"
	sink
		nextPutAscii: '%PDF-1.7';
		lf;
		nextPutAll: #[37 16rE2 16rE3 16rCF 16rD3];
		lf
]

{ #category : 'writing' }
GtPdfwFileWriter >> writeTrailerWithRoot: aReference info: aReferenceOrNoInfo [
	| trailer id |
	id := GtPdfwHexString bytes: documentId.
	trailer := GtPdfwDictionary new.
	trailer at: 'Size' put: (GtPdfwInteger value: entries size + 1).
	trailer at: 'Root' put: aReference.
	aReferenceOrNoInfo addAsInfoTo: trailer.
	trailer at: 'ID' put: (GtPdfwArray withAll: 
					{id.
					id}).
	sink
		nextPutAscii: 'trailer';
		lf.
	trailer writeOnOneLineOn: sink.
	sink
		lf;
		nextPutAscii: 'startxref';
		lf;
		nextPutAscii: xrefOffset printString;
		lf;
		nextPutAscii: '%%EOF';
		lf
]

{ #category : 'writing' }
GtPdfwFileWriter >> writeXref [
	"PDF 32000-1 §7.5.4: every xref entry is 20 bytes, ending with a space and LF"
	sink
		nextPutAscii: 'xref';
		lf;
		nextPutAscii: '0 ' , (entries size + 1) printString;
		lf;
		nextPutAscii: '0000000000 65535 f ';
		lf.
	entries do: 
			[:each |
			sink
				nextPutAscii: (each offset printPaddedWith: $0 to: 10) , ' 00000 n ';
				lf]
]

{ #category : 'accessing' }
GtPdfwFileWriter >> writtenEntries [
	^writingOrder asArray
]

{ #category : 'accessing' }
GtPdfwFileWriter >> writtenEntriesAfter: anInteger [
	^(writingOrder copyFrom: anInteger + 1 to: writingOrder size) asArray
]

{ #category : 'accessing' }
GtPdfwFileWriter >> writtenEntryCount [
	^writingOrder size
]

{ #category : 'accessing' }
GtPdfwFileWriter >> xrefOffset [
	^xrefOffset
]
