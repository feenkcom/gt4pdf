"
I am an abstract filter that decodes its input in Smalltalk and passes the result on. A GtPdfiFilterError signalled by a subclass while decoding becomes a GtPdfiDecodeFailedStream whose reason names the filter and the problem. A GtPdfiFilterProblem (report:) does not stop the decoding: its message becomes a problem of the outcome.
"
Class {
	#name : 'GtPdfiDecodingFilter',
	#superclass : 'GtPdfiNamedFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiDecodingFilter >> decode: aByteArray name: aString [
	| problems decoded |
	problems := OrderedCollection new.
	decoded := 
			[[self decodeBytes: aByteArray] on: GtPdfiFilterProblem
				do: 
					[:problem |
					problems add: self filterName , ': ' , problem messageText.
					problem resume]]
					on: GtPdfiFilterError
					do: 
						[:error |
						^GtPdfiDecodeFailedStream
							reason: self filterName , ' failed: ' , error messageText].
	^problems inject: (self pass: decoded name: aString)
		into: [:outcome :each | outcome withProblem: each]
]

{ #category : 'decoding' }
GtPdfiDecodingFilter >> decodeBytes: aByteArray [
	^self subclassResponsibility
]

{ #category : 'decoding' }
GtPdfiDecodingFilter >> describeByte: aByte at: anIndex [
	^'the byte ' , (aByte printStringBase: 16 length: 2 padded: true)
		, ' at offset ' , (anIndex - 1) printString
]

{ #category : 'testing' }
GtPdfiDecodingFilter >> endsInImageFilter [
	^next endsInImageFilter
]

{ #category : 'decoding' }
GtPdfiDecodingFilter >> fail: aString [
	^GtPdfiFilterError signal: aString
]

{ #category : 'decoding' }
GtPdfiDecodingFilter >> integerParameter: aKey default: anInteger [
	^(parameters at: aKey) parameterIntegerOr: anInteger
		ifInvalid: 
			[self
				fail: 'the decode parameter /' , aKey , ' '
						, (parameters at: aKey) printString , ' is not an integer']
]

{ #category : 'decoding' }
GtPdfiDecodingFilter >> isWhitespace: aByte [
	"PDF 32000-1 §7.2.2, Table 1: NUL, tab, line feed, form feed, carriage return and space"
	^#(0 9 10 12 13 32) includes: aByte
]

{ #category : 'decoding' }
GtPdfiDecodingFilter >> pass: aByteArray name: aString [
	^next decode: aByteArray name: aString
]

{ #category : 'decoding' }
GtPdfiDecodingFilter >> report: aString [
	GtPdfiFilterProblem signal: aString
]
