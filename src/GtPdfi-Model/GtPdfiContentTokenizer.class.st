"
I tokenize content streams, and CMap data, which uses the same syntax, into operations: each operator with the operands before it. I look operators up in the GtPdfiOperator vocabulary (unknown names become GtPdfiUnknownOperator), read BI ... ID ... EI as one operation, treat R as an operator, and report syntax problems as GtPdfiContentSyntaxFinding.
"
Class {
	#name : 'GtPdfiContentTokenizer',
	#superclass : 'GtPdfiObjectParser',
	#instVars : [
		'vocabulary',
		'contentSource',
		'operations',
		'operands',
		'operandsStart'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> addOperand: aValue from: aStart [
	operands ifEmpty: [operandsStart := aStart].
	operands add: aValue
]

{ #category : 'parsing' }
GtPdfiContentTokenizer >> addOperationOf: anOperator from: aStart [
	"INSTRUCTIONS §7.1: an operation that spans two content streams is legal (PDF 32000-1 §7.8.2 divides them at token boundaries) and belongs to the first"
	| start operation |
	start := operands isEmpty ifTrue: [aStart] ifFalse: [operandsStart].
	operation := anOperator operationClass
				index: operations size
				operator: anOperator
				operands: operands asArray
				range: (source contentRangeFrom: start to: position)
				source: contentSource.
	operations add: operation.
	operands := OrderedCollection new
]

{ #category : 'inline images' }
GtPdfiContentTokenizer >> inlineImageEndFrom: aStart [
	"The offset of the EI that is preceded by whitespace and followed by whitespace or the end"
	| candidate |
	candidate := aStart.
	[candidate + 1 < bytes size] whileTrue: 
			[(self isInlineImageEndAt: candidate) ifTrue: [^candidate].
			candidate := candidate + 1].
	^bytes size
]

{ #category : 'inline images' }
GtPdfiContentTokenizer >> isInlineDataStartAt: anOffset [
	^(self byteAt: anOffset) = $I asInteger and: 
			[(self byteAt: anOffset + 1) = $D asInteger and: 
					[anOffset + 2 >= bytes size
						or: [self isWhitespace: (self byteAt: anOffset + 2)]]]
]

{ #category : 'inline images' }
GtPdfiContentTokenizer >> isInlineImageEndAt: anOffset [
	^(self byteAt: anOffset) = $E asInteger and: 
			[(self byteAt: anOffset + 1) = $I asInteger and: 
					[(self isWhitespace: (self byteAt: anOffset - 1)) and: 
							[anOffset + 2 >= bytes size
								or: [self isWhitespace: (self byteAt: anOffset + 2)]]]]
]

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> operations [
	^self operationsFor: GtPdfiNoContentSource new
]

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> operationsFor: aContentSource [
	contentSource := aContentSource.
	
	[self skipWhitespaceAndComments.
	self atEnd] whileFalse: [self readToken].
	operands ifNotEmpty: [self reportLeftoverOperands].
	^operations asArray
]

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> operatorNamed: aString [
	^vocabulary at: aString ifAbsent: [GtPdfiUnknownOperator named: aString]
]

{ #category : 'parsing' }
GtPdfiContentTokenizer >> parseNumberOrReference [
	"INSTRUCTIONS §7.1: content streams have no references, so R is an operator"
	| start |
	start := position.
	^self numberFrom: start token: self regularToken
]

{ #category : 'inline images' }
GtPdfiContentTokenizer >> readInlineImageFrom: aStart [
	"INSTRUCTIONS §7.1: BI <entries> ID <one whitespace byte> <data> <whitespace> EI"
	| dataStart end |
	
	[self skipWhitespaceAndComments.
	self atEnd or: [self isInlineDataStartAt: position]]
			whileFalse: [self addOperand: self parseValue from: aStart].
	dataStart := position + 3 min: bytes size.
	end := self inlineImageEndFrom: dataStart.
	self addOperand: (GtPdfiString
				bytes: (bytes copyFrom: dataStart + 1 to: (end - 1 max: dataStart))
				range: (GtPdfiByteRange
						source: source
						start: dataStart
						stop: (end - 1 max: dataStart)))
		from: aStart.
	position := end + 2 min: bytes size.
	self addOperationOf: (self operatorNamed: 'BI') from: aStart.
	end >= bytes size
		ifTrue: 
			[contentSource addFinding: (GtPdfiContentSyntaxFinding
						subject: operations last
						range: operations last range
						description: 'inline image without EI')]
]

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> readRegularTokenFrom: aStart [
	| token |
	token := self regularToken.
	(self isNumberToken: token)
		ifTrue: 
			[^self addOperand: (self numberFrom: aStart token: token) from: aStart].
	(#('true' 'false' 'null') includes: token)
		ifTrue: 
			[position := aStart.
			^self addOperand: self parseKeyword from: aStart].
	token = 'BI' ifTrue: [^self readInlineImageFrom: aStart].
	self addOperationOf: (self operatorNamed: token) from: aStart
]

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> readToken [
	| start |
	start := position.
	
	[(self isRegular: self peek)
		ifTrue: [self readRegularTokenFrom: start]
		ifFalse: [self addOperand: self parseValue from: start]]
			on: GtPdfiParseFailure
			do: [:failure | self skipMalformedFrom: start failure: failure]
]

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> reportLeftoverOperands [
	contentSource addFinding: (GtPdfiContentSyntaxFinding
				subject: contentSource
				range: (source contentRangeFrom: operandsStart to: position)
				description: operands size printString
						, ' operands without an operator at the end of the contents')
]

{ #category : 'initialization' }
GtPdfiContentTokenizer >> setSource: aByteSource [
	super setSource: aByteSource.
	vocabulary := GtPdfiOperator vocabulary.
	contentSource := GtPdfiNoContentSource new.
	operations := OrderedCollection new.
	operands := OrderedCollection new.
	operandsStart := 0
]

{ #category : 'tokenizing' }
GtPdfiContentTokenizer >> skipMalformedFrom: aStart failure: aFailure [
	position := (aFailure position max: aStart + 1) min: bytes size.
	contentSource addFinding: (GtPdfiContentSyntaxFinding
				subject: contentSource
				range: (source contentRangeFrom: aStart to: position)
				description: 'unreadable bytes skipped: ' , aFailure messageText)
]
