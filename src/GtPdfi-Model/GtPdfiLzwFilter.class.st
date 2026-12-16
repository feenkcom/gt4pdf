"
I am the /LZWDecode filter (PDF 32000-1 §7.4.4.2): codes of 9 to 12 bits, the clear code 256 and the end code 257, and /EarlyChange 0 or 1 (default 1; any other value is malformed); then I undo my predictor.
"
Class {
	#name : 'GtPdfiLzwFilter',
	#superclass : 'GtPdfiPredictedFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiLzwFilter class >> filterName [
	^'LZWDecode'
]

{ #category : 'accessing' }
GtPdfiLzwFilter class >> maximumTableSize [
	"PDF 32000-1 §7.4.4.2: codes have at most 12 bits"
	^4096
]

{ #category : 'decoding' }
GtPdfiLzwFilter >> decodeBytes: aByteArray [
	"PDF 32000-1 §7.4.4.2: codes of 9 to 12 bits, 256 clears the table, 257 ends the data; with /EarlyChange 1, the default, the code width grows one code early"
	| earlyChange reader out table width previous |
	earlyChange := self earlyChange.
	reader := GtPdfiBitReader on: aByteArray.
	out := WriteStream on: (ByteArray new: aByteArray size * 2).
	table := self initialTable.
	width := 9.
	previous := #[].
	[reader hasBits: width] whileTrue: 
			[| code |
			code := reader next: width.
			code = 257 ifTrue: [^out contents].
			code = 256
				ifTrue: 
					[table := self initialTable.
					width := 9.
					previous := #[]]
				ifFalse: 
					[| entry |
					entry := self entry: code in: table after: previous.
					out nextPutAll: entry.
					(previous notEmpty and: [table size < self class maximumTableSize])
						ifTrue: 
							[table addLast: previous , (entry first: 1).
							width := self
										widthAfter: width
										tableSize: table size
										earlyChange: earlyChange].
					previous := entry]].
	^out contents
]

{ #category : 'decoding' }
GtPdfiLzwFilter >> earlyChange [
	"PDF 32000-1 §7.4.4.2, Table 9: /EarlyChange is 0 or 1, by default 1"
	| earlyChange |
	earlyChange := self integerParameter: 'EarlyChange' default: 1.
	(#(0 1) includes: earlyChange)
		ifFalse: 
			[self fail: 'the decode parameter /EarlyChange ' , earlyChange printString
						, ' is not 0 or 1'].
	^earlyChange
]

{ #category : 'decoding' }
GtPdfiLzwFilter >> entry: aCode in: aTable after: aByteArray [
	"A code one past the table is the previous entry followed by its own first byte"
	aCode < aTable size ifTrue: [^aTable at: aCode + 1].
	(aCode = aTable size and: [aByteArray notEmpty])
		ifTrue: [^aByteArray , (aByteArray first: 1)].
	^self
		fail: 'the code ' , aCode printString , ' is not in the table, which has '
				, aTable size printString , ' entries'
]

{ #category : 'decoding' }
GtPdfiLzwFilter >> initialTable [
	"Codes 0 to 255 stand for their byte; 256 and 257 are the clear-table and end-of-data codes"
	| table |
	table := OrderedCollection new: self class maximumTableSize.
	0 to: 255 do: [:byte | table addLast: (ByteArray with: byte)].
	table
		addLast: #[];
		addLast: #[].
	^table
]

{ #category : 'decoding' }
GtPdfiLzwFilter >> widthAfter: aWidth tableSize: aSize earlyChange: anInteger [
	^(aWidth < 12 and: [aSize + anInteger >= (1 bitShift: aWidth)])
		ifTrue: [aWidth + 1]
		ifFalse: [aWidth]
]
