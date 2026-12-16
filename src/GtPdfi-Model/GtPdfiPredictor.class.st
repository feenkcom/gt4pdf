"
I am an abstract predictor of the /DecodeParms of a Flate or LZW filter (PDF 32000-1 §7.4.4.4). forParameters: answers the predictor that /Predictor names; it undoes itself on the decompressed data and hands them to the next filter.
"
Class {
	#name : 'GtPdfiPredictor',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPredictor class >> forParameters: aDictionary [
	"PDF 32000-1 §7.4.4.4: /Predictor 1 is none, 2 the TIFF predictor and 10 to 15 the PNG predictors"
	| predictor |
	predictor := (aDictionary at: 'Predictor') parameterIntegerOr: 1
				ifInvalid: 
					[^GtPdfiInvalidPredictor
						reason: (self notAnInteger: 'Predictor' in: aDictionary)].
	predictor = 1 ifTrue: [^GtPdfiNoPredictor new].
	predictor = 2 ifTrue: [^GtPdfiTiffPredictor rowsIn: aDictionary].
	(predictor between: 10 and: 15)
		ifTrue: [^GtPdfiPngPredictor rowsIn: aDictionary].
	^GtPdfiUnsupportedPredictor value: predictor
]

{ #category : 'instance creation' }
GtPdfiPredictor class >> notAnInteger: aKey in: aDictionary [
	^'the decode parameter /' , aKey , ' '
		, (aDictionary at: aKey) printString , ' is not an integer'
]

{ #category : 'decoding' }
GtPdfiPredictor >> unpredict: aByteArray then: aFilter name: aString [
	^self subclassResponsibility
]
