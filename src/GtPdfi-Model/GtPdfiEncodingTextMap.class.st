"
I am the text map of a simple font built from its encoding: a base encoding for the 256 one-byte codes (WinAnsiEncoding, MacRomanEncoding, StandardEncoding or none; without /Encoding, StandardEncoding for Type1 fonts other than Symbol and ZapfDingbats), then the /Differences. A glyph name without known text leaves its code without text.
"
Class {
	#name : 'GtPdfiEncodingTextMap',
	#superclass : 'GtPdfiTextMap',
	#instVars : [
		'codeTexts',
		'nextCode'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiEncodingTextMap class >> font: aSimpleFont [
	^self new setFont: aSimpleFont
]

{ #category : 'initialization' }
GtPdfiEncodingTextMap >> addDifferenceName: aString [
	"INSTRUCTIONS §7.8 rule 2: a name without text leaves the code without text, also when the base encoding had one"
	(nextCode between: 0 and: codeTexts size - 1)
		ifTrue: 
			[codeTexts at: nextCode + 1
				put: (self
						codeTextOf: (GtPdfiTextEncodings codePointOfName: aString)
						code: nextCode
						origin: 'Differences')].
	nextCode := nextCode + 1
]

{ #category : 'initialization' }
GtPdfiEncodingTextMap >> codeTextOf: aCodePoint code: anInteger origin: anOriginName [
	^aCodePoint = 0
		ifTrue: [GtPdfiNoCodeText new]
		ifFalse: 
			[GtPdfiCodeText
				code: anInteger
				text: (String with: (Character value: aCodePoint))
				origin: anOriginName]
]

{ #category : 'accessing' }
GtPdfiEncodingTextMap >> codeTexts [
	^codeTexts select: [:each | each isPresent]
]

{ #category : 'testing' }
GtPdfiEncodingTextMap >> includesCodeValue: anInteger [
	^(anInteger between: 0 and: codeTexts size - 1)
		and: [(codeTexts at: anInteger + 1) isPresent]
]

{ #category : 'printing' }
GtPdfiEncodingTextMap >> kindName [
	^'encoding'
]

{ #category : 'initialization' }
GtPdfiEncodingTextMap >> setBase: anEncodingName [
	| table |
	table := GtPdfiTextEncodings baseEncodings at: anEncodingName
				ifAbsent: [Array new: 256 withAll: 0].
	codeTexts := (1 to: table size) collect: 
					[:index |
					self
						codeTextOf: (table at: index)
						code: index - 1
						origin: anEncodingName]
]

{ #category : 'initialization' }
GtPdfiEncodingTextMap >> setFont: aSimpleFont [
	"INSTRUCTIONS §7.8 rule 2: the base encoding, then the /Differences"
	| encoding |
	encoding := aSimpleFont dictionary resolvedAt: 'Encoding'.
	self
		setBase: (aSimpleFont baseEncodingNameFor: encoding baseEncodingEntry).
	nextCode := codeTexts size.
	encoding differencesItems
		do: [:each | each resolved addDifferenceTo: self]
]

{ #category : 'initialization' }
GtPdfiEncodingTextMap >> setNextCode: anInteger [
	nextCode := anInteger
]

{ #category : 'accessing' }
GtPdfiEncodingTextMap >> textOf: aCode [
	^aCode size = 1
		ifTrue: [codeTexts at: aCode first + 1]
		ifFalse: [GtPdfiNoCodeText new]
]
