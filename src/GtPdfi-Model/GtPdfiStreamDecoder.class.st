"
I decode stream data for GtPdfiScanner. Data without a filter is kept as it is, a single /FlateDecode is inflated and PNG predictors 10 to 15 are undone; filter chains, other filters and other predictors answer a GtPdfiUnsupportedEncodingStream, and a failed inflate a GtPdfiDecodeFailedStream.
"
Class {
	#name : 'GtPdfiStreamDecoder',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiStreamDecoder >> decode: aByteArray dictionary: aDictionary name: aString [
	| filters |
	filters := self filtersIn: (aDictionary at: 'Filter').
	filters isEmpty
		ifTrue: [^GtPdfiDecodedStream bytes: aByteArray name: aString].
	filters size > 1
		ifTrue: 
			[^GtPdfiUnsupportedEncodingStream
				feature: 'filter chain ['
						, (' ' join: (filters collect: [:each | each printString])) , ']'].
	(filters first isName: 'FlateDecode')
		ifFalse: 
			[^GtPdfiUnsupportedEncodingStream
				feature: 'filter ' , filters first printString].
	^self
		inflate: aByteArray
		parameters: (self decodeParametersIn: (aDictionary at: 'DecodeParms'))
		name: aString
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> decodeParametersIn: aValue [
	aValue isDictionary ifTrue: [^aValue].
	(aValue items size = 1 and: [aValue items first isDictionary])
		ifTrue: [^aValue items first].
	^GtPdfiDictionary empty
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> filtersIn: aValue [
	aValue isNull ifTrue: [^#()].
	^aValue items ifEmpty: [Array with: aValue]
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> inflate: aByteArray parameters: aDictionary name: aString [
	"A damaged stream, also one without its Adler-32 checksum (a resumable CRCError), is a decode failure"
	| inflated |
	inflated := [(ZLibReadStream on: aByteArray) upToEnd] on: Error
				do: [:error | ^GtPdfiDecodeFailedStream reason: error messageText asString].
	^self
		unpredict: inflated asByteArray
		parameters: aDictionary
		name: aString
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> paethOf: left up: up upperLeft: upperLeft [
	| estimate toLeft toUp toUpperLeft |
	estimate := left + up - upperLeft.
	toLeft := (estimate - left) abs.
	toUp := (estimate - up) abs.
	toUpperLeft := (estimate - upperLeft) abs.
	(toLeft <= toUp and: [toLeft <= toUpperLeft]) ifTrue: [^left].
	^toUp <= toUpperLeft ifTrue: [up] ifFalse: [upperLeft]
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> pngUnpredict: aByteArray rowLength: aRowLength bytesPerPixel: aBytesPerPixel [
	"PDF 32000-1 §7.4.4.4: PNG predictors 10-15, every row starts with its filter type"
	| out previous stride |
	out := WriteStream on: (ByteArray new: aByteArray size).
	previous := ByteArray new: aRowLength.
	stride := aRowLength + 1.
	0 to: aByteArray size - stride
		by: stride
		do: 
			[:rowStart |
			| filterType line |
			filterType := aByteArray at: rowStart + 1.
			line := aByteArray copyFrom: rowStart + 2 to: rowStart + stride.
			1 to: aRowLength
				do: 
					[:x |
					line at: x
						put: ((line at: x) + (self
										predictionOf: filterType
										line: line
										previous: previous
										at: x
										bytesPerPixel: aBytesPerPixel))
								\\ 256].
			out nextPutAll: line.
			previous := line].
	^out contents
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> predictionOf: aFilterType line: aLine previous: aPreviousLine at: anIndex bytesPerPixel: aBytesPerPixel [
	| left up upperLeft |
	left := anIndex > aBytesPerPixel
				ifTrue: [aLine at: anIndex - aBytesPerPixel]
				ifFalse: [0].
	up := aPreviousLine at: anIndex.
	upperLeft := anIndex > aBytesPerPixel
				ifTrue: [aPreviousLine at: anIndex - aBytesPerPixel]
				ifFalse: [0].
	aFilterType = 1 ifTrue: [^left].
	aFilterType = 2 ifTrue: [^up].
	aFilterType = 3 ifTrue: [^(left + up) // 2].
	aFilterType = 4 ifTrue: [^self paethOf: left up: up upperLeft: upperLeft].
	^0
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> unpredict: aByteArray parameters: aDictionary name: aString [
	| predictor colors bits |
	predictor := (aDictionary at: 'Predictor') integerOr: 1.
	predictor = 1
		ifTrue: [^GtPdfiDecodedStream bytes: aByteArray name: aString].
	(predictor between: 10 and: 15)
		ifFalse: 
			[^GtPdfiUnsupportedEncodingStream
				feature: 'predictor ' , predictor printString].
	colors := (aDictionary at: 'Colors') integerOr: 1.
	bits := (aDictionary at: 'BitsPerComponent') integerOr: 8.
	^GtPdfiDecodedStream bytes: (self
				pngUnpredict: aByteArray
				rowLength: (((aDictionary at: 'Columns') integerOr: 1) * colors * bits + 7)
						// 8
				bytesPerPixel: (1 max: colors * bits // 8))
		name: aString
]
