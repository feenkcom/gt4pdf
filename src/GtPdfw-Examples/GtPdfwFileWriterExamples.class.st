"
I show the file writer and the document writer writing empty pages byte for byte, their errors, and the oracle checking the result.
"
Class {
	#name : 'GtPdfwFileWriterExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'helpers' }
GtPdfwFileWriterExamples class >> assert: anExecution fileSize: anInteger md5: aString id: anIdString startxref: anOffset [
	| bytes |
	bytes := anExecution bytes.
	self assert: bytes size equals: anInteger.
	self assert: (self md5Of: bytes) equals: aString.
	self assert: (self fileWriterOf: anExecution) documentId hex asUppercase
		equals: anIdString.
	self assert: (self fileWriterOf: anExecution) xrefOffset equals: anOffset
]

{ #category : 'helpers' }
GtPdfwFileWriterExamples class >> assert: anExecution hasObjects: anArray [
	"anArray holds, in writing order, {number. kind. offset. object MD5}"
	| entries |
	entries := (self fileWriterOf: anExecution) writtenEntries.
	self assert: entries size equals: anArray size.
	entries with: anArray
		do: 
			[:entry :expected |
			self assert: entry number equals: expected first.
			self assert: entry kind equals: expected second.
			self assert: entry offset equals: expected third.
			self assert: entry md5String equals: expected fourth]
]

{ #category : 'helpers' }
GtPdfwFileWriterExamples class >> assert: anExecution object: aNumber md5: aString [
	self
		assert: ((self fileWriterOf: anExecution) writtenEntries
				detect: [:each | each number = aNumber]) md5String
		equals: aString
]

{ #category : 'helpers' }
GtPdfwFileWriterExamples class >> assert: anExecution writes: anArray [
	"anArray holds, in writing order, {number. kind}"
	self
		assert: ((self fileWriterOf: anExecution) writtenEntries collect: 
					[:each |
					
					{each number.
					each kind}])
				asArray
		equals: anArray
]

{ #category : 'helpers' }
GtPdfwFileWriterExamples class >> fileWriterOf: anExecution [
	^anExecution target documentWriter fileWriter
]

{ #category : 'helpers' }
GtPdfwFileWriterExamples class >> md5Of: aByteArray [
	^(MD5 hashMessage: aByteArray) hex asUppercase
]

{ #category : 'support' }
GtPdfwFileWriterExamples >> assert: aDocumentWriter hasObjects: anArray [
	"anArray holds, in writing order, {number. kind. offset. object MD5}"
	| entries |
	entries := aDocumentWriter fileWriter writtenEntries.
	self assert: entries size equals: anArray size.
	entries with: anArray
		do: 
			[:entry :expected |
			self assert: entry number equals: expected first.
			self assert: entry kind equals: expected second.
			self assert: entry offset equals: expected third.
			self assert: entry md5String equals: expected fourth]
]

{ #category : 'support' }
GtPdfwFileWriterExamples >> assert: aDocumentWriter hasSize: aSize md5: aString id: anIdString startxref: anOffset [
	| bytes |
	bytes := self bytesOf: aDocumentWriter.
	self assert: bytes size equals: aSize.
	self assert: (self md5Of: bytes) equals: aString.
	self assert: aDocumentWriter fileWriter documentId hex asUppercase
		equals: anIdString.
	self assert: aDocumentWriter fileWriter xrefOffset equals: anOffset.
	self assert: ((bytes asString lines last: 4) first: 3)
		equals: 
			{'<< /Size ' , (aDocumentWriter fileWriter entryCount + 1) printString
				, ' /Root 1 0 R /ID [<' , anIdString
				, '> <' , anIdString
				, '>] >>'.
			'startxref'.
			anOffset printString}
]

{ #category : 'support' }
GtPdfwFileWriterExamples >> bytesOf: aDocumentWriter [
	^aDocumentWriter fileWriter sink contents
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> documentWithoutPages [
	<gtExample>
	^self
		writerErrorOf: [self writerOfEmptyPages: 0 in: GtPdfwReadableMode new]
		equals: 'A document needs at least one page'
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> emptyPage [
	<gtExample>
	| writer bytes |
	writer := self writerOfEmptyPages: 1 in: GtPdfwReadableMode new.
	bytes := self bytesOf: writer.
	self
		assert: writer
		hasSize: 523
		md5: '64E42B68AFD5F9A88E42B1EBFE6D48EA'
		id: '81739308C3566D06494397373E9C0275'
		startxref: 284.
	self assert: writer
		hasObjects: #(#(4 'Content' 15 'D6D101BFEDDC299F152EDA8CAAF4C9AD') #(3 'Page' 64 'EE051CC658A7196FB395088CD81FBD3C') #(2 'Pages' 178 '19B7D269AC9DC0FB7179433B88F67163') #(1 'Catalog' 235 '1F4FAAD23195E75198D65B00D9F478F7')).
	self assert: (bytes first: 15)
		equals: #[37 80 68 70 45 49 46 55 10 37 16rE2 16rE3 16rCF 16rD3 10].
	self assert: (bytes copyFrom: 65 to: 178) asString
		equals: (String lf
				join: #('3 0 obj' '<<' '/Type /Page' '/Parent 2 0 R' '/MediaBox [0 0 595.2756 841.8898]' '/Resources << >>' '/Contents 4 0 R' '>>' 'endobj' '')).
	self assert: writer pageCount equals: 1.
	^writer
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> emptyPageCompact [
	<gtExample>
	| writer |
	writer := self writerOfEmptyPages: 1 in: GtPdfwCompactMode new.
	self
		assert: writer
		hasSize: 523
		md5: '8B4CCD9B1A3314B733B919AC285E0E63'
		id: '9ADA843BFDF545BF9F3772CF85780810'
		startxref: 284.
	self assert: writer
		hasObjects: #(#(4 'Content' 15 'D6D101BFEDDC299F152EDA8CAAF4C9AD') #(3 'Page' 64 'E09A3F2EAC4769B804E8CEB5D11F3199') #(2 'Pages' 178 '19B7D269AC9DC0FB7179433B88F67163') #(1 'Catalog' 235 '1F4FAAD23195E75198D65B00D9F478F7')).
	self assert: ((self bytesOf: writer) asString lines
				includes: '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595.2756 841.8898] /Resources << >> /Contents 4 0 R >>').
	^writer
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> emptyPageOracle [
	<gtExample>
	| result |
	result := GtPdfwOracle check: (self bytesOf: self emptyPage) pageCount: 1.
	self assert: result isSuccess.
	self assert: (result checks collect: [:each | each number]) equals: #(1 2).
	^result
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> emptyPageRetainedState [
	<gtExample>
	| state |
	state := self emptyPage retainedState.
	self assert: (state countOf: 'objects (offset, MD5, kind)') equals: 4.
	self assert: (state countOf: 'page references') equals: 1.
	self assert: (self twoEmptyPages retainedState countOf: 'page references')
		equals: 2.
	^state
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> emptyPageToFile [
	<gtExample>
	| file writer bytes |
	file := FileLocator temp / 'gtpdfw' / 'empty-page.pdf'.
	file ensureDelete.
	writer := GtPdfwDocumentWriter
				on: (GtPdfwFileWriter on: (GtPdfwFileSink on: file)
						mode: GtPdfwReadableMode new).
	writer beginPage: GtPdfwPageSize a4.
	writer endPage.
	self assert: file exists not.
	writer finish.
	self assert: file exists.
	self assert: (file parent / 'empty-page.pdf.part') exists not.
	bytes := file binaryReadStreamDo: [:aStream | aStream upToEnd].
	self assert: (self md5Of: bytes) equals: '64E42B68AFD5F9A88E42B1EBFE6D48EA'.
	^writer
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> emptyPageWithMutool [
	<gtExample>
	| result |
	result := GtPdfwOracle checkWithMutool: (self bytesOf: self emptyPage)
				pageCount: 1.
	self assert: result isSuccess.
	self assert: (result checks collect: [:each | each number])
		equals: #(1 2 5).
	^result
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> emptyPageWrittenTwice [
	<gtExample>
	| first second |
	first := self emptyPage.
	second := self writerOfEmptyPages: 1 in: GtPdfwReadableMode new.
	self assert: (self bytesOf: second) equals: (self bytesOf: first).
	^second
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> failedWriteToFileLeavesNoPartFile [
	"WRITER.md §W4.3, §W6.2: a file export stopped by an error closes and deletes its part file, so that the next export of the same file can start"
	<gtExample>
	| file open closed |
	file := FileLocator temp / 'gtpdfw' / 'failed-write.pdf'.
	file ensureDelete.
	open := GtPdfwScript
				commands: {GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4}.
	self assert: (
			[open writeTo: file.
			#written] on: GtPdfwCommandError
					do: [:anError | #failed])
		equals: #failed.
	self assert: (file parent / 'failed-write.pdf.part') exists not.
	self assert: file exists not.
	closed := GtPdfwScript commands: 
					{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
					GtPdfwEndPageCommand new}.
	closed writeTo: file.
	self assert: file exists.
	self assert: (file binaryReadStreamDo: [:aStream | aStream upToEnd])
		equals: (closed pdfBytesIn: GtPdfwCompactMode new).
	^file
]

{ #category : 'support' }
GtPdfwFileWriterExamples >> md5Of: aByteArray [
	^(MD5 hashMessage: aByteArray) hex asUppercase
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> numberNeverReserved [
	<gtExample>
	| fileWriter |
	fileWriter := GtPdfwFileWriter on: GtPdfwMemorySink new
				mode: GtPdfwReadableMode new.
	^self writerErrorOf: 
			[fileWriter
				write: (GtPdfwInteger value: 1)
				as: (GtPdfwReference number: 1)
				kind: 'Info']
		equals: 'Object 1 was never reserved'
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> numberWrittenTwice [
	<gtExample>
	| fileWriter reference |
	fileWriter := GtPdfwFileWriter on: GtPdfwMemorySink new
				mode: GtPdfwReadableMode new.
	reference := fileWriter reserve.
	fileWriter
		write: (GtPdfwInteger value: 1)
		as: reference
		kind: 'Info'.
	^self writerErrorOf: 
			[fileWriter
				write: (GtPdfwInteger value: 2)
				as: reference
				kind: 'Info']
		equals: 'Object 1 is written twice'
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> oracleRejectsShiftedXref [
	<gtExample>
	| bytes result |
	bytes := (self bytesOf: self emptyPage) copy.
	bytes at: 16 put: $5 asInteger.
	result := GtPdfwOracle check: bytes pageCount: 1.
	self assert: (result checkNumbered: 1) isSuccess not.
	^result
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> oracleRejectsWrongPageCount [
	<gtExample>
	| result |
	result := GtPdfwOracle check: (self bytesOf: self emptyPage) pageCount: 2.
	self assert: result isSuccess not.
	self assert: (result checkNumbered: 1) isSuccess.
	self assert: (result checkNumbered: 2) mismatches size equals: 1.
	^result
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> pageNotEnded [
	<gtExample>
	| writer |
	writer := GtPdfwDocumentWriter
				on: (GtPdfwFileWriter on: GtPdfwMemorySink new mode: GtPdfwReadableMode new).
	writer beginPage: GtPdfwPageSize a4.
	self writerErrorOf: [writer beginPage: GtPdfwPageSize a4]
		equals: 'Page 1 is still open'.
	^self writerErrorOf: [writer finish] equals: 'Page 1 is still open'
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> reservedNumberNotWritten [
	<gtExample>
	| fileWriter |
	fileWriter := GtPdfwFileWriter on: GtPdfwMemorySink new
				mode: GtPdfwReadableMode new.
	fileWriter
		write: GtPdfwDictionary new
		as: fileWriter reserve
		kind: 'Catalog'.
	fileWriter reserve.
	^self writerErrorOf: 
			[fileWriter finishWithRoot: (GtPdfwReference number: 1)
				info: GtPdfwNoInfo new]
		equals: 'Object 2 was reserved but never written'
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> twoEmptyPages [
	<gtExample>
	| writer |
	writer := self writerOfEmptyPages: 2 in: GtPdfwReadableMode new.
	self
		assert: writer
		hasSize: 732
		md5: '5EE8FDF145F7901096E82BB6BE722CC9'
		id: '57445DBAB26CEAEEA5FBC8FFF4F089DB'
		startxref: 453.
	self assert: writer
		hasObjects: #(#(4 'Content' 15 'D6D101BFEDDC299F152EDA8CAAF4C9AD') #(3 'Page' 64 'EE051CC658A7196FB395088CD81FBD3C') #(6 'Content' 178 'F3BEB3F2E96797FA2ECD5A66D3012C0C') #(5 'Page' 227 'C7BE84C4CB800CCE1A89613E396B8B65') #(2 'Pages' 341 '6F5532395815B7D15E075092A86D259F') #(1 'Catalog' 404 '1F4FAAD23195E75198D65B00D9F478F7')).
	self assert: ((self bytesOf: writer) asString lines
				includes: '<< /Type /Pages /Kids [3 0 R 5 0 R] /Count 2 >>').
	self assert: (writer pageReferences collect: [:each | each number])
		equals: #(3 5).
	^writer
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> twoEmptyPagesCompactWithMutool [
	<gtExample>
	| writer result |
	writer := self writerOfEmptyPages: 2 in: GtPdfwCompactMode new.
	result := GtPdfwOracle checkWithMutool: (self bytesOf: writer) pageCount: 2.
	self assert: result isSuccess.
	^result
]

{ #category : 'examples' }
GtPdfwFileWriterExamples >> twoEmptyPagesOracle [
	<gtExample>
	| result |
	result := GtPdfwOracle check: (self bytesOf: self twoEmptyPages)
				pageCount: 2.
	self assert: result isSuccess.
	self
		assert: (GtPdfwOracle check: (self bytesOf: self emptyPageCompact)
				pageCount: 1) isSuccess.
	^result
]

{ #category : 'support' }
GtPdfwFileWriterExamples >> writerErrorOf: aBlock equals: aString [
	^GtPdfwValueExamples new writerErrorOf: aBlock equals: aString
]

{ #category : 'support' }
GtPdfwFileWriterExamples >> writerOfEmptyPages: anInteger in: aWriteMode [
	| writer |
	writer := GtPdfwDocumentWriter
				on: (GtPdfwFileWriter on: GtPdfwMemorySink new mode: aWriteMode).
	anInteger timesRepeat: 
			[writer beginPage: GtPdfwPageSize a4.
			writer endPage].
	writer finish.
	^writer
]
