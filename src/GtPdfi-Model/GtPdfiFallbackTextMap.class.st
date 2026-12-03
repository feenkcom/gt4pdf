"
I combine two text maps: the text of a code comes from the first map and, when it has none, from the second. A simple font with a /ToUnicode CMap uses me, with its encoding map as the fallback.
"
Class {
	#name : 'GtPdfiFallbackTextMap',
	#superclass : 'GtPdfiTextMap',
	#instVars : [
		'first',
		'then'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFallbackTextMap class >> first: aTextMap then: anotherTextMap [
	^self new setFirst: aTextMap then: anotherTextMap
]

{ #category : 'accessing' }
GtPdfiFallbackTextMap >> codeTexts [
	| fallbackTexts |
	fallbackTexts := then codeTexts
				reject: [:each | first includesCodeValue: each code].
	^(fallbackTexts , first codeTexts
		asSortedCollection: [:a :b | a code <= b code]) asArray
]

{ #category : 'testing' }
GtPdfiFallbackTextMap >> includesCodeValue: anInteger [
	^(first includesCodeValue: anInteger)
		or: [then includesCodeValue: anInteger]
]

{ #category : 'printing' }
GtPdfiFallbackTextMap >> kindName [
	^first kindName , ', then ' , then kindName
]

{ #category : 'initialization' }
GtPdfiFallbackTextMap >> setFirst: aTextMap then: anotherTextMap [
	first := aTextMap.
	then := anotherTextMap
]

{ #category : 'accessing' }
GtPdfiFallbackTextMap >> textOf: aCode [
	^(first textOf: aCode) or: then of: aCode
]
