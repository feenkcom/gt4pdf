"
I break the text of inline runs into lines at an available width, by the rules of WRITER.md §W8.3, with exact widths.
"
Class {
	#name : 'GtPdfwLineBreaker',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'spans',
		'sums'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'breaking' }
GtPdfwLineBreaker class >> linesOfRuns: aCollectionOfRuns width: aNumber [
	"WRITER.md §W8.3: the lines of text runs at an available width; outside code a tab is one space"
	^(self runs: aCollectionOfRuns tabWidth: 1) linesAt: aNumber
]

{ #category : 'instance creation' }
GtPdfwLineBreaker class >> runs: aCollection tabWidth: anInteger [
	| spans |
	spans := OrderedCollection new.
	aCollection do: [:each | each addSpansTo: spans link: GtPdfwNoLinkRun new].
	^self new setSpans: spans tabWidth: anInteger
]

{ #category : 'breaking' }
GtPdfwLineBreaker >> break: anInterval at: aWidth into: aCollection [
	| lineStart lineStop |
	anInterval isEmpty
		ifTrue: [^aCollection add: (self emptyLineAt: anInterval first)].
	lineStart := anInterval first.
	lineStop := lineStart - 1.
	(self piecesOf: anInterval) do: 
			[:piece |
			(self trimmedWidthFrom: lineStart to: piece last) <= aWidth
				ifTrue: [lineStop := piece last]
				ifFalse: 
					[lineStart := self
								endLineFrom: lineStart
								to: lineStop
								before: piece
								at: aWidth
								into: aCollection.
					lineStart := self
								cut: lineStart
								to: piece last
								at: aWidth
								into: aCollection.
					lineStop := piece last]].
	aCollection add: (self lineFrom: lineStart to: lineStop indent: 0)
]

{ #category : 'breaking' }
GtPdfwLineBreaker >> breakCode: anInterval at: aWidth continuationSpaces: aCount into: aCollection [
	| start indent |
	anInterval isEmpty
		ifTrue: [^aCollection add: (self emptyLineAt: anInterval first)].
	start := anInterval first.
	indent := 0.
	
	[| stop |
	stop := indent + (self trimmedWidthFrom: start to: anInterval last)
				> aWidth
					ifTrue: 
						[self
							lastFittingFrom: start
							to: anInterval last
							at: aWidth
							indent: indent]
					ifFalse: [anInterval last].
	aCollection add: (self lineFrom: start to: stop indent: indent).
	indent := ((spans at: start) style widthOf: Character space) * aCount.
	start := stop + 1.
	start <= anInterval last
		and: [(self isBlankFrom: start to: anInterval last) not]]
			whileTrue
]

{ #category : 'breaking' }
GtPdfwLineBreaker >> codeLinesAt: aWidth continuationSpaces: aCount [
	"WRITER.md §W8.3: code lines are never cut at spaces; a line wider than the block is cut after the last character that fits and continues indented"
	| lines |
	lines := OrderedCollection new.
	self hardLines do: 
			[:each |
			self
				breakCode: each
				at: aWidth
				continuationSpaces: aCount
				into: lines].
	lines isEmpty ifTrue: [lines add: (self emptyLineAt: 1)].
	^lines asArray
]

{ #category : 'breaking' }
GtPdfwLineBreaker >> cut: aStart to: aStop at: aWidth into: aCollection [
	"WRITER.md §W8.3: a too-wide piece is cut after the last character that fits, at least one per line; the rest starts the next line without leading spaces"
	| rest |
	rest := aStart.
	[(self trimmedWidthFrom: rest to: aStop) > aWidth] whileTrue: 
			[| last |
			last := self
						lastFittingFrom: rest
						to: aStop
						at: aWidth
						indent: 0.
			aCollection add: (self lineFrom: rest to: last indent: 0).
			rest := last + 1.
			[rest <= aStop and: [self isSpaceAt: rest]] whileTrue: [rest := rest + 1]].
	^rest
]

{ #category : 'private' }
GtPdfwLineBreaker >> emptyLineAt: anIndex [
	^self
		lineFrom: anIndex
		to: anIndex - 1
		indent: 0
]

{ #category : 'breaking' }
GtPdfwLineBreaker >> endLineFrom: aStart to: aStop before: aPiece at: aWidth into: aCollection [
	"WRITER.md §W8.3: a piece that does not fit starts a new line, unless it is too wide itself and the line holds nothing but leading spaces; answers where the next line starts"
	aStop < aStart ifTrue: [^aPiece first].
	((self trimmedWidthFrom: aPiece first to: aPiece last) > aWidth
		and: [self isBlankFrom: aStart to: aStop]) ifTrue: [^aStart].
	aCollection add: (self lineFrom: aStart to: aStop indent: 0).
	^aPiece first
]

{ #category : 'private' }
GtPdfwLineBreaker >> hardLines [
	"WRITER.md §W8.3: CR, LF and CR LF end lines; a line end at the very end adds no line"
	| result start index |
	result := OrderedCollection new.
	start := 1.
	index := 1.
	[index <= characters size] whileTrue: 
			[(self isLineEnd: (characters at: index))
				ifTrue: 
					[result add: (start to: index - 1).
					((characters at: index) = Character cr and: 
							[index < characters size and: [(characters at: index + 1) = Character lf]])
						ifTrue: [index := index + 1].
					start := index + 1].
			index := index + 1].
	start <= characters size ifTrue: [result add: (start to: characters size)].
	^result
]

{ #category : 'private' }
GtPdfwLineBreaker >> isBlankFrom: aStart to: aStop [
	^(self trimmedStopFrom: aStart to: aStop) < aStart
]

{ #category : 'private' }
GtPdfwLineBreaker >> isLineEnd: aCharacter [
	^aCharacter = Character cr or: [aCharacter = Character lf]
]

{ #category : 'private' }
GtPdfwLineBreaker >> isSpaceAt: anIndex [
	^(characters at: anIndex) = Character space
]

{ #category : 'private' }
GtPdfwLineBreaker >> lastFittingFrom: aStart to: aStop at: aWidth indent: anIndent [
	"WRITER.md §W8.3: the last character after which the line still fits, at least the first one"
	| last |
	last := aStart.
	
	[last < aStop
		and: [anIndent + (self widthFrom: aStart to: last + 1) <= aWidth]]
			whileTrue: [last := last + 1].
	^last
]

{ #category : 'private' }
GtPdfwLineBreaker >> lineFrom: aStart to: aStop indent: anIndent [
	"WRITER.md §W8.3: trailing spaces are not part of the line; a fragment is the consecutive characters of one run"
	| stop fragments start |
	stop := self trimmedStopFrom: aStart to: aStop.
	fragments := OrderedCollection new.
	start := aStart.
	aStart to: stop
		do: 
			[:index |
			(index = stop or: [(spans at: index + 1) ~~ (spans at: index)])
				ifTrue: 
					[fragments add: (GtPdfwTextFragment
								span: (spans at: index)
								string: (String withAll: (characters copyFrom: start to: index))
								x: anIndent + (self widthFrom: aStart to: start - 1)
								trimmedWidth: (self trimmedWidthFrom: start to: index)).
					start := index + 1]].
	^GtPdfwTextLine fragments: fragments indent: anIndent
]

{ #category : 'breaking' }
GtPdfwLineBreaker >> linesAt: aWidth [
	"WRITER.md §W8.3: the lines of a paragraph at the available width"
	| lines |
	lines := OrderedCollection new.
	self hardLines do: [:each | self break: each at: aWidth into: lines].
	^lines asArray
]

{ #category : 'private' }
GtPdfwLineBreaker >> piecesOf: anInterval [
	"WRITER.md §W8.3: a piece ends after a space that is not followed by another space"
	| pieces start |
	pieces := OrderedCollection new.
	start := anInterval first.
	anInterval do: 
			[:index |
			((self isSpaceAt: index)
				and: [index = anInterval last or: [(self isSpaceAt: index + 1) not]])
					ifTrue: 
						[pieces add: (start to: index).
						start := index + 1]].
	start <= anInterval last ifTrue: [pieces add: (start to: anInterval last)].
	^pieces
]

{ #category : 'initialization' }
GtPdfwLineBreaker >> setSpans: aCollection tabWidth: anInteger [
	"WRITER.md §W8.3: tabs become spaces, line ends are kept, other characters below U+0020 are dropped"
	| characterList spanList |
	characterList := OrderedCollection new.
	spanList := OrderedCollection new.
	aCollection do: 
			[:span |
			span run string do: 
					[:each |
					each = Character tab
						ifTrue: 
							[anInteger timesRepeat: 
									[characterList add: Character space.
									spanList add: span]]
						ifFalse: 
							[((self isLineEnd: each) or: [each asInteger >= 16r20])
								ifTrue: 
									[characterList add: each.
									spanList add: span]]]].
	characters := characterList asArray.
	spans := spanList asArray.
	sums := Array new: characters size + 1.
	sums at: 1 put: 0.
	characters withIndexDo: 
			[:each :index |
			sums at: index + 1
				put: (sums at: index) + ((self isLineEnd: each)
								ifTrue: [0]
								ifFalse: [(spans at: index) style widthOf: each])]
]

{ #category : 'private' }
GtPdfwLineBreaker >> trimmedStopFrom: aStart to: aStop [
	| stop |
	stop := aStop.
	[stop >= aStart and: [self isSpaceAt: stop]] whileTrue: [stop := stop - 1].
	^stop
]

{ #category : 'private' }
GtPdfwLineBreaker >> trimmedWidthFrom: aStart to: aStop [
	^self widthFrom: aStart to: (self trimmedStopFrom: aStart to: aStop)
]

{ #category : 'private' }
GtPdfwLineBreaker >> widthFrom: aStart to: aStop [
	^(sums at: aStop + 1) - (sums at: aStart)
]
