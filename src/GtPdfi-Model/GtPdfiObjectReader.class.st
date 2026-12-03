"
I read one indirect object for GtPdfiScanner, from its n g obj header to endobj: the value and, for a stream, its data, which ends at /Length when endstream follows there and otherwise at the first endstream. I record whether the object is malformed, has a non-standard end-of-line after stream, or a wrong /Length.
"
Class {
	#name : 'GtPdfiObjectReader',
	#superclass : 'Object',
	#instVars : [
		'scanner',
		'start',
		'headerEnd',
		'number',
		'generation',
		'value',
		'valueStop',
		'isStream',
		'dataStart',
		'dataStop',
		'streamStop',
		'stop',
		'malformed',
		'nonStandardEol',
		'lengthMismatch'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiObjectReader class >> scanner: aScanner start: anOffset [
	^(self new setScanner: aScanner start: anOffset)
		read;
		yourself
]

{ #category : 'accessing' }
GtPdfiObjectReader >> dataStart [
	^dataStart
]

{ #category : 'accessing' }
GtPdfiObjectReader >> dataStop [
	^dataStop
]

{ #category : 'accessing' }
GtPdfiObjectReader >> generation [
	^generation
]

{ #category : 'accessing' }
GtPdfiObjectReader >> isStream [
	^isStream
]

{ #category : 'accessing' }
GtPdfiObjectReader >> lengthMismatch [
	^lengthMismatch
]

{ #category : 'accessing' }
GtPdfiObjectReader >> malformed [
	^malformed
]

{ #category : 'accessing' }
GtPdfiObjectReader >> nonStandardEol [
	^nonStandardEol
]

{ #category : 'accessing' }
GtPdfiObjectReader >> number [
	^number
]

{ #category : 'accessing' }
GtPdfiObjectReader >> range [
	^GtPdfiByteRange
		source: scanner file
		start: start
		stop: stop
]

{ #category : 'reading' }
GtPdfiObjectReader >> read [
	self readValue.
	value isDictionary ifTrue: [self readStream].
	self readEnd
]

{ #category : 'reading' }
GtPdfiObjectReader >> readEnd [
	| afterValue cursor |
	afterValue := isStream ifTrue: [streamStop] ifFalse: [valueStop].
	cursor := scanner whitespaceAndCommentsEndAt: afterValue.
	(scanner matches: 'endobj' at: cursor) ifTrue: [^stop := cursor + 6].
	malformed := true.
	stop := scanner endobjEndFrom: afterValue ifNone: [afterValue]
]

{ #category : 'reading' }
GtPdfiObjectReader >> readStream [
	| keyword |
	keyword := scanner whitespaceEndAt: valueStop.
	(scanner matches: 'stream' at: keyword) ifFalse: [^self].
	isStream := true.
	dataStart := keyword + 6 + (self streamEolLengthAt: keyword + 6).
	self readStreamData
]

{ #category : 'reading' }
GtPdfiObjectReader >> readStreamData [
	| length candidate |
	length := (value at: 'Length') lengthIn: scanner before: start.
	length < 0 ifTrue: [^self readStreamDataUpToFirstEndstream].
	candidate := scanner whitespaceEndAt: dataStart + length.
	(scanner matches: 'endstream' at: candidate)
		ifFalse: [^self readStreamDataUpToFirstEndstream].
	dataStop := dataStart + length.
	streamStop := candidate + 9
]

{ #category : 'reading' }
GtPdfiObjectReader >> readStreamDataUpToFirstEndstream [
	"§6.3: the first endstream after the start of the data, not after start + /Length, which may be too long"
	| found |
	lengthMismatch := true.
	found := scanner indexOf: 'endstream' from: dataStart.
	found < 0
		ifTrue: 
			[malformed := true.
			dataStop := scanner size.
			^streamStop := scanner size].
	dataStop := scanner stopBeforeEolEndingAt: found notBefore: dataStart.
	streamStop := found + 9
]

{ #category : 'reading' }
GtPdfiObjectReader >> readValue [
	
	[value := scanner parser parseValueAt: headerEnd.
	valueStop := scanner parser position]
			on: GtPdfiParseFailure
			do: [:failure | malformed := true]
]

{ #category : 'initialization' }
GtPdfiObjectReader >> setScanner: aScanner start: anOffset [
	scanner := aScanner.
	start := anOffset.
	headerEnd := aScanner objectHeaderEndAt: anOffset requiringDelimiter: true.
	number := aScanner objectNumberAt: anOffset.
	generation := aScanner objectGenerationAt: anOffset.
	value := GtPdfiNull range: (GtPdfiByteRange
						source: aScanner file
						start: headerEnd
						stop: headerEnd).
	valueStop := headerEnd.
	isStream := false.
	dataStart := headerEnd.
	dataStop := headerEnd.
	streamStop := headerEnd.
	stop := headerEnd.
	malformed := false.
	nonStandardEol := false.
	lengthMismatch := false
]

{ #category : 'accessing' }
GtPdfiObjectReader >> start [
	^start
]

{ #category : 'accessing' }
GtPdfiObjectReader >> stop [
	^stop
]

{ #category : 'reading' }
GtPdfiObjectReader >> streamEolLengthAt: anOffset [
	"PDF 32000-1 §7.3.8.1: stream is followed by CRLF or LF; CR alone or no EOL is accepted with a finding"
	((scanner byteAt: anOffset) = 13
		and: [(scanner byteAt: anOffset + 1) = 10]) ifTrue: [^2].
	(scanner byteAt: anOffset) = 10 ifTrue: [^1].
	nonStandardEol := true.
	^(scanner byteAt: anOffset) = 13 ifTrue: [1] ifFalse: [0]
]

{ #category : 'accessing' }
GtPdfiObjectReader >> streamStop [
	^streamStop
]

{ #category : 'accessing' }
GtPdfiObjectReader >> value [
	^value
]
