"
I represent a CIDFont (CIDFontType0 or CIDFontType2), the descendant of a Type0 font. I read the width of each CID from /W with /DW as default, use a two-byte codespace and have no text map; my parent is the Type0 font, or a GtPdfiMissingFont when no Type0 font refers to me.
"
Class {
	#name : 'GtPdfiCIDFont',
	#superclass : 'GtPdfiFont',
	#instVars : [
		'parent',
		'widths',
		'defaultWidth'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiCIDFont class >> document: aDocument object: anObject parent: aFont [
	^self new setDocument: aDocument object: anObject parent: aFont
]

{ #category : 'content' }
GtPdfiCIDFont >> codespace [
	^GtPdfiCodespace twoByte
]

{ #category : 'text map' }
GtPdfiCIDFont >> newTextMap [
	^GtPdfiNoTextMap new
]

{ #category : 'accessing' }
GtPdfiCIDFont >> parent [
	^parent
]

{ #category : 'accessing' }
GtPdfiCIDFont >> parentDescription [
	^parent printString
]

{ #category : 'initialization' }
GtPdfiCIDFont >> setDocument: aDocument object: anObject parent: aFont [
	self setDocument: aDocument object: anObject.
	parent := aFont.
	defaultWidth := (self dictionary resolvedAt: 'DW') numberOr: 1000.
	widths := self widthsFrom: (self dictionary resolvedAt: 'W') items
]

{ #category : 'content' }
GtPdfiCIDFont >> textSpaceWidthOf: aCode ifUnknown: aBlock [
	^(self widthOfCid: (GtPdfiCodespace valueOf: aCode)) / 1000
]

{ #category : 'content' }
GtPdfiCIDFont >> widthOfCid: anInteger [
	^widths at: anInteger ifAbsent: [defaultWidth]
]

{ #category : 'views' }
GtPdfiCIDFont >> widthRows [
	^(Array with: 'default (/DW)' -> defaultWidth)
		, ((widths keys asSortedCollection: [:a :b | a <= b])
				collect: [:each | ('CID ' , each printString) -> (widths at: each)])
					asArray
]

{ #category : 'initialization' }
GtPdfiCIDFont >> widthsFrom: anArray [
	"PDF 32000-1 §9.7.4.3: /W holds 'c [w1 w2 ...]' and 'cFirst cLast w' groups"
	| result index |
	result := Dictionary new.
	index := 1.
	[index < anArray size] whileTrue: 
			[| first next |
			first := (anArray at: index) resolved integerOr: 0.
			next := (anArray at: index + 1) resolved.
			next items isEmpty
				ifTrue: 
					[index + 2 <= anArray size
						ifTrue: 
							[first to: (next integerOr: first)
								do: 
									[:cid |
									result at: cid
										put: ((anArray at: index + 2) resolved numberOr: defaultWidth)]].
					index := index + 3]
				ifFalse: 
					[next items doWithIndex: 
							[:each :offset |
							result at: first + offset - 1 put: (each resolved numberOr: defaultWidth)].
					index := index + 2]].
	^result
]
