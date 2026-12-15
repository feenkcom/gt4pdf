"
I give every number the layout uses (faces, sizes, line heights, spaces, indents, colours), as exact integers and Fractions. A custom style is a subclass that overrides some of my methods.
"
Class {
	#name : 'GtPdfwStyle',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwStyle class >> default [
	^self new
]

{ #category : 'views' }
GtPdfwStyle class >> textOf: aValue [
	^aValue gtDisplayString
]

{ #category : 'views' }
GtPdfwStyle class >> valuesListOf: aBlock question: aString on: aView [
	^(aView columnedList)
		title: 'Values';
		question: aString;
		priority: 10;
		items: aBlock;
		column: 'Element'
			text: [:each | each key]
			width: 140;
		column: 'Values'
			text: [:each | ', ' join: (each value collect: [:value | self textOf: value])]
]

{ #category : 'body' }
GtPdfwStyle >> bodyColor [
	^Color black
]

{ #category : 'body' }
GtPdfwStyle >> bodyFace [
	^GtPdfwFonts sansRegular
]

{ #category : 'body' }
GtPdfwStyle >> bodyLineHeight [
	^14
]

{ #category : 'body' }
GtPdfwStyle >> bodySize [
	^10
]

{ #category : 'body' }
GtPdfwStyle >> bodySpaceAfter [
	^6
]

{ #category : 'body' }
GtPdfwStyle >> bodySpaceBefore [
	^0
]

{ #category : 'body' }
GtPdfwStyle >> bodyStyle [
	^GtPdfwInlineStyle
		face: self bodyFace
		size: self bodySize
		color: self bodyColor
]

{ #category : 'inline' }
GtPdfwStyle >> boldItalicOf: anInlineStyle [
	^self italicOf: (self boldOf: anInlineStyle)
]

{ #category : 'inline' }
GtPdfwStyle >> boldOf: anInlineStyle [
	"WRITER.md §W8.1: bold makes the block's face bold, keeping its slant"
	^anInlineStyle withFace: (GtPdfwFonts
				face: anInlineStyle face familyName
				weight: 700
				italic: anInlineStyle face isItalic)
]

{ #category : 'lists' }
GtPdfwStyle >> bulletMarker [
	^String with: (Character value: 16r2022)
]

{ #category : 'figures' }
GtPdfwStyle >> captionFace [
	^GtPdfwFonts sansItalic
]

{ #category : 'figures' }
GtPdfwStyle >> captionLineHeight [
	^12
]

{ #category : 'figures' }
GtPdfwStyle >> captionSize [
	^9
]

{ #category : 'figures' }
GtPdfwStyle >> captionSpaceAfter [
	^0
]

{ #category : 'figures' }
GtPdfwStyle >> captionSpaceBefore [
	^2
]

{ #category : 'figures' }
GtPdfwStyle >> captionStyle [
	^GtPdfwInlineStyle
		face: self captionFace
		size: self captionSize
		color: self bodyColor
]

{ #category : 'code' }
GtPdfwStyle >> codeBackground [
	^Color gray: 0.95
]

{ #category : 'code' }
GtPdfwStyle >> codeContinuationSpaces [
	"WRITER.md §W8.3: a cut code line continues indented by the width of two spaces"
	^2
]

{ #category : 'code' }
GtPdfwStyle >> codeFace [
	^GtPdfwFonts monoRegular
]

{ #category : 'code' }
GtPdfwStyle >> codeLineHeight [
	^11
]

{ #category : 'code' }
GtPdfwStyle >> codePadding [
	^4
]

{ #category : 'code' }
GtPdfwStyle >> codeSize [
	^17 / 2
]

{ #category : 'code' }
GtPdfwStyle >> codeSpaceAfter [
	^6
]

{ #category : 'code' }
GtPdfwStyle >> codeSpaceBefore [
	^6
]

{ #category : 'code' }
GtPdfwStyle >> codeStyle [
	^GtPdfwInlineStyle
		face: self codeFace
		size: self codeSize
		color: self bodyColor
]

{ #category : 'code' }
GtPdfwStyle >> codeTabWidth [
	"WRITER.md §W8.3: tabs become four spaces in code"
	^4
]

{ #category : 'contents' }
GtPdfwStyle >> contentsFace [
	^GtPdfwFonts sansRegular
]

{ #category : 'contents' }
GtPdfwStyle >> contentsLabelGap [
	^12
]

{ #category : 'contents' }
GtPdfwStyle >> contentsLevelIndent [
	^10
]

{ #category : 'contents' }
GtPdfwStyle >> contentsLineHeight [
	^14
]

{ #category : 'contents' }
GtPdfwStyle >> contentsMaximumLevels [
	^6
]

{ #category : 'contents' }
GtPdfwStyle >> contentsSize [
	^10
]

{ #category : 'contents' }
GtPdfwStyle >> contentsStyle [
	^GtPdfwInlineStyle
		face: self contentsFace
		size: self contentsSize
		color: self bodyColor
]

{ #category : 'contents' }
GtPdfwStyle >> contentsTitle [
	^'Contents'
]

{ #category : 'contents' }
GtPdfwStyle >> contentsTitleFace [
	^GtPdfwFonts sansBold
]

{ #category : 'contents' }
GtPdfwStyle >> contentsTitleLineHeight [
	^26
]

{ #category : 'contents' }
GtPdfwStyle >> contentsTitleSize [
	^20
]

{ #category : 'contents' }
GtPdfwStyle >> contentsTitleSpaceAfter [
	^14
]

{ #category : 'contents' }
GtPdfwStyle >> contentsTitleStyle [
	^GtPdfwInlineStyle
		face: self contentsTitleFace
		size: self contentsTitleSize
		color: self bodyColor
]

{ #category : 'figures' }
GtPdfwStyle >> figureMaximumHeightFraction [
	"WRITER.md §W8.4: a figure is at most 0.6 of the frame height"
	^3 / 5
]

{ #category : 'figures' }
GtPdfwStyle >> figureSpaceAfter [
	^6
]

{ #category : 'figures' }
GtPdfwStyle >> figureSpaceBefore [
	^6
]

{ #category : 'views' }
GtPdfwStyle >> gtValuesFor: aView [
	<gtView>
	^GtPdfwStyle
		valuesListOf: [self values]
		question: 'Which faces, sizes, line heights, spaces and colours does this style use?'
		on: aView
]

{ #category : 'headings' }
GtPdfwStyle >> headingFaceOfLevel: aLevel [
	^GtPdfwFonts sansBold
]

{ #category : 'headings' }
GtPdfwStyle >> headingLineHeightOfLevel: aLevel [
	^#(26 20 17 14 14 14) at: aLevel
]

{ #category : 'headings' }
GtPdfwStyle >> headingSizeOfLevel: aLevel [
	"WRITER.md §W8.1: level 1 is the chapter title"
	^
	{20.
	15.
	25 / 2.
	21 / 2.
	21 / 2.
	21 / 2} at: aLevel
]

{ #category : 'headings' }
GtPdfwStyle >> headingSpaceAfterOfLevel: aLevel [
	^#(14 6 4 3 3 3) at: aLevel
]

{ #category : 'headings' }
GtPdfwStyle >> headingSpaceBeforeOfLevel: aLevel [
	^#(0 14 12 10 10 10) at: aLevel
]

{ #category : 'headings' }
GtPdfwStyle >> headingStyleOfLevel: aLevel [
	^GtPdfwInlineStyle
		face: (self headingFaceOfLevel: aLevel)
		size: (self headingSizeOfLevel: aLevel)
		color: self bodyColor
]

{ #category : 'views' }
GtPdfwStyle >> headingValuesOfLevel: aLevel [
	^
	{self headingFaceOfLevel: aLevel.
	self headingSizeOfLevel: aLevel.
	self headingLineHeightOfLevel: aLevel.
	self headingSpaceBeforeOfLevel: aLevel.
	self headingSpaceAfterOfLevel: aLevel}
]

{ #category : 'inline' }
GtPdfwStyle >> inlineCodeBackground [
	^Color gray: 0.93
]

{ #category : 'inline' }
GtPdfwStyle >> inlineCodeOf: anInlineStyle [
	"WRITER.md §W8.1: inline code uses mono with the run's weight (400 or 700) and slant, at 0.9 of the size"
	^GtPdfwInlineStyle
		face: (self monoFaceOfWeight: anInlineStyle face weight
				italic: anInlineStyle face isItalic)
		size: anInlineStyle fontSize * self inlineCodeSizeFactor
		color: anInlineStyle color
		background: self inlineCodeBackground
]

{ #category : 'inline' }
GtPdfwStyle >> inlineCodeSizeFactor [
	^9 / 10
]

{ #category : 'inline' }
GtPdfwStyle >> italicOf: anInlineStyle [
	^anInlineStyle withFace: (GtPdfwFonts
				face: anInlineStyle face familyName
				weight: anInlineStyle face weight
				italic: true)
]

{ #category : 'inline' }
GtPdfwStyle >> linkColor [
	^Color r: 0 g: 0.33 b: 0.67
]

{ #category : 'inline' }
GtPdfwStyle >> linkOf: anInlineStyle [
	^anInlineStyle withColor: self linkColor
]

{ #category : 'lists' }
GtPdfwStyle >> listIndent [
	^14
]

{ #category : 'lists' }
GtPdfwStyle >> listMarkerGap [
	^4
]

{ #category : 'lists' }
GtPdfwStyle >> listSpaceAfter [
	^6
]

{ #category : 'lists' }
GtPdfwStyle >> listSpaceBefore [
	^0
]

{ #category : 'inline' }
GtPdfwStyle >> monoFaceOfWeight: aWeight italic: aBoolean [
	"WRITER.md §W8.1: the mono family has two weights: 600 and more is bold (700), less is regular (400)"
	^GtPdfwFonts
		face: self monoFamilyName
		weight: (aWeight >= 600 ifTrue: [700] ifFalse: [400])
		italic: aBoolean
]

{ #category : 'inline' }
GtPdfwStyle >> monoFamilyName [
	^'Source Code Pro'
]

{ #category : 'nesting' }
GtPdfwStyle >> nestingIndent [
	^12
]

{ #category : 'nesting' }
GtPdfwStyle >> nestingMaximumLevels [
	^5
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderBoxColor [
	^Color gray: 0.6
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderBoxWidth [
	^1 / 2
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderColor [
	^Color gray: 0.4
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderFace [
	^GtPdfwFonts sansItalic
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderLineHeight [
	^12
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderPadding [
	^6
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderSize [
	^9
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderSpaceAfter [
	^6
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderSpaceBefore [
	^6
]

{ #category : 'placeholders' }
GtPdfwStyle >> placeholderStyle [
	^GtPdfwInlineStyle
		face: self placeholderFace
		size: self placeholderSize
		color: self placeholderColor
]

{ #category : 'printing' }
GtPdfwStyle >> printOn: aStream [
	aStream
		nextPutAll: 'style ';
		nextPutAll: self class name
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteBarColor [
	^Color gray: 0.7
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteBarWidth [
	^2
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteFace [
	^GtPdfwFonts sansItalic
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteIndent [
	^12
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteLineHeight [
	^14
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteSize [
	^10
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteSpaceAfter [
	^6
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteSpaceBefore [
	^0
]

{ #category : 'quotes' }
GtPdfwStyle >> quoteStyle [
	^GtPdfwInlineStyle
		face: self quoteFace
		size: self quoteSize
		color: self bodyColor
]

{ #category : 'tables' }
GtPdfwStyle >> tableCellPadding [
	^3
]

{ #category : 'tables' }
GtPdfwStyle >> tableFace [
	^GtPdfwFonts sansRegular
]

{ #category : 'tables' }
GtPdfwStyle >> tableHeaderFace [
	^GtPdfwFonts sansBold
]

{ #category : 'tables' }
GtPdfwStyle >> tableHeaderStyle [
	^GtPdfwInlineStyle
		face: self tableHeaderFace
		size: self tableSize
		color: self bodyColor
]

{ #category : 'tables' }
GtPdfwStyle >> tableLineHeight [
	^12
]

{ #category : 'tables' }
GtPdfwStyle >> tableRuleColor [
	^Color gray: 0.6
]

{ #category : 'tables' }
GtPdfwStyle >> tableRuleWidth [
	^1 / 2
]

{ #category : 'tables' }
GtPdfwStyle >> tableSize [
	^9
]

{ #category : 'tables' }
GtPdfwStyle >> tableSpaceAfter [
	^6
]

{ #category : 'tables' }
GtPdfwStyle >> tableSpaceBefore [
	^6
]

{ #category : 'tables' }
GtPdfwStyle >> tableStyle [
	^GtPdfwInlineStyle
		face: self tableFace
		size: self tableSize
		color: self bodyColor
]

{ #category : 'inline' }
GtPdfwStyle >> unresolvedLinkColor [
	"WRITER.md §W11.5: the colour of the label of a link that cannot be followed"
	^Color gray: 0.4
]

{ #category : 'views' }
GtPdfwStyle >> values [
	"WRITER.md §W8.1: every number the layout uses"
	^
	{'body paragraph' -> 
			{self bodyFace.
			self bodySize.
			self bodyLineHeight.
			self bodySpaceBefore.
			self bodySpaceAfter}.
	'chapter title' -> (self headingValuesOfLevel: 1).
	'heading level 2' -> (self headingValuesOfLevel: 2).
	'heading level 3' -> (self headingValuesOfLevel: 3).
	'heading levels 4-6' -> (self headingValuesOfLevel: 4).
	'inline code' -> 
			{self monoFamilyName.
			self inlineCodeSizeFactor.
			self inlineCodeBackground}.
	'code block' -> 
			{self codeFace.
			self codeSize.
			self codeLineHeight.
			self codeSpaceBefore.
			self codeSpaceAfter.
			self codeBackground.
			'padding' -> self codePadding.
			'tab' -> self codeTabWidth.
			'continuation spaces' -> self codeContinuationSpaces}.
	'link text' -> {self linkColor}.
	'list' -> 
			{self listSpaceBefore.
			self listSpaceAfter.
			'indent' -> self listIndent.
			'marker gap' -> self listMarkerGap.
			self bulletMarker}.
	'quote' -> 
			{self quoteFace.
			self quoteSize.
			self quoteLineHeight.
			self quoteSpaceBefore.
			self quoteSpaceAfter.
			'indent' -> self quoteIndent.
			'bar' -> self quoteBarWidth.
			self quoteBarColor}.
	'table' -> 
			{self tableFace.
			self tableHeaderFace.
			self tableSize.
			self tableLineHeight.
			self tableSpaceBefore.
			self tableSpaceAfter.
			'padding' -> self tableCellPadding.
			'rule' -> self tableRuleWidth.
			self tableRuleColor}.
	'figure' -> 
			{self figureSpaceBefore.
			self figureSpaceAfter.
			'height of frame' -> self figureMaximumHeightFraction}.
	'caption' -> 
			{self captionFace.
			self captionSize.
			self captionLineHeight.
			self captionSpaceBefore.
			self captionSpaceAfter}.
	'placeholder' -> 
			{self placeholderFace.
			self placeholderSize.
			self placeholderColor.
			self placeholderLineHeight.
			self placeholderSpaceBefore.
			self placeholderSpaceAfter.
			'box' -> self placeholderBoxWidth.
			self placeholderBoxColor.
			'padding' -> self placeholderPadding}.
	'nesting' -> 
			{'indent' -> self nestingIndent.
			'levels' -> self nestingMaximumLevels}.
	'table of contents' -> 
			{self contentsFace.
			self contentsSize.
			self contentsLineHeight.
			self contentsTitle.
			self contentsTitleFace.
			self contentsTitleSize.
			self contentsTitleLineHeight.
			self contentsTitleSpaceAfter.
			'level indent' -> self contentsLevelIndent.
			'levels' -> self contentsMaximumLevels.
			'label gap' -> self contentsLabelGap}}
]
