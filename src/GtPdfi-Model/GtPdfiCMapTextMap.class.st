"
I am the text map read from a font's /ToUnicode CMap. I map code values to text from its bfchar and bfrange entries, decoded as UTF-16BE, and answer a GtPdfiNoCodeText for a code without an entry.
"
Class {
	#name : 'GtPdfiCMapTextMap',
	#superclass : 'GtPdfiTextMap',
	#instVars : [
		'texts'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiCMapTextMap class >> fromCMap: aByteSource [
	^self new
		setOperations: (GtPdfiContentTokenizer on: aByteSource) operations
]

{ #category : 'initialization' }
GtPdfiCMapTextMap >> addCharsIn: someOperands [
	1 to: someOperands size - 1
		by: 2
		do: 
			[:index |
			(someOperands at: index) addCMapCharTo: self
				destination: (someOperands at: index + 1)]
]

{ #category : 'initialization' }
GtPdfiCMapTextMap >> addEntriesOf: anOperation [
	"INSTRUCTIONS §7.8 rule 1: only the bfchar and bfrange blocks map codes to text"
	anOperation name = 'endbfchar'
		ifTrue: [self addCharsIn: anOperation operands].
	anOperation name = 'endbfrange'
		ifTrue: [self addRangesIn: anOperation operands]
]

{ #category : 'initialization' }
GtPdfiCMapTextMap >> addRangesIn: someOperands [
	1 to: someOperands size - 2
		by: 3
		do: 
			[:index |
			(someOperands at: index)
				addCMapRangeTo: self
				high: (someOperands at: index + 1)
				destination: (someOperands at: index + 2)]
]

{ #category : 'accessing' }
GtPdfiCMapTextMap >> codeTexts [
	^(texts associations asSortedCollection: [:a :b | a key <= b key]) asArray
		collect: 
			[:each |
			GtPdfiCodeText
				code: each key
				text: each value
				origin: 'ToUnicode']
]

{ #category : 'testing' }
GtPdfiCMapTextMap >> includesCodeValue: anInteger [
	^texts includesKey: anInteger
]

{ #category : 'printing' }
GtPdfiCMapTextMap >> kindName [
	^'ToUnicode'
]

{ #category : 'initialization' }
GtPdfiCMapTextMap >> putCode: anInteger utf16: aByteArray [
	"INSTRUCTIONS §7.8 rule 1: an empty destination or one with an odd number of bytes is no entry; a later entry replaces an earlier one"
	(aByteArray notEmpty and: [aByteArray size even])
		ifTrue: 
			[texts at: anInteger put: (GtPdfiTextEncodings stringFromUtf16: aByteArray)]
]

{ #category : 'initialization' }
GtPdfiCMapTextMap >> setOperations: anOperationCollection [
	texts := Dictionary new.
	anOperationCollection do: [:each | self addEntriesOf: each]
]

{ #category : 'accessing' }
GtPdfiCMapTextMap >> textOf: aCode [
	"INSTRUCTIONS §7.8 rule 1: a code is matched by its value"
	| value |
	value := GtPdfiCodespace valueOf: aCode.
	^texts
		at: value
		ifPresent: [:text | GtPdfiCodeText code: value text: text origin: 'ToUnicode']
		ifAbsent: [GtPdfiNoCodeText new]
]
