"
I am the PNG predictor (/Predictor 10 to 15): every row starts with its PNG filter type, None, Sub, Up, Average or Paeth, and a pixel has (colors × bits + 7) // 8 bytes, as MuPDF, pdf.js and xpdf count them. A row of an unknown type is decoded as None, like MuPDF does, and the problem becomes a finding.
"
Class {
	#name : 'GtPdfiPngPredictor',
	#superclass : 'GtPdfiRowPredictor',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPngPredictor >> encodedRowLength [
	"Every row starts with its filter type"
	^self rowLength + 1
]

{ #category : 'decoding' }
GtPdfiPngPredictor >> paethOf: left up: up upperLeft: upperLeft [
	| estimate toLeft toUp toUpperLeft |
	estimate := left + up - upperLeft.
	toLeft := (estimate - left) abs.
	toUp := (estimate - up) abs.
	toUpperLeft := (estimate - upperLeft) abs.
	(toLeft <= toUp and: [toLeft <= toUpperLeft]) ifTrue: [^left].
	^toUp <= toUpperLeft ifTrue: [up] ifFalse: [upperLeft]
]

{ #category : 'decoding' }
GtPdfiPngPredictor >> predictionOf: aFilterType line: aLine previous: aPreviousLine at: anIndex bytesPerPixel: aBytesPerPixel [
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

{ #category : 'printing' }
GtPdfiPngPredictor >> predictorName [
	^'PNG'
]

{ #category : 'decoding' }
GtPdfiPngPredictor >> problemsIn: aByteArray [
	"MuPDF decodes a row of an unknown filter type as None, with a warning"
	| offsets others |
	offsets := (0 to: aByteArray size - 1 by: self encodedRowLength)
				select: [:each | (aByteArray at: each + 1) > 4].
	offsets isEmpty ifTrue: [^#()].
	others := offsets size - 1.
	^Array
		with: 'the PNG row at offset ' , offsets first printString
				, ' has the unknown filter type '
					, (aByteArray at: offsets first + 1) printString
					, ' and is decoded as None' , (others = 0
							ifTrue: ['']
							ifFalse: 
								[others = 1
									ifTrue: [', as is 1 more row']
									ifFalse: [', as are ' , others printString , ' more rows']])
]

{ #category : 'decoding' }
GtPdfiPngPredictor >> unpredictRows: aByteArray [
	"PDF 32000-1 §7.4.4.4: PNG predictors 10-15, every row starts with its filter type. A pixel has (colors × bits + 7) // 8 bytes, as MuPDF, pdf.js and xpdf count them, and a last row cut short is decoded as far as it goes, as MuPDF does"
	| rowLength bytesPerPixel out previous |
	rowLength := self rowLength.
	bytesPerPixel := (colors * bitsPerComponent + 7) // 8.
	out := WriteStream on: (ByteArray new: aByteArray size).
	previous := ByteArray new: rowLength.
	0 to: aByteArray size - 1
		by: rowLength + 1
		do: 
			[:rowStart |
			| filterType count line |
			filterType := aByteArray at: rowStart + 1.
			count := rowLength min: aByteArray size - rowStart - 1.
			line := ByteArray new: rowLength.
			line
				replaceFrom: 1
				to: count
				with: aByteArray
				startingAt: rowStart + 2.
			1 to: count
				do: 
					[:x |
					line at: x
						put: ((line at: x) + (self
										predictionOf: filterType
										line: line
										previous: previous
										at: x
										bytesPerPixel: bytesPerPixel))
								\\ 256].
			out next: count putAll: line startingAt: 1.
			previous := line].
	^out contents
]
