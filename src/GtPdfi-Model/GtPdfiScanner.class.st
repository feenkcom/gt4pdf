"
I read the bytes of a PDF file myself, without the backend, and build a GtPdfiScan. I split the file into segments, read objects, xref tables and streams, object stream members and trailers, group the segments into revisions and build the object table; a stream whose /Filter or /DecodeParms refers to objects is decoded once that table exists. I check startxref, /Prev and the xref entries, recording findings; scan: scans again with GtPdfiEncryptedStreamDecoder when the file is encrypted.
"
Class {
	#name : 'GtPdfiScanner',
	#superclass : 'Object',
	#instVars : [
		'file',
		'bytes',
		'parser',
		'decoder',
		'position',
		'scan',
		'revision',
		'revisionStartPosition',
		'revisionStartSegments',
		'revisionStartFindings',
		'pendingXrefTable'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiScanner class >> file: aGtPdfiFile decoder: aDecoder [
	^self new setFile: aGtPdfiFile decoder: aDecoder
]

{ #category : 'scanning' }
GtPdfiScanner class >> scan: aGtPdfiFile [
	| scan |
	scan := (self file: aGtPdfiFile decoder: GtPdfiStreamDecoder new) scan.
	^scan hasEncryption
		ifTrue: 
			[(self file: aGtPdfiFile decoder: GtPdfiEncryptedStreamDecoder new) scan]
		ifFalse: [scan]
]

{ #category : 'objects' }
GtPdfiScanner >> addDecodeFailure: aReason for: anObject [
	scan addFinding: (GtPdfiStreamDecodeFailedFinding
				subject: anObject
				range: anObject range
				description: 'object ' , anObject number printString , ': ' , aReason)
]

{ #category : 'objects' }
GtPdfiScanner >> addFindingsOf: aReader for: aSegment [
	aReader nonStandardEol
		ifTrue: 
			[scan addFinding: (GtPdfiNonStandardStreamEolFinding
						subject: aSegment
						range: aSegment range
						description: 'object ' , aReader number printString
								, ': stream is not followed by CRLF or LF')].
	aReader lengthMismatch
		ifTrue: 
			[scan addFinding: (GtPdfiStreamLengthFinding
						subject: aSegment
						range: aSegment range
						description: 'object ' , aReader number printString
								, ': /Length does not end at endstream; the data ends at the first endstream')].
	aReader malformed
		ifTrue: 
			[scan addFinding: (GtPdfiMalformedObjectFinding
						subject: aSegment
						range: aSegment range
						description: 'object ' , aReader number printString , ' is malformed')]
]

{ #category : 'objects' }
GtPdfiScanner >> addObjectFrom: aReader [
	| object segment |
	object := GtPdfiIndirectObject
				number: aReader number
				generation: aReader generation
				value: (self valueFrom: aReader)
				range: aReader range
				revision: revision
				location: (GtPdfiFileLocation offset: aReader start)
				table: scan table.
	segment := self addSegment: (GtPdfiObjectSegment
						object: object
						members: (self objectStreamMembersOf: object)
						xrefSections: (self xrefStreamSectionsOf: object)).
	self addFindingsOf: aReader for: segment.
	object value reportUndecodedFor: object to: self
]

{ #category : 'segments' }
GtPdfiScanner >> addSegment: aSegment [
	scan addSegment: aSegment.
	revision addSegment: aSegment.
	^aSegment
]

{ #category : 'segments' }
GtPdfiScanner >> addUnrecognizedFrom: aStart to: aStop [
	| segment |
	segment := self addSegment: (GtPdfiUnrecognizedSegment
						range: (self rangeFrom: aStart to: aStop)).
	scan addFinding: (GtPdfiUnrecognizedBytesFinding
				subject: segment
				range: segment range
				description: (aStop - aStart) printString , ' unrecognized bytes at '
						, aStart printString)
]

{ #category : 'objects' }
GtPdfiScanner >> addUnsupportedFeature: aString subject: anObject [
	(scan findings anySatisfy: [:each | each isUnsupportedFeature: aString])
		ifTrue: [^self].
	scan addFinding: (GtPdfiUnsupportedFeatureFinding
				subject: anObject
				range: anObject range
				description: aString)
]

{ #category : 'xref streams' }
GtPdfiScanner >> addXrefStreamEntryNumber: aNumber at: aStart widths: widths in: aDecodedStream to: entries [
	| fields range |
	fields := self
				fieldsAt: aStart
				widths: widths
				in: aDecodedStream bytes.
	range := GtPdfiByteRange
				source: aDecodedStream
				start: aStart
				stop: aStart + (widths inject: 0 into: [:sum :each | sum + each]).
	(fields at: 1) = 0
		ifTrue: 
			[^entries add: (GtPdfiFreeXrefEntry
						scan: scan
						number: aNumber
						generation: (fields at: 3)
						nextFree: (fields at: 2)
						range: range)].
	(fields at: 1) = 1
		ifTrue: 
			[^entries add: (self
						inUseEntryNumber: aNumber
						generation: (fields at: 3)
						offset: (fields at: 2)
						range: range)].
	(fields at: 1) = 2
		ifTrue: 
			[^entries add: (GtPdfiCompressedXrefEntry
						scan: scan
						number: aNumber
						streamNumber: (fields at: 2)
						index: (fields at: 3)
						range: range)]
]

{ #category : 'finishing' }
GtPdfiScanner >> buildEffectiveTable [
	"§6.10: the last definition in file order wins; a number whose latest xref entry is free is removed"
	scan objects do: [:each | scan table at: each number put: each].
	self latestXrefEntries
		do: [:each | each isFree ifTrue: [scan table removeNumber: each number]]
]

{ #category : 'bytes' }
GtPdfiScanner >> byteAt: anOffset [
	^(anOffset >= 0 and: [anOffset < bytes size])
		ifTrue: [bytes at: anOffset + 1]
		ifFalse: [-1]
]

{ #category : 'finishing' }
GtPdfiScanner >> checkPrevOffsets [
	scan xrefSections do: 
			[:each |
			(each hasPrev and: [(scan isXrefSectionStartAt: each prevOffset) not])
				ifTrue: 
					[scan addFinding: (GtPdfiStartxrefMismatchFinding
								subject: each
								range: each range
								description: '/Prev ' , each prevValue printString , ' of '
										, each printString , ': no xref section starts there')]]
]

{ #category : 'finishing' }
GtPdfiScanner >> checkStartxrefs [
	self checkedStartxrefSegments do: 
			[:each |
			(scan isXrefSectionStartAt: each offset)
				ifFalse: 
					[scan addFinding: (GtPdfiStartxrefMismatchFinding
								subject: each
								range: each range
								description: 'startxref ' , each offset printString
										, ': no xref section starts there')]]
]

{ #category : 'finishing' }
GtPdfiScanner >> checkXrefEntries [
	scan xrefSections do: 
			[:section |
			self checkZeroOffsetEntriesOf: section.
			section entries do: 
					[:entry |
					entry isConsistent
						ifFalse: 
							[scan addFinding: (GtPdfiXrefOffsetDriftFinding
										subject: entry
										range: entry range
										description: 'xref entry ' , entry printString , ': '
												, entry driftDescription)]]]
]

{ #category : 'finishing' }
GtPdfiScanner >> checkZeroOffsetEntriesOf: aSection [
	"INSTRUCTIONS §6 rule 9: one finding per section with in-use entries at offset 0"
	| entries |
	entries := aSection entries select: [:each | each isZeroOffset].
	entries isEmpty ifTrue: [^self].
	scan addFinding: (GtPdfiZeroOffsetXrefEntryFinding
				subject: aSection
				range: aSection range
				description: entries size printString
						, ' in-use entries at offset 0, deleted objects written as in use (objects '
							, (', ' join: (entries collect: [:each | each number printString])) , ')')
]

{ #category : 'finishing' }
GtPdfiScanner >> checkedStartxrefSegments [
	"§6 rule 9: readers ignore the startxref of a linearized file's first-page section (ISO 32000-1 Annex F); writers often write 0"
	^scan isLinearized
		ifTrue: [scan startxrefSegments allButFirst]
		ifFalse: [scan startxrefSegments]
]

{ #category : 'segments' }
GtPdfiScanner >> closeRevision [
	scan addRevision: revision.
	self startRevision
]

{ #category : 'finishing' }
GtPdfiScanner >> closeRevisionWithoutEof [
	scan addRevision: revision.
	scan addFinding: (GtPdfiMissingEofFinding
				subject: revision
				range: GtPdfiNoRange new
				description: self missingEofDescription)
]

{ #category : 'objects' }
GtPdfiScanner >> decode: aByteArray dictionary: aDictionary number: anInteger [
	"PDF 32000-1 §7.3.10: references in /Filter and /DecodeParms resolve in the object table, which exists only at the end of the scan (decodeDeferredStreams)"
	^(decoder refersToObjects: aDictionary)
		ifTrue: [GtPdfiUndecodedStream reason: 'decoded at the end of the scan']
		ifFalse: 
			[decoder
				decode: aByteArray
				dictionary: aDictionary
				name: (self decodedNameOf: anInteger)]
]

{ #category : 'finishing' }
GtPdfiScanner >> decodeDeferredStreams [
	"PDF 32000-1 §7.3.10: the streams whose /Filter or /DecodeParms refer to objects are decoded once the table they resolve in is built"
	scan objects
		do: [:each | each value decodeDeferredWith: decoder for: each to: self]
]

{ #category : 'objects' }
GtPdfiScanner >> decodedNameOf: anInteger [
	^'object ' , anInteger printString , ' decoded'
]

{ #category : 'bytes' }
GtPdfiScanner >> digitsEndAt: anOffset [
	| cursor |
	cursor := anOffset.
	[self isDigit: (self byteAt: cursor)] whileTrue: [cursor := cursor + 1].
	^cursor
]

{ #category : 'objects' }
GtPdfiScanner >> endobjEndFrom: anOffset ifNone: aBlock [
	| limit found |
	limit := self nextConstructLineStartAfter: anOffset.
	found := self indexOf: 'endobj' from: anOffset.
	^(found >= 0 and: [found < limit]) ifTrue: [found + 6] ifFalse: aBlock
]

{ #category : 'segments' }
GtPdfiScanner >> endsFirstPageSection [
	"§6 rule 8: in a linearized file the first %%EOF ends the first-page section; the first revision goes on to the next %%EOF"
	^scan revisions isEmpty and: 
			[scan isLinearized
				and: [(revision segments select: [:each | each isEof]) size = 1]]
]

{ #category : 'bytes' }
GtPdfiScanner >> eolLengthAt: anOffset [
	(self byteAt: anOffset) = 13
		ifTrue: [^(self byteAt: anOffset + 1) = 10 ifTrue: [2] ifFalse: [1]].
	^(self byteAt: anOffset) = 10 ifTrue: [1] ifFalse: [0]
]

{ #category : 'xref streams' }
GtPdfiScanner >> fieldsAt: aStart widths: widths in: aByteArray [
	"§6.6: a field of width 0 takes its default, type 1 for field 1 and 0 for fields 2 and 3"
	| cursor |
	cursor := aStart.
	^widths withIndexCollect: 
			[:width :index |
			| value |
			value := width = 0
						ifTrue: [index = 1 ifTrue: [1] ifFalse: [0]]
						ifFalse: 
							[(aByteArray copyFrom: cursor + 1 to: cursor + width) inject: 0
								into: [:sum :byte | sum * 256 + byte]].
			cursor := cursor + width.
			value]
]

{ #category : 'accessing' }
GtPdfiScanner >> file [
	^file
]

{ #category : 'finishing' }
GtPdfiScanner >> finishRevisions [
	scan revisions isEmpty ifTrue: [^self closeRevisionWithoutEof].
	(revision segments anySatisfy: [:each | each isObjectSegment])
		ifTrue: [self rescanTail]
]

{ #category : 'finishing' }
GtPdfiScanner >> finishScan [
	self buildEffectiveTable.
	self decodeDeferredStreams.
	self checkXrefEntries.
	self checkStartxrefs.
	self checkPrevOffsets.
	scan hasEncryption
		ifTrue: [self addUnsupportedFeature: 'encryption' subject: scan lastTrailer]
]

{ #category : 'header' }
GtPdfiScanner >> headerOffset [
	0 to: (1023 min: bytes size - 1)
		do: [:offset | (self isHeaderAt: offset) ifTrue: [^offset]].
	^-1
]

{ #category : 'header' }
GtPdfiScanner >> headerVersion [
	| offset |
	offset := self headerOffset.
	^offset < 0
		ifTrue: [GtPdfiNoVersion new]
		ifFalse: 
			[GtPdfiVersion
				fromString: (self stringFrom: offset + 5 to: (self versionEndAt: offset + 5))]
]

{ #category : 'xref tables' }
GtPdfiScanner >> inUseEntryNumber: aNumber generation: aGeneration offset: anOffset range: aRange [
	"INSTRUCTIONS §6 rule 9: an in-use entry at offset 0 is a deleted object, not a drifted one"
	^anOffset = 0
		ifTrue: 
			[GtPdfiZeroOffsetXrefEntry
				scan: scan
				number: aNumber
				generation: aGeneration
				range: aRange]
		ifFalse: 
			[GtPdfiInUseXrefEntry
				scan: scan
				number: aNumber
				generation: aGeneration
				offset: anOffset
				range: aRange]
]

{ #category : 'bytes' }
GtPdfiScanner >> indexOf: aString from: anOffset [
	anOffset >= bytes size ifTrue: [^-1].
	^(bytes indexOfSubCollection: aString asByteArray
		startingAt: (anOffset max: 0) + 1) - 1
]

{ #category : 'objects' }
GtPdfiScanner >> indirectLengthNumber: aNumber generation: aGeneration before: anOffset [
	"§6.3: the definition nearest before the stream object, else the first one after it"
	| definition |
	definition := (scan objectSegments
				select: [:each | each matchesNumber: aNumber generation: aGeneration])
					ifEmpty: 
						[self
							objectHeaderOffsetNumber: aNumber
							generation: aGeneration
							after: anOffset]
					ifNotEmpty: [:found | found last range start].
	definition < 0 ifTrue: [^-1].
	^
	[(parser
		parseValueAt: (self objectHeaderEndAt: definition requiringDelimiter: true))
			integerOr: -1]
			on: GtPdfiParseFailure
			do: [:failure | -1]
]

{ #category : 'bytes' }
GtPdfiScanner >> integerFrom: aStart to: aStop [
	^(bytes copyFrom: aStart + 1 to: aStop) inject: 0
		into: [:sum :each | sum * 10 + each - 48]
]

{ #category : 'constructs' }
GtPdfiScanner >> isConstructAt: anOffset [
	^(self objectHeaderEndAt: anOffset requiringDelimiter: false) > 0 or: 
			[(self matches: 'xref' at: anOffset) or: 
					[(self matches: 'trailer' at: anOffset) or: 
							[(self matches: 'startxref' at: anOffset)
								or: [self matches: '%%EOF' at: anOffset]]]]
]

{ #category : 'bytes' }
GtPdfiScanner >> isDelimiter: aByte [
	^parser isDelimiter: aByte
]

{ #category : 'bytes' }
GtPdfiScanner >> isDigit: aByte [
	^aByte between: 48 and: 57
]

{ #category : 'header' }
GtPdfiScanner >> isHeaderAt: anOffset [
	^(self matches: '%PDF-' at: anOffset)
		and: [(self versionEndAt: anOffset + 5) > (anOffset + 5)]
]

{ #category : 'bytes' }
GtPdfiScanner >> isWhitespace: aByte [
	^parser isWhitespace: aByte
]

{ #category : 'constructs' }
GtPdfiScanner >> isWhitespaceOrCommentAt: anOffset [
	^(self isWhitespace: (self byteAt: anOffset)) or: 
			[(self byteAt: anOffset) = $% asInteger
				and: [(self matches: '%%EOF' at: anOffset) not]]
]

{ #category : 'constructs' }
GtPdfiScanner >> isXrefAt: anOffset [
	^(self matches: 'xref' at: anOffset)
		and: [self isWhitespace: (self byteAt: anOffset + 4)]
]

{ #category : 'xref tables' }
GtPdfiScanner >> isXrefRowAt: anOffset [
	^(self digitsEndAt: anOffset) = (anOffset + 10) and: 
			[(self byteAt: anOffset + 10) = 32 and: 
					[(self digitsEndAt: anOffset + 11) = (anOffset + 16) and: 
							[(self byteAt: anOffset + 16) = 32 and: 
									[(self byteAt: anOffset + 17) = $n asInteger
										or: [(self byteAt: anOffset + 17) = $f asInteger]]]]]
]

{ #category : 'finishing' }
GtPdfiScanner >> latestXrefEntries [
	| latest |
	latest := Dictionary new.
	scan revisions do: 
			[:each |
			each xrefSections
				do: [:section | section entries do: [:entry | latest at: entry number put: entry]]].
	^latest values
]

{ #category : 'bytes' }
GtPdfiScanner >> lineEndAt: anOffset [
	| cursor |
	cursor := anOffset.
	
	[cursor < bytes size
		and: [((self byteAt: cursor) = 10 or: [(self byteAt: cursor) = 13]) not]]
			whileTrue: [cursor := cursor + 1].
	^cursor + (self eolLengthAt: cursor)
]

{ #category : 'bytes' }
GtPdfiScanner >> matches: aString at: anOffset [
	(anOffset >= 0 and: [anOffset + aString size <= bytes size])
		ifFalse: [^false].
	aString
		doWithIndex: [:each :index | (bytes at: anOffset + index) = each asInteger ifFalse: [^false]].
	^true
]

{ #category : 'object streams' }
GtPdfiScanner >> memberNumber: aNumber start: aStart stop: aStop index: anIndex of: anObjectStream parser: aParser [
	| source malformed value member |
	source := aParser source.
	malformed := false.
	value := [aParser parseValueAt: aStart] on: GtPdfiParseFailure
				do: 
					[:failure |
					malformed := true.
					GtPdfiNull
						range: (GtPdfiByteRange source: source start: aStart stop: aStart)].
	member := GtPdfiIndirectObject
				number: aNumber
				generation: 0
				value: value
				range: (GtPdfiByteRange
						source: source
						start: aStart
						stop: (self trimmedStop: aStop after: aStart in: source))
				revision: revision
				location: (GtPdfiObjectStreamLocation streamNumber: anObjectStream number
						index: anIndex)
				table: scan table.
	malformed
		ifTrue: 
			[scan addFinding: (GtPdfiMalformedObjectFinding
						subject: member
						range: member range
						description: 'object ' , aNumber printString , ' in object stream '
								, anObjectStream number printString , ' is malformed')].
	^member
]

{ #category : 'object streams' }
GtPdfiScanner >> membersOfObjectStream: anObject in: aDecodedStream [
	"§6.7: /N pairs 'number offset' from the start; objects start at /First + offset"
	| first memberParser pairs starts |
	first := (anObject value at: 'First') integerOr: 0.
	memberParser := GtPdfiObjectParser on: aDecodedStream.
	pairs := 
			[self pairsOf: ((anObject value at: 'N') integerOr: 0) parser: memberParser]
					on: GtPdfiParseFailure
					do: [:failure | ^#()].
	(pairs anySatisfy: [:each | each key < 0 or: [each value < 0]])
		ifTrue: [^#()].
	starts := (pairs collect: [:each | first + each value]) asSortedCollection
				asArray.
	^pairs withIndexCollect: 
			[:pair :index |
			self
				memberNumber: pair key
				start: first + pair value
				stop: (starts detect: [:each | each > (first + pair value)]
						ifNone: [aDecodedStream size])
				index: index - 1
				of: anObject
				parser: memberParser]
]

{ #category : 'finishing' }
GtPdfiScanner >> missingEofDescription [
	^(revision segments anySatisfy: [:each | each isEof])
		ifTrue: 
			['the file has no %%EOF marker after its linearized first-page section']
		ifFalse: ['the file has no %%EOF marker']
]

{ #category : 'constructs' }
GtPdfiScanner >> nextConstructLineStartAfter: anOffset [
	"§6.2: the next position right after CR or LF where a top-level construct begins, or the end of the file"
	| cursor |
	cursor := anOffset.
	
	[cursor := self lineEndAt: cursor.
	cursor >= bytes size or: [self isConstructAt: cursor]]
			whileFalse.
	^cursor min: bytes size
]

{ #category : 'objects' }
GtPdfiScanner >> objectGenerationAt: anOffset [
	| generationStart |
	generationStart := self whitespaceEndAt: (self digitsEndAt: anOffset).
	^self integerFrom: generationStart to: (self digitsEndAt: generationStart)
]

{ #category : 'objects' }
GtPdfiScanner >> objectHeaderEndAt: anOffset requiringDelimiter: aBoolean [
	| cursor |
	cursor := self digitsEndAt: anOffset.
	(cursor > anOffset and: [self isWhitespace: (self byteAt: cursor)])
		ifFalse: [^0].
	cursor := self whitespaceEndAt: cursor.
	(self digitsEndAt: cursor) > cursor ifFalse: [^0].
	cursor := self digitsEndAt: cursor.
	(self isWhitespace: (self byteAt: cursor)) ifFalse: [^0].
	cursor := self whitespaceEndAt: cursor.
	(self matches: 'obj' at: cursor) ifFalse: [^0].
	cursor := cursor + 3.
	(aBoolean not or: 
			[cursor >= bytes size or: 
					[(self isWhitespace: (self byteAt: cursor))
						or: [self isDelimiter: (self byteAt: cursor)]]])
		ifFalse: [^0].
	^cursor
]

{ #category : 'objects' }
GtPdfiScanner >> objectHeaderOffsetNumber: aNumber generation: aGeneration after: anOffset [
	| digits cursor |
	digits := aNumber printString.
	cursor := self indexOf: digits from: anOffset + 1.
	[cursor >= 0] whileTrue: 
			[((self isDigit: (self byteAt: cursor - 1)) not and: 
					[(self objectHeaderEndAt: cursor requiringDelimiter: true) > 0 and: 
							[(self objectNumberAt: cursor) = aNumber
								and: [(self objectGenerationAt: cursor) = aGeneration]]])
				ifTrue: [^cursor].
			cursor := self indexOf: digits from: cursor + 1].
	^-1
]

{ #category : 'objects' }
GtPdfiScanner >> objectNumberAt: anOffset [
	^self integerFrom: anOffset to: (self digitsEndAt: anOffset)
]

{ #category : 'object streams' }
GtPdfiScanner >> objectStreamMembersOf: anObject [
	(anObject isStream and: [(anObject value at: 'Type') isName: 'ObjStm'])
		ifFalse: [^#()].
	^anObject value decoded
		ifDecoded: [:decodedStream | self membersOfObjectStream: anObject in: decodedStream]
		ifUndecoded: [#()]
]

{ #category : 'object streams' }
GtPdfiScanner >> pairsOf: aCount parser: aParser [
	| cursor |
	cursor := 0.
	^(1 to: aCount) collect: 
			[:each |
			| number offset |
			number := aParser parseValueAt: cursor.
			offset := aParser parseValueAt: aParser position.
			cursor := aParser position.
			(number integerOr: -1) -> (offset integerOr: -1)]
]

{ #category : 'accessing' }
GtPdfiScanner >> parser [
	^parser
]

{ #category : 'bytes' }
GtPdfiScanner >> rangeFrom: aStart to: aStop [
	^GtPdfiByteRange source: file start: aStart stop: aStop
]

{ #category : 'xref tables' }
GtPdfiScanner >> readXrefRowsFrom: aStart first: aFirst count: aCount into: entries [
	| cursor |
	cursor := aStart.
	0 to: aCount - 1
		do: 
			[:index |
			| ending |
			(self isXrefRowAt: cursor) ifFalse: [^cursor].
			ending := self xrefRowEndingLengthAt: cursor + 18.
			ending = 0 ifTrue: [^cursor].
			entries add: (self
						xrefTableEntryNumber: aFirst + index
						at: cursor
						length: 18 + ending).
			cursor := cursor + 18 + ending].
	^cursor
]

{ #category : 'xref tables' }
GtPdfiScanner >> readXrefSubsectionsFrom: anOffset into: entries [
	| cursor headerEnd |
	cursor := anOffset.
	
	[headerEnd := self subsectionHeaderEndAt: cursor.
	headerEnd > 0]
			whileTrue: 
				[cursor := self
							readXrefRowsFrom: headerEnd
							first: (self subsectionFirstAt: cursor)
							count: (self subsectionCountAt: cursor)
							into: entries].
	^cursor
]

{ #category : 'finishing' }
GtPdfiScanner >> rescanTail [
	"§6.8: segments after the last %%EOF belong to no revision"
	scan truncateSegmentsTo: revisionStartSegments.
	scan truncateFindingsTo: revisionStartFindings.
	revision := GtPdfiNoRevision new.
	position := revisionStartPosition.
	pendingXrefTable := GtPdfiNoTarget new.
	[position < bytes size] whileTrue: [self scanSegment]
]

{ #category : 'scanning' }
GtPdfiScanner >> scan [
	self startScan.
	[position < bytes size] whileTrue: [self scanSegment].
	self finishRevisions.
	self finishScan.
	^scan
]

{ #category : 'segments' }
GtPdfiScanner >> scanEof [
	self addSegment: (GtPdfiEofSegment
				range: (self rangeFrom: position to: position + 5)).
	position := position + 5.
	pendingXrefTable := GtPdfiNoTarget new.
	self endsFirstPageSection ifFalse: [self closeRevision]
]

{ #category : 'header' }
GtPdfiScanner >> scanHeader [
	| offset |
	offset := self headerOffset.
	offset < 0
		ifTrue: 
			[^scan addFinding: (GtPdfiMissingHeaderFinding
						subject: file
						range: GtPdfiNoRange new
						description: 'no %PDF-x.y header in the first 1024 bytes')].
	offset > 0 ifTrue: [self addUnrecognizedFrom: 0 to: offset].
	position := self lineEndAt: offset.
	
	[position < bytes size and: 
			[(self byteAt: position) = $% asInteger
				and: [(self matches: '%%EOF' at: position) not]]]
			whileTrue: [position := self lineEndAt: position].
	self addSegment: (GtPdfiHeaderSegment
				range: (self rangeFrom: offset to: position)
				version: scan version)
]

{ #category : 'segments' }
GtPdfiScanner >> scanObject [
	| reader |
	reader := GtPdfiObjectReader scanner: self start: position.
	self addObjectFrom: reader.
	position := reader stop
]

{ #category : 'scanning' }
GtPdfiScanner >> scanSegment [
	(self isWhitespaceOrCommentAt: position) ifTrue: [^self scanWhitespace].
	(self matches: '%%EOF' at: position) ifTrue: [^self scanEof].
	(self objectHeaderEndAt: position requiringDelimiter: true) > 0
		ifTrue: [^self scanObject].
	(self isXrefAt: position) ifTrue: [^self scanXrefTable].
	(self matches: 'trailer' at: position) ifTrue: [^self scanTrailer].
	(self startxrefEndAt: position) > 0 ifTrue: [^self scanStartxref].
	self scanUnrecognized
]

{ #category : 'segments' }
GtPdfiScanner >> scanStartxref [
	| digitsStart stop |
	digitsStart := self whitespaceEndAt: position + 9.
	stop := self digitsEndAt: digitsStart.
	self addSegment: (GtPdfiStartxrefSegment
				range: (self rangeFrom: position to: stop)
				offset: (self integerFrom: digitsStart to: stop)).
	position := stop
]

{ #category : 'segments' }
GtPdfiScanner >> scanTrailer [
	| dictionary segmentRange trailer |
	dictionary := [parser parseValueAt: position + 7] on: GtPdfiParseFailure
				do: [:failure | ^self scanUnrecognized].
	dictionary isDictionary ifFalse: [^self scanUnrecognized].
	segmentRange := self rangeFrom: position to: parser position.
	trailer := GtPdfiTrailer
				dictionary: dictionary
				range: segmentRange
				table: scan table.
	self
		addSegment: (GtPdfiTrailerSegment range: segmentRange trailer: trailer).
	pendingXrefTable attachTrailer: trailer.
	pendingXrefTable := GtPdfiNoTarget new.
	position := segmentRange stop
]

{ #category : 'segments' }
GtPdfiScanner >> scanUnrecognized [
	| start |
	start := position.
	position := self nextConstructLineStartAfter: start.
	self addUnrecognizedFrom: start to: position
]

{ #category : 'segments' }
GtPdfiScanner >> scanWhitespace [
	| start |
	start := position.
	position := self whitespaceAndCommentsEndAt: start.
	self addSegment: (GtPdfiWhitespaceSegment
				range: (self rangeFrom: start to: position))
]

{ #category : 'xref tables' }
GtPdfiScanner >> scanXrefTable [
	| start entries section |
	start := position.
	entries := OrderedCollection new.
	position := self readXrefSubsectionsFrom: start + 4 into: entries.
	section := GtPdfiXrefTable
				scan: scan
				range: (self rangeFrom: start to: position)
				entries: entries.
	self
		addSegment: (GtPdfiXrefTableSegment range: section range section: section).
	pendingXrefTable := section.
	(entries anySatisfy: [:each | each range size ~= 20])
		ifTrue: 
			[scan addFinding: (GtPdfiNonStandardXrefRowFinding
						subject: section
						range: section range
						description: 'xref rows are not 20 bytes long (PDF 32000-1 §7.5.4)')]
]

{ #category : 'initialization' }
GtPdfiScanner >> setFile: aGtPdfiFile decoder: aDecoder [
	file := aGtPdfiFile.
	bytes := aGtPdfiFile bytes.
	decoder := aDecoder.
	parser := GtPdfiObjectParser on: aGtPdfiFile.
	position := 0.
	pendingXrefTable := GtPdfiNoTarget new
]

{ #category : 'accessing' }
GtPdfiScanner >> size [
	^bytes size
]

{ #category : 'scanning' }
GtPdfiScanner >> startRevision [
	revision := GtPdfiRevision scan: scan index: scan revisions size + 1.
	revisionStartPosition := position.
	revisionStartSegments := scan segments size.
	revisionStartFindings := scan findings size
]

{ #category : 'scanning' }
GtPdfiScanner >> startScan [
	scan := GtPdfiScan file: file version: self headerVersion.
	self startRevision.
	self scanHeader
]

{ #category : 'constructs' }
GtPdfiScanner >> startxrefEndAt: anOffset [
	| digitsStart |
	((self matches: 'startxref' at: anOffset)
		and: [self isWhitespace: (self byteAt: anOffset + 9)]) ifFalse: [^0].
	digitsStart := self whitespaceEndAt: anOffset + 9.
	^(self digitsEndAt: digitsStart) > digitsStart
		ifTrue: [self digitsEndAt: digitsStart]
		ifFalse: [0]
]

{ #category : 'objects' }
GtPdfiScanner >> stopBeforeEolEndingAt: anOffset notBefore: aStart [
	((self byteAt: anOffset - 2) = 13 and: [(self byteAt: anOffset - 1) = 10])
		ifTrue: [^anOffset - 2 max: aStart].
	((self byteAt: anOffset - 1) = 10 or: [(self byteAt: anOffset - 1) = 13])
		ifTrue: [^anOffset - 1 max: aStart].
	^anOffset
]

{ #category : 'bytes' }
GtPdfiScanner >> stringFrom: aStart to: aStop [
	^(bytes copyFrom: aStart + 1 to: aStop) asString
]

{ #category : 'xref tables' }
GtPdfiScanner >> subsectionCountAt: anOffset [
	| countStart |
	countStart := (self digitsEndAt: (self whitespaceEndAt: anOffset)) + 1.
	^self integerFrom: countStart to: (self digitsEndAt: countStart)
]

{ #category : 'xref tables' }
GtPdfiScanner >> subsectionFirstAt: anOffset [
	| firstStart |
	firstStart := self whitespaceEndAt: anOffset.
	^self integerFrom: firstStart to: (self digitsEndAt: firstStart)
]

{ #category : 'xref tables' }
GtPdfiScanner >> subsectionHeaderEndAt: anOffset [
	| firstStart firstEnd countEnd cursor |
	firstStart := self whitespaceEndAt: anOffset.
	firstEnd := self digitsEndAt: firstStart.
	(firstEnd > firstStart and: [(self byteAt: firstEnd) = 32]) ifFalse: [^0].
	countEnd := self digitsEndAt: firstEnd + 1.
	countEnd > (firstEnd + 1) ifFalse: [^0].
	cursor := countEnd.
	[(self byteAt: cursor) = 32 or: [(self byteAt: cursor) = 9]]
		whileTrue: [cursor := cursor + 1].
	^(self eolLengthAt: cursor) > 0
		ifTrue: [cursor + (self eolLengthAt: cursor)]
		ifFalse: [0]
]

{ #category : 'object streams' }
GtPdfiScanner >> trimmedStop: aStop after: aStart in: aByteSource [
	| stop |
	stop := aStop min: aByteSource size.
	[stop > aStart and: [self isWhitespace: (aByteSource bytes at: stop)]]
		whileTrue: [stop := stop - 1].
	^stop
]

{ #category : 'objects' }
GtPdfiScanner >> valueFrom: aReader [
	| raw |
	aReader isStream ifFalse: [^aReader value].
	raw := bytes copyFrom: aReader dataStart + 1 to: aReader dataStop.
	^GtPdfiStream
		dictionary: aReader value
		raw: raw
		rawRange: (self rangeFrom: aReader dataStart to: aReader dataStop)
		decoded: (self
				decode: raw
				dictionary: aReader value
				number: aReader number)
		range: (self rangeFrom: aReader value range start to: aReader streamStop)
]

{ #category : 'header' }
GtPdfiScanner >> versionEndAt: anOffset [
	| majorEnd minorEnd |
	majorEnd := self digitsEndAt: anOffset.
	(majorEnd > anOffset and: [(self byteAt: majorEnd) = $. asInteger])
		ifFalse: [^anOffset].
	minorEnd := self digitsEndAt: majorEnd + 1.
	^minorEnd > (majorEnd + 1) ifTrue: [minorEnd] ifFalse: [anOffset]
]

{ #category : 'bytes' }
GtPdfiScanner >> whitespaceAndCommentsEndAt: anOffset [
	| cursor |
	cursor := anOffset.
	[cursor < bytes size and: [self isWhitespaceOrCommentAt: cursor]]
		whileTrue: 
			[cursor := (self byteAt: cursor) = $% asInteger
						ifTrue: [self lineEndAt: cursor]
						ifFalse: [cursor + 1]].
	^cursor
]

{ #category : 'bytes' }
GtPdfiScanner >> whitespaceEndAt: anOffset [
	| cursor |
	cursor := anOffset.
	[self isWhitespace: (self byteAt: cursor)]
		whileTrue: [cursor := cursor + 1].
	^cursor
]

{ #category : 'xref tables' }
GtPdfiScanner >> xrefRowEndingLengthAt: anOffset [
	"PDF 32000-1 §7.5.4: rows end with SP CR, SP LF or CR LF; other endings are matched longest first"
	(self matches: (String
				with: Character space
				with: Character cr
				with: Character lf)
		at: anOffset) ifTrue: [^3].
	(self matches: (String with: Character space with: Character cr)
		at: anOffset) ifTrue: [^2].
	(self matches: (String with: Character space with: Character lf)
		at: anOffset) ifTrue: [^2].
	(self matches: (String with: Character cr with: Character lf) at: anOffset)
		ifTrue: [^2].
	^(self eolLengthAt: anOffset) min: 1
]

{ #category : 'xref streams' }
GtPdfiScanner >> xrefStreamEntriesOf: anObject in: aDecodedStream [
	"§6.6: rows of /W widths for the object numbers of /Index (default [0 /Size])"
	| widths rowSize numbers entries |
	widths := (anObject value at: 'W') items
				collect: [:each | each integerOr: 0].
	widths size = 3 ifFalse: [^#()].
	rowSize := widths inject: 0 into: [:sum :each | sum + each].
	rowSize > 0 ifFalse: [^#()].
	numbers := self xrefStreamNumbersOf: anObject value dictionary.
	entries := OrderedCollection new.
	(numbers first: (numbers size min: aDecodedStream size // rowSize))
		doWithIndex: 
			[:number :index |
			self
				addXrefStreamEntryNumber: number
				at: (index - 1) * rowSize
				widths: widths
				in: aDecodedStream
				to: entries].
	^entries
]

{ #category : 'xref streams' }
GtPdfiScanner >> xrefStreamNumbersOf: aDictionary [
	| index |
	index := (aDictionary at: 'Index') items
				collect: [:each | each integerOr: 0].
	index isEmpty
		ifTrue: [index := Array with: 0 with: ((aDictionary at: 'Size') integerOr: 0)].
	^(1 to: index size - 1 by: 2) flatCollect: 
			[:each |
			((index at: each) to: (index at: each) + (index at: each + 1) - 1) asArray]
]

{ #category : 'xref streams' }
GtPdfiScanner >> xrefStreamSectionsOf: anObject [
	(anObject isStream and: [(anObject value at: 'Type') isName: 'XRef'])
		ifFalse: [^#()].
	^Array with: (GtPdfiXrefStream
				scan: scan
				object: anObject
				entries: (anObject value decoded
						ifDecoded: [:decodedStream | self xrefStreamEntriesOf: anObject in: decodedStream]
						ifUndecoded: [#()]))
]

{ #category : 'xref tables' }
GtPdfiScanner >> xrefTableEntryNumber: aNumber at: anOffset length: aLength [
	| field generation range |
	field := self integerFrom: anOffset to: anOffset + 10.
	generation := self integerFrom: anOffset + 11 to: anOffset + 16.
	range := self rangeFrom: anOffset to: anOffset + aLength.
	(self byteAt: anOffset + 17) = $n asInteger
		ifFalse: 
			[^GtPdfiFreeXrefEntry
				scan: scan
				number: aNumber
				generation: generation
				nextFree: field
				range: range].
	^self
		inUseEntryNumber: aNumber
		generation: generation
		offset: field
		range: range
]
