"
I represent a simple font, any font that is not Type0 or a CIDFont, with one-byte codes. My widths come from /Widths starting at /FirstChar, with /MissingWidth for other codes and Type3 widths scaled by /FontMatrix; my text map is /ToUnicode with the encoding as fallback.
"
Class {
	#name : 'GtPdfiSimpleFont',
	#superclass : 'GtPdfiFont',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'text map' }
GtPdfiSimpleFont >> baseEncodingNameFor: anEncodingEntry [
	^anEncodingEntry isNull
		ifTrue: [self defaultBaseEncodingName]
		ifFalse: [anEncodingEntry nameOr: '']
]

{ #category : 'content' }
GtPdfiSimpleFont >> codespace [
	"INSTRUCTIONS §7.3: simple fonts use one byte per code"
	^GtPdfiCodespace oneByte
]

{ #category : 'text map' }
GtPdfiSimpleFont >> defaultBaseEncodingName [
	"INSTRUCTIONS §7.8 rule 2: TrueType, Type3, Symbol and ZapfDingbats keep their built-in encodings in the font program"
	^((#('Type1' 'MMType1') includes: self subtype)
		and: [(#('Symbol' 'ZapfDingbats') includes: self unprefixedBaseFont) not])
			ifTrue: ['StandardEncoding']
			ifFalse: ['']
]

{ #category : 'text map' }
GtPdfiSimpleFont >> newTextMap [
	"INSTRUCTIONS §7.8: /ToUnicode first, then the encoding"
	^self toUnicodeTextMap fallbackTo: (GtPdfiEncodingTextMap font: self)
]

{ #category : 'content' }
GtPdfiSimpleFont >> textSpaceWidthOf: aCode ifUnknown: aBlock [
	"PDF 32000-1 §9.6.2.1: /Widths from /FirstChar, /MissingWidth for the other codes"
	| widths index |
	widths := (self dictionary resolvedAt: 'Widths') items.
	widths isEmpty ifTrue: [^aBlock value].
	index := (GtPdfiCodespace valueOf: aCode)
				- ((self dictionary resolvedAt: 'FirstChar') integerOr: 0) + 1.
	^((index between: 1 and: widths size)
		ifTrue: [(widths at: index) resolved numberOr: 0]
		ifFalse: [(self descriptor resolvedAt: 'MissingWidth') numberOr: 0])
			* self widthScale
]

{ #category : 'text map' }
GtPdfiSimpleFont >> unprefixedBaseFont [
	^(self baseFont includes: $+)
		ifTrue: [self baseFont copyAfterLast: $+]
		ifFalse: [self baseFont]
]

{ #category : 'views' }
GtPdfiSimpleFont >> widthRows [
	| firstChar |
	firstChar := (self dictionary resolvedAt: 'FirstChar') integerOr: 0.
	^(self dictionary resolvedAt: 'Widths') items asArray withIndexCollect: 
			[:each :position |
			(firstChar + position - 1) printString -> (each resolved numberOr: 0)]
]

{ #category : 'content' }
GtPdfiSimpleFont >> widthScale [
	"PDF 32000-1 §9.6.5: Type3 widths are in glyph space, mapped by /FontMatrix; other widths are 1/1000 em"
	| matrix |
	matrix := (self dictionary resolvedAt: 'FontMatrix') items.
	^(self subtype = 'Type3' and: [matrix notEmpty])
		ifTrue: [matrix first resolved numberOr: 1 / 1000]
		ifFalse: [1 / 1000]
]
