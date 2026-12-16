"
I am an abstract predictor that works on rows of samples, from /Colors, /BitsPerComponent and /Columns. Values that are not integers or lie outside PDF 32000-1 Table 8 give a GtPdfiInvalidPredictor, and rows longer than all the data a GtPdfiDecodeFailedStream, so that no row is allocated beyond the data; a last row cut short is decoded as far as it goes, as MuPDF does.
"
Class {
	#name : 'GtPdfiRowPredictor',
	#superclass : 'GtPdfiPredictor',
	#instVars : [
		'colors',
		'bitsPerComponent',
		'columns'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRowPredictor class >> rowsIn: aDictionary [
	"PDF 32000-1 §7.4.4.4, Table 8: /Colors 1, /BitsPerComponent 8 and /Columns 1 by default"
	| invalid predictor |
	invalid :=
			[:key |
			^GtPdfiInvalidPredictor reason: (self notAnInteger: key in: aDictionary)].
	predictor := self new
				setColors: ((aDictionary at: 'Colors') parameterIntegerOr: 1
						ifInvalid: [invalid value: 'Colors'])
				bitsPerComponent: ((aDictionary at: 'BitsPerComponent')
						parameterIntegerOr: 8
						ifInvalid: [invalid value: 'BitsPerComponent'])
				columns: ((aDictionary at: 'Columns') parameterIntegerOr: 1
						ifInvalid: [invalid value: 'Columns']).
	^predictor hasValidRows
		ifTrue: [predictor]
		ifFalse: 
			[GtPdfiInvalidPredictor
				reason: 'the ' , predictor printString , ' has invalid parameters']
]

{ #category : 'accessing' }
GtPdfiRowPredictor >> encodedRowLength [
	^self rowLength
]

{ #category : 'testing' }
GtPdfiRowPredictor >> hasValidRows [
	"PDF 32000-1 §7.4.4.4, Table 8: at least one column and one colour, and 1, 2, 4, 8 or 16 bits per component"
	^colors >= 1
		and: [columns >= 1 and: [#(1 2 4 8 16) includes: bitsPerComponent]]
]

{ #category : 'printing' }
GtPdfiRowPredictor >> predictorName [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiRowPredictor >> printOn: aStream [
	aStream
		nextPutAll: self predictorName;
		nextPutAll: ' predictor (';
		print: columns;
		nextPutAll: ' columns, ';
		print: colors;
		nextPutAll: ' colors, ';
		print: bitsPerComponent;
		nextPutAll: ' bits)'
]

{ #category : 'decoding' }
GtPdfiRowPredictor >> problemsIn: aByteArray [
	^#()
]

{ #category : 'accessing' }
GtPdfiRowPredictor >> rowLength [
	^(columns * colors * bitsPerComponent + 7) // 8
]

{ #category : 'initialization' }
GtPdfiRowPredictor >> setColors: aColors bitsPerComponent: aBits columns: aColumns [
	colors := aColors.
	bitsPerComponent := aBits.
	columns := aColumns
]

{ #category : 'decoding' }
GtPdfiRowPredictor >> unpredict: aByteArray then: aFilter name: aString [
	"A row longer than all the data comes from wrong parameters, and is never allocated"
	aByteArray isEmpty ifTrue: [^aFilter decode: aByteArray name: aString].
	self encodedRowLength > aByteArray size
		ifTrue: 
			[^GtPdfiDecodeFailedStream
				reason: 'the ' , self printString , ' has rows of '
						, self encodedRowLength printString , ' bytes, more than the '
						, aByteArray size printString , ' bytes of data'].
	^(self problemsIn: aByteArray)
		inject: (aFilter decode: (self unpredictRows: aByteArray) name: aString)
		into: [:outcome :each | outcome withProblem: each]
]

{ #category : 'decoding' }
GtPdfiRowPredictor >> unpredictRows: aByteArray [
	^self subclassResponsibility
]
