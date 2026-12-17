"
I check bytes written by GtPdfw with the PDF inspector GtPdfi and, when available, with mutool, and answer a GtPdfwOracleResult. I report each check I run, with the bytes it checked, to the current value of GtPdfwCurrentFileRecorder, which credits the whole file, when the check covered the whole file (performedCheck:title:subject:mismatches:coveringTheFile:). Checks 3 and 4 compare only the recorded pages: they are not run when no page is recorded, and reported only when every page is recorded; check 5 is reported only when it covers every page.
"
Class {
	#name : 'GtPdfwOracle',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'pageCount',
		'records'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'checking' }
GtPdfwOracle class >> assertedCheckOf: aFinishedExecution [
	"For the examples (WRITER.md §W14.2): checks 1-4 run and pass, or the failed assertion lists the mismatches"
	| result |
	result := self check: aFinishedExecution.
	self assert: result isSuccess description: [result mismatches printString].
	self assert: (result checks collect: [:each | each number])
		equals: #(1 2 3 4).
	^result
]

{ #category : 'checking' }
GtPdfwOracle class >> assertedCheckWithMutoolOf: aFinishedExecution [
	"For the mutool examples (WRITER.md §W14.2): checks 1-5 run and pass, check 5 as not run without mutool, or the failed assertion lists the mismatches"
	| result |
	result := self checkWithMutool: aFinishedExecution.
	self assert: result isSuccess description: [result mismatches printString].
	self assert: (result checks collect: [:each | each number])
		equals: #(1 2 3 4 5).
	^result
]

{ #category : 'instance creation' }
GtPdfwOracle class >> bytes: aByteArray pageCount: anInteger [
	^self new setBytes: aByteArray pageCount: anInteger records: #()
]

{ #category : 'checking' }
GtPdfwOracle class >> check: aFinishedExecution [
	^GtPdfwOracleResult
		checks: (self execution: aFinishedExecution) executionChecks
]

{ #category : 'checking' }
GtPdfwOracle class >> check: aByteArray pageCount: anInteger [
	^GtPdfwOracleResult
		checks: (self bytes: aByteArray pageCount: anInteger) scanChecks
]

{ #category : 'checking' }
GtPdfwOracle class >> check: aByteArray pageCount: anInteger records: aCollection [
	"Checks 1-4 on bytes and records that may come from different documents, for the examples that show what checks 3 and 4 reject"
	^GtPdfwOracleResult
		checks: (self new
				setBytes: aByteArray
				pageCount: anInteger
				records: aCollection) executionChecks
]

{ #category : 'checking' }
GtPdfwOracle class >> checkWithMutool: aFinishedExecution [
	| oracle |
	oracle := self execution: aFinishedExecution.
	^GtPdfwOracleResult checks: oracle executionChecks
				, {oracle mutoolCheckOfPages: (1 to: aFinishedExecution pageCount)}
]

{ #category : 'checking' }
GtPdfwOracle class >> checkWithMutool: aByteArray pageCount: anInteger [
	| oracle |
	oracle := self bytes: aByteArray pageCount: anInteger.
	^GtPdfwOracleResult
		checks: oracle scanChecks , {oracle mutoolCheckOfPages: (1 to: anInteger)}
]

{ #category : 'checking' }
GtPdfwOracle class >> checkWithMutool: aFinishedExecution pages: anInterval [
	^GtPdfwOracleResult
		checks: {(self execution: aFinishedExecution) mutoolCheckOfPages: anInterval}
]

{ #category : 'instance creation' }
GtPdfwOracle class >> execution: aFinishedExecution [
	^self new
		setBytes: aFinishedExecution bytes
		pageCount: aFinishedExecution pageCount
		records: aFinishedExecution records
]

{ #category : 'checks' }
GtPdfwOracle >> executionChecks [
	| document |
	document := self scannedDocument.
	^
	{self findingsCheckOf: document.
	self pageCountCheckOf: document.
	self operatorsCheckOf: document.
	self glyphTextsCheckOf: document}
]

{ #category : 'checks' }
GtPdfwOracle >> findingsCheckOf: aDocument [
	^self
		performedCheck: 1
		title: 'GtPdfi reads the file without findings'
		subject: aDocument
		mismatches: ((self unexpectedFindingsOf: aDocument)
				collect: [:each | self mismatch: 1 finding: each])
]

{ #category : 'checks' }
GtPdfwOracle >> formGlyphTextMismatchesOf: aPageRecord in: aDocument [
	"WRITER.md §W14.2 check 4: also for the text operations of the forms drawn on a recorded page"
	^self
		recordedFormsOf: aPageRecord
		in: aDocument
		do: 
			[:invocation :formRecord |
			(invocation contents operations
				select: [:each | each shownStrings notEmpty])
					flatCollect: [:each | self glyphTextMismatchesOf: each in: formRecord]]
]

{ #category : 'checks' }
GtPdfwOracle >> formInvocationsOf: aPageRecord in: aDocument [
	"A recorded page that GtPdfi does not find is already a mismatch of check 3"
	^(self
		pageOf: aPageRecord
		in: aDocument
		ifAbsent: [^#()]) contents
		formInvocations
]

{ #category : 'checks' }
GtPdfwOracle >> formOperatorMismatchesOf: aPageRecord in: aDocument [
	"WRITER.md §W14.2 check 3: the same for every form drawn on a recorded page, against its form record"
	^self
		recordedFormsOf: aPageRecord
		in: aDocument
		do: 
			[:invocation :formRecord |
			self
				operatorMismatchesOf: formRecord
				operations: invocation contents operations
				description: 'operators of the ' , formRecord printString
						, ' drawn on page ' , aPageRecord pageIndex printString]
]

{ #category : 'checks' }
GtPdfwOracle >> formRecordsByNumber [
	"WRITER.md §W6.7: a form's record is held by the record of its first form command, on whichever page that ran"
	| formRecords |
	formRecords := Dictionary new.
	records do: 
			[:each |
			each formRecords
				do: [:formRecord | formRecords at: formRecord formReference number put: formRecord]].
	^formRecords
]

{ #category : 'checks' }
GtPdfwOracle >> glyphTextMismatchesOf: anOperation in: aContentRecord [
	"WRITER.md §W14.2 check 4: the texts of the shown codes, through the font's codespace and text map, equal in order the texts of the glyph run of the command record whose bytes contain the operation (§W10.4)"
	| expected actual |
	expected := aContentRecord commandRecords
				detect: [:each | GtPdfwInspection record: each contains: anOperation]
				ifFound: [:each | each command glyphTexts asArray]
				ifNone: [#()].
	actual := (self shownTextsOf: anOperation) asArray.
	^expected = actual
		ifTrue: [#()]
		ifFalse: 
			[
			{GtPdfwOracleMismatch
				check: 4
				description: 'texts shown by operation ' , anOperation index printString
						, ' of the ' , aContentRecord printString
				expected: expected
				actual: actual
				subject: anOperation}]
]

{ #category : 'checks' }
GtPdfwOracle >> glyphTextMismatchesOfPage: aPageRecord in: aDocument [
	"A recorded page that GtPdfi does not find is already a mismatch of check 3"
	^((self
		pageOf: aPageRecord
		in: aDocument
		ifAbsent: [^#()]) operations
		select: [:each | each shownStrings notEmpty])
			flatCollect: [:each | self glyphTextMismatchesOf: each in: aPageRecord]
]

{ #category : 'checks' }
GtPdfwOracle >> glyphTextsCheckOf: aDocument [
	^self
		recordedPagesCheck: 4
		title: 'the texts of the codes each text operation shows are those of the glyph run its command wrote'
		subject: aDocument
		mismatches: (records flatCollect: 
					[:each |
					(self glyphTextMismatchesOfPage: each in: aDocument)
						, (self formGlyphTextMismatchesOf: each in: aDocument)])
]

{ #category : 'private' }
GtPdfwOracle >> isEveryPageRecorded [
	^records size = pageCount
]

{ #category : 'checks' }
GtPdfwOracle >> mismatch: anInteger finding: aFinding [
	^GtPdfwOracleMismatch
		check: anInteger
		description: 'finding'
		expected: 'none'
		actual: aFinding printString
		subject: aFinding
]

{ #category : 'checks' }
GtPdfwOracle >> mutoolCheckOfPages: anInterval [
	| backend document |
	backend := GtPdfiMutoolBackend rasterScale: 0.
	backend isAvailable
		ifFalse: 
			[^GtPdfwSkippedCheck
				number: 5
				title: self mutoolCheckTitle
				reason: 'not run: mutool is not available'].
	document := GtPdfiDocument bytes: bytes name: 'GtPdfw' backend: backend.
	^self
		performedCheck: 5
		title: self mutoolCheckTitle
		subject: document
		mismatches: (self mutoolMismatchesOf: document pages: anInterval)
		coveringTheFile: anInterval size = pageCount
]

{ #category : 'checks' }
GtPdfwOracle >> mutoolCheckTitle [
	^'mutool reads the file without repair, messages, findings or unattributed units'
]

{ #category : 'checks' }
GtPdfwOracle >> mutoolMismatchesOf: aDocument pages: anInterval [
	| mismatches |
	mismatches := OrderedCollection new.
	aDocument backendRepaired
		ifTrue: 
			[mismatches add: (GtPdfwOracleMismatch
						check: 5
						description: 'repaired by mutool'
						expected: false
						actual: true
						subject: aDocument dump)].
	aDocument dump runRecord distinctStderrLines do: 
			[:each |
			mismatches add: (GtPdfwOracleMismatch
						check: 5
						description: 'mutool message'
						expected: 'none'
						actual: each
						subject: aDocument dump)].
	(self unexpectedFindingsOf: aDocument)
		do: [:each | mismatches add: (self mismatch: 5 finding: each)].
	(anInterval select: [:each | each between: 1 and: aDocument pages size])
		do: 
			[:pageIndex |
			(aDocument pages at: pageIndex) rendering sourceRenderings do: 
					[:each |
					each attribution unattributed isEmpty
						ifFalse: 
							[mismatches add: (GtPdfwOracleMismatch
										check: 5
										description: 'unattributed units of ' , each title
										expected: 0
										actual: each attribution unattributed size
										subject: each)]]].
	^mismatches asArray
]

{ #category : 'checks' }
GtPdfwOracle >> operatorMismatchesOf: aPageRecord in: aDocument [
	"WRITER.md §W14.2 check 3, for a recorded page"
	| page |
	page := self
				pageOf: aPageRecord
				in: aDocument
				ifAbsent: 
					[^
					{GtPdfwOracleMismatch
						check: 3
						description: 'recorded page'
						expected: aPageRecord pageIndex
						actual: 'no such page'
						subject: aPageRecord}].
	^self
		operatorMismatchesOf: aPageRecord
		operations: page operations
		description: 'operators of page ' , aPageRecord pageIndex printString
]

{ #category : 'checking' }
GtPdfwOracle >> operatorMismatchesOf: aRecord operations: aCollectionOfOperations description: aString [
	"WRITER.md §W14.2 check 3: the operator names GtPdfi reads equal the concatenation of the record's operators"
	| expected actual |
	expected := ' ' join: aRecord operators.
	actual := ' '
				join: (aCollectionOfOperations collect: [:each | each name asString]).
	^expected = actual
		ifTrue: [#()]
		ifFalse: 
			[
			{GtPdfwOracleMismatch
				check: 3
				description: aString
				expected: expected
				actual: actual
				subject: aRecord}]
]

{ #category : 'checks' }
GtPdfwOracle >> operatorsCheckOf: aDocument [
	^self
		recordedPagesCheck: 3
		title: 'the operators of every recorded page and of its forms are those their command records wrote'
		subject: aDocument
		mismatches: (records flatCollect: 
					[:each |
					(self operatorMismatchesOf: each in: aDocument)
						, (self formOperatorMismatchesOf: each in: aDocument)])
]

{ #category : 'checks' }
GtPdfwOracle >> pageCountCheckOf: aDocument [
	^self
		performedCheck: 2
		title: 'GtPdfi finds the expected number of pages'
		subject: aDocument
		mismatches: (aDocument pages size = pageCount
				ifTrue: [#()]
				ifFalse: 
					[
					{GtPdfwOracleMismatch
						check: 2
						description: 'page count'
						expected: pageCount
						actual: aDocument pages size
						subject: aDocument}])
]

{ #category : 'checking' }
GtPdfwOracle >> pageOf: aPageRecord in: aDocument ifAbsent: aBlock [
	"The page GtPdfi read for a recorded page"
	^(aPageRecord pageIndex between: 1 and: aDocument pages size)
		ifTrue: [aDocument pages at: aPageRecord pageIndex]
		ifFalse: aBlock
]

{ #category : 'private' }
GtPdfwOracle >> performedCheck: anInteger title: aString subject: anObject mismatches: aCollection [
	^self
		performedCheck: anInteger
		title: aString
		subject: anObject
		mismatches: aCollection
		coveringTheFile: true
]

{ #category : 'private' }
GtPdfwOracle >> performedCheck: anInteger title: aString subject: anObject mismatches: aCollection coveringTheFile: aBoolean [
	"The current file recorder, which credits the whole file, learns which check ran on which bytes and whether it passed, when the check covered the whole file"
	| check |
	check := GtPdfwPerformedCheck
				number: anInteger
				title: aString
				subject: anObject
				mismatches: aCollection.
	aBoolean
		ifTrue: [GtPdfwCurrentFileRecorder value recordCheck: check ofBytes: bytes].
	^check
]

{ #category : 'checks' }
GtPdfwOracle >> recordedFormsOf: aPageRecord in: aDocument do: aBlock [
	"A form first written on a page that is not recorded has no form record, and is not checked"
	| formRecords |
	formRecords := self formRecordsByNumber.
	^(self formInvocationsOf: aPageRecord in: aDocument) flatCollect: 
			[:invocation |
			formRecords
				at: invocation contents form object number
				ifPresent: [:formRecord | aBlock value: invocation value: formRecord]
				ifAbsent: [#()]]
]

{ #category : 'private' }
GtPdfwOracle >> recordedPagesCheck: anInteger title: aString subject: anObject mismatches: aCollection [
	"Checks 3 and 4 compare only the recorded pages and their forms: without a recorded page they are not run"
	records isEmpty
		ifTrue: 
			[^GtPdfwSkippedCheck
				number: anInteger
				title: aString
				reason: 'not run: no page is recorded'].
	^self
		performedCheck: anInteger
		title: aString
		subject: anObject
		mismatches: aCollection
		coveringTheFile: self isEveryPageRecorded
]

{ #category : 'checks' }
GtPdfwOracle >> scanChecks [
	| document |
	document := self scannedDocument.
	^
	{self findingsCheckOf: document.
	self pageCountCheckOf: document}
]

{ #category : 'checks' }
GtPdfwOracle >> scannedDocument [
	^GtPdfiDocument
		bytes: bytes
		name: 'GtPdfw'
		backend: GtPdfiNoBackend new
]

{ #category : 'initialization' }
GtPdfwOracle >> setBytes: aByteArray pageCount: anInteger records: aCollection [
	bytes := aByteArray.
	pageCount := anInteger.
	records := aCollection asArray
]

{ #category : 'checks' }
GtPdfwOracle >> shownTextsOf: anOperation [
	| font |
	font := anOperation stateBefore font.
	^anOperation shownStrings flatCollect: 
			[:string |
			(font codespace codesOf: string bytes) collect: 
					[:code |
					| text |
					text := font textMap textOf: code.
					text isPresent ifTrue: [text text] ifFalse: ['']]]
]

{ #category : 'checks' }
GtPdfwOracle >> unexpectedFindingsOf: aDocument [
	"WRITER.md §W14.2 check 1: every finding is unexpected; GtPdfi keeps the data of an image filter such as DCTDecode encoded without a finding"
	^aDocument findings asArray
]
