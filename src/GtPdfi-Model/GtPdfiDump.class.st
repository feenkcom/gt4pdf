"
I am the backend layer of a document, read from a dump: backend name and version, document facts, the backend object table and trailer, the page dumps and the run record. I give GtPdfiDocument its effective object table, trailer and pages, and add findings for a repaired document, backend messages, streams the backend could not decode, and objects found in only one of the scan and the backend or a stream in only one.
"
Class {
	#name : 'GtPdfiDump',
	#superclass : 'Object',
	#instVars : [
		'backendName',
		'backendVersion',
		'fileName',
		'byteSize',
		'pdfVersion',
		'pageCount',
		'repaired',
		'needsPassword',
		'trailer',
		'objectCount',
		'table',
		'pages',
		'runRecord'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDump class >> backendName: aName backendVersion: aVersion fileName: aFileName byteSize: aSize pdfVersion: aPdfVersion pageCount: aPageCount repaired: aBoolean needsPassword: anotherBoolean trailer: aTrailer objectCount: anObjectCount table: aTable pages: aCollection runRecord: aRunRecord [
	^self new
		setBackendName: aName
		backendVersion: aVersion
		fileName: aFileName
		byteSize: aSize
		pdfVersion: aPdfVersion
		pageCount: aPageCount
		repaired: aBoolean
		needsPassword: anotherBoolean
		trailer: aTrailer
		objectCount: anObjectCount
		table: aTable
		pages: aCollection
		runRecord: aRunRecord
]

{ #category : 'building' }
GtPdfiDump >> addBackendMessageFindingsTo: aDocument [
	(runRecord distinctStderrLines
		reject: [:each | self isExtractorWalkMessage: each]) do: 
				[:each |
				aDocument addFinding: (GtPdfiBackendMessageFinding
							subject: aDocument
							range: GtPdfiNoRange new
							description: each)]
]

{ #category : 'building' }
GtPdfiDump >> addDecodeFailureFindingsTo: aDocument [
	table objects do: 
			[:each |
			each value decodeFailureDo: 
					[:reason |
					| object |
					object := aDocument table resolve: each number.
					aDocument addFinding: (GtPdfiStreamDecodeFailedFinding
								subject: object
								range: object range
								description: 'object ' , each number printString
										, ': the backend could not decode the stream (' , reason
										, ')')]]
]

{ #category : 'building' }
GtPdfiDump >> addFindingsTo: aDocument [
	repaired
		ifTrue: 
			[aDocument addFinding: (GtPdfiBackendRepairedFinding
						subject: aDocument
						range: GtPdfiNoRange new
						description: backendName , ' repaired the document')].
	self addBackendMessageFindingsTo: aDocument.
	self addDecodeFailureFindingsTo: aDocument.
	self addMismatchFindingsTo: aDocument
]

{ #category : 'document' }
GtPdfiDump >> addMismatchFindingsTo: aDocument [
	| scanned |
	scanned := aDocument scan table.
	scanned objects do: 
			[:each |
			(table includesNumber: each number)
				ifFalse: 
					[aDocument addFinding: (GtPdfiObjectMismatchFinding
								subject: each
								range: each range
								description: 'object ' , each number printString
										, ' is in the scan but not in the backend')]].
	aDocument table objects do: 
			[:each |
			(scanned includesNumber: each number)
				ifFalse: 
					[aDocument addFinding: (GtPdfiObjectMismatchFinding
								subject: each
								range: each range
								description: 'object ' , each number printString
										, ' is in the backend but not in the scan')]
				ifTrue: 
					[(scanned resolve: each number) isStream = each isStream
						ifFalse: 
							[aDocument addFinding: (GtPdfiObjectMismatchFinding
										subject: each
										range: each range
										description: 'object ' , each number printString
												, ' is a stream in one layer only')]]]
]

{ #category : 'accessing' }
GtPdfiDump >> backendDescription [
	^backendName , ' ' , backendVersion
]

{ #category : 'accessing' }
GtPdfiDump >> backendName [
	^backendName
]

{ #category : 'accessing' }
GtPdfiDump >> backendVersion [
	^backendVersion
]

{ #category : 'accessing' }
GtPdfiDump >> byteSize [
	^byteSize
]

{ #category : 'document' }
GtPdfiDump >> effectiveTableFor: aDocument [
	"§5.5: one entry per backend object, with the range, revision and location of the scanned object of that number"
	| effective |
	effective := GtPdfiObjectTable new.
	table objects do: 
			[:each |
			| scanned |
			scanned := aDocument scan table resolve: each number.
			effective at: each number
				put: (GtPdfiIndirectObject
						number: each number
						generation: scanned generation
						value: (each value effectiveCopyWithScanned: scanned value)
						range: scanned range
						revision: scanned revision
						location: scanned location
						table: effective)].
	^effective
]

{ #category : 'document' }
GtPdfiDump >> effectiveTrailerFor: aDocument [
	^GtPdfiTrailer
		dictionary: trailer dictionary copy
		range: GtPdfiNoRange new
		table: aDocument table
]

{ #category : 'accessing' }
GtPdfiDump >> fileName [
	^fileName
]

{ #category : 'views' }
GtPdfiDump >> gtObjectsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		objects: [table objects]
		on: aView
		title: 'Objects'
		priority: 20)
		question: 'Which indirect objects did the backend report in this dump?';
		yourself
]

{ #category : 'views' }
GtPdfiDump >> gtPagesFor: aView [
	<gtView>
	^(aView list)
		title: 'Pages';
		question: 'Which pages does this dump contain, and which of them failed?';
		priority: 30;
		items: [pages];
		itemText: [:each | each printString]
]

{ #category : 'views' }
GtPdfiDump >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Backend' -> self backendDescription.
			'File name' -> fileName.
			'Byte size' -> byteSize.
			'PDF version' -> pdfVersion.
			'Pages' -> pageCount.
			'Repaired' -> repaired.
			'Needs password' -> needsPassword.
			'Objects count' -> objectCount.
			'Trailer' -> trailer.
			'Run record' -> runRecord}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which backend produced this dump, and what does it report about the file, its pages and objects?';
		yourself
]

{ #category : 'building' }
GtPdfiDump >> isExtractorWalkMessage: aLine [
	"INSTRUCTIONS §4.4: the extractor resolves every object number; for a number the dump lists as missing MuPDF prints these lines (f18)"
	| number |
	((aLine includesSubstring: 'cannot find object in xref (')
		or: [aLine includesSubstring: 'cannot load object (']) ifFalse: [^false].
	number := (aLine copyAfterLast: $() substrings first.
	^number isAllDigits and: [(table resolve: number asNumber) isMissing]
]

{ #category : 'testing' }
GtPdfiDump >> isPresent [
	^true
]

{ #category : 'accessing' }
GtPdfiDump >> needsPassword [
	^needsPassword
]

{ #category : 'accessing' }
GtPdfiDump >> objectCount [
	^objectCount
]

{ #category : 'accessing' }
GtPdfiDump >> pageCount [
	^pageCount
]

{ #category : 'accessing' }
GtPdfiDump >> pages [
	^pages
]

{ #category : 'document' }
GtPdfiDump >> pagesFor: aDocument [
	| walked |
	walked := aDocument pageTreeObjects.
	^pages collect: [:each | each pageFor: aDocument walked: walked]
]

{ #category : 'accessing' }
GtPdfiDump >> pdfVersion [
	^pdfVersion
]

{ #category : 'printing' }
GtPdfiDump >> printOn: aStream [
	aStream
		nextPutAll: 'dump by ';
		nextPutAll: self backendDescription;
		nextPutAll: ' (';
		print: pageCount;
		nextPutAll: ' pages, ';
		print: objectCount;
		nextPutAll: ' objects)'
]

{ #category : 'accessing' }
GtPdfiDump >> repaired [
	^repaired
]

{ #category : 'accessing' }
GtPdfiDump >> runRecord [
	^runRecord
]

{ #category : 'initialization' }
GtPdfiDump >> setBackendName: aName backendVersion: aVersion fileName: aFileName byteSize: aSize pdfVersion: aPdfVersion pageCount: aPageCount repaired: aBoolean needsPassword: anotherBoolean trailer: aTrailer objectCount: anObjectCount table: aTable pages: aCollection runRecord: aRunRecord [
	backendName := aName.
	backendVersion := aVersion.
	fileName := aFileName.
	byteSize := aSize.
	pdfVersion := aPdfVersion.
	pageCount := aPageCount.
	repaired := aBoolean.
	needsPassword := anotherBoolean.
	trailer := aTrailer.
	objectCount := anObjectCount.
	table := aTable.
	pages := aCollection asArray.
	runRecord := aRunRecord
]

{ #category : 'accessing' }
GtPdfiDump >> table [
	^table
]

{ #category : 'accessing' }
GtPdfiDump >> trailer [
	^trailer
]
