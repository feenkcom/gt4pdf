"
I turn code into lines of runs: plain, or highlighted headless by the Pharo styler.
"
Class {
	#name : 'GtPdfwLepiterHighlighter',
	#superclass : 'Object',
	#instVars : [
		'style'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterHighlighter class >> style: aStyle [
	^self new setStyle: aStyle
]

{ #category : 'highlighting' }
GtPdfwLepiterHighlighter >> addRun: aString style: anInlineStyle to: aLine [
	aString isEmpty
		ifFalse: [aLine add: (GtPdfwTextRun string: aString style: anInlineStyle)]
]

{ #category : 'highlighting' }
GtPdfwLepiterHighlighter >> linesOfStyledText: aBlText [
	"Span by span; CR, LF and CR LF end a line, and a line end at the very end adds no line"
	| lines line iterator previous |
	lines := OrderedCollection new.
	line := OrderedCollection new.
	previous := nil.
	iterator := aBlText iterator.
	[iterator hasNext] whileTrue: 
			[| span runStyle piece |
			span := iterator nextSpan.
			runStyle := self styleOfAttributes: span attributes.
			piece := WriteStream on: String new.
			span text asString do: 
					[:each |
					(each = Character cr or: [each = Character lf])
						ifTrue: 
							[(each = Character lf and: [previous = Character cr])
								ifFalse: 
									[self
										addRun: piece contents
										style: runStyle
										to: line.
									lines add: line asArray.
									line := OrderedCollection new.
									piece := WriteStream on: String new]]
						ifFalse: [piece nextPut: each].
					previous := each].
			self
				addRun: piece contents
				style: runStyle
				to: line].
	line isEmpty ifFalse: [lines add: line asArray].
	^lines asArray
]

{ #category : 'highlighting' }
GtPdfwLepiterHighlighter >> methodLines: aCompiledMethod [
	"WRITER.md §W11.6: a method source styled headless as a method; a styler error gives plain lines"
	^
	[| text |
	text := aCompiledMethod sourceCode asRopedText.
	(GtPharoStyler new)
		coderViewModel: (GtPharoMethodCoder forMethod: aCompiledMethod)
					asCoderViewModel;
		style: text.
	self linesOfStyledText: text]
			on: Error
			do: [:anError | self plainLines: aCompiledMethod sourceCode]
]

{ #category : 'highlighting' }
GtPdfwLepiterHighlighter >> methodSourceLines: aString [
	"A method source that is not compiled (a smalltalk-method code block), styled as a method"
	^
	[| text |
	text := aString asRopedText.
	(GtPharoStyler new)
		coderViewModel: (GtPharoMethodCoder forClass: Object source: aString)
					asCoderViewModel;
		style: text.
	self linesOfStyledText: text]
			on: Error
			do: [:anError | self plainLines: aString]
]

{ #category : 'highlighting' }
GtPdfwLepiterHighlighter >> plainLines: aString [
	^aString lines
		collect: [:each | {GtPdfwTextRun string: each style: style codeStyle}]
]

{ #category : 'initialization' }
GtPdfwLepiterHighlighter >> setStyle: aStyle [
	style := aStyle
]

{ #category : 'highlighting' }
GtPdfwLepiterHighlighter >> snippetLines: aString [
	"WRITER.md §W11.6: Pharo code styled headless as a snippet; a styler error gives plain lines"
	^
	[| text |
	text := aString asRopedText.
	(GtPharoStyler new)
		coderViewModel: (GtPharoSnippetCoder forSource: aString) asCoderViewModel;
		style: text.
	self linesOfStyledText: text]
			on: Error
			do: [:anError | self plainLines: aString]
]

{ #category : 'accessing' }
GtPdfwLepiterHighlighter >> style [
	^style
]

{ #category : 'highlighting' }
GtPdfwLepiterHighlighter >> styleOfAttributes: aCollectionOfAttributes [
	"WRITER.md §W11.6: the foreground colour in the light theme, weight 600 or more as bold, and italic; nothing else"
	| builder weight italic |
	builder := BlTextFontAndStyleBuilder new.
	aCollectionOfAttributes do: 
			[:each |
			each applyOnFontAndStyleBuilder: builder theme: BrGlamorousLightTheme new].
	weight := builder hasCustomFontWeight
				ifTrue: [builder fontWeight value]
				ifFalse: [400].
	italic := builder hasCustomFontSlant and: [builder fontSlant value > 0].
	^GtPdfwInlineStyle
		face: (GtPdfwFonts
				face: style monoFamilyName
				weight: (weight >= 600 ifTrue: [700] ifFalse: [400])
				italic: italic)
		size: style codeSize
		color: (builder hasCustomColor
				ifTrue: [builder color]
				ifFalse: [style codeStyle color])
]
