"
I am a page template: a page size and margins, the frame they leave, and the decorations of a laid-out page (the chapter title in the header, the page label in the footer).
"
Class {
	#name : 'GtPdfwPageTemplate',
	#superclass : 'Object',
	#instVars : [
		'pageSize',
		'margin'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPageTemplate class >> a4 [
	^self pageSize: GtPdfwPageSize a4
]

{ #category : 'instance creation' }
GtPdfwPageTemplate class >> letter [
	^self pageSize: GtPdfwPageSize letter
]

{ #category : 'instance creation' }
GtPdfwPageTemplate class >> pageSize: aPageSize [
	"WRITER.md §W8.5: margins of 566929/10000 points on every side"
	^self new setPageSize: aPageSize margin: 566929 / 10000
]

{ #category : 'decorations' }
GtPdfwPageTemplate >> decorate: aLaidOutPage [
	"WRITER.md §W8.5: the chapter title on every page of a chapter but its first, and the page label"
	^aLaidOutPage isChapterStart
		ifTrue: [{self footerFor: aLaidOutPage labelText}]
		ifFalse: 
			[
			{self headerFor: aLaidOutPage chapterTitle.
			self footerFor: aLaidOutPage labelText}]
]

{ #category : 'decorations' }
GtPdfwPageTemplate >> decorateContentsPageLabelled: aString [
	"WRITER.md §W8.5: table-of-contents pages have the footer only"
	^{self footerFor: aString}
]

{ #category : 'decorations' }
GtPdfwPageTemplate >> decorationStyle [
	^GtPdfwInlineStyle
		face: GtPdfwFonts sansRegular
		size: 17 / 2
		color: (Color gray: 0.4)
]

{ #category : 'decorations' }
GtPdfwPageTemplate >> footerBaseline [
	^28
]

{ #category : 'decorations' }
GtPdfwPageTemplate >> footerFor: aString [
	| style |
	style := self decorationStyle.
	^style
		textCommand: aString
		at: ((pageSize width - (style widthOfString: aString)) / 2)
				@ self footerBaseline
		origin: GtPdfwNoOrigin new
]

{ #category : 'frame' }
GtPdfwPageTemplate >> frameBottom [
	"Top-down, from the top of the page"
	^pageSize height - margin
]

{ #category : 'frame' }
GtPdfwPageTemplate >> frameHeight [
	^pageSize height - (2 * margin)
]

{ #category : 'frame' }
GtPdfwPageTemplate >> frameLeft [
	^margin
]

{ #category : 'frame' }
GtPdfwPageTemplate >> frameRight [
	^pageSize width - margin
]

{ #category : 'frame' }
GtPdfwPageTemplate >> frameTop [
	"Top-down, from the top of the page"
	^margin
]

{ #category : 'frame' }
GtPdfwPageTemplate >> frameWidth [
	^pageSize width - (2 * margin)
]

{ #category : 'views' }
GtPdfwPageTemplate >> gtValuesFor: aView [
	<gtView>
	^GtPdfwStyle
		valuesListOf: [self values]
		question: 'Which page size, margins, frame, header and footer does this template define?'
		on: aView
]

{ #category : 'decorations' }
GtPdfwPageTemplate >> headerBaselineBelowTop [
	^34
]

{ #category : 'decorations' }
GtPdfwPageTemplate >> headerFor: aString [
	| style |
	style := self decorationStyle.
	^style
		textCommand: (style cut: aString toWidth: self frameWidth)
		at: margin @ (pageSize height - self headerBaselineBelowTop)
		origin: GtPdfwNoOrigin new
]

{ #category : 'accessing' }
GtPdfwPageTemplate >> margin [
	^margin
]

{ #category : 'accessing' }
GtPdfwPageTemplate >> pageSize [
	^pageSize
]

{ #category : 'printing' }
GtPdfwPageTemplate >> printOn: aStream [
	aStream
		nextPutAll: self class name;
		space;
		print: pageSize
]

{ #category : 'initialization' }
GtPdfwPageTemplate >> setPageSize: aPageSize margin: aNumber [
	pageSize := aPageSize.
	margin := aNumber
]

{ #category : 'views' }
GtPdfwPageTemplate >> values [
	"WRITER.md §W8.5: every number of the template"
	^
	{'page' -> {pageSize}.
	'margins' -> {margin}.
	'frame' -> 
			{self frameWidth.
			self frameHeight}.
	'header' -> 
			{self decorationStyle.
			self decorationStyle color.
			'baseline below the top' -> self headerBaselineBelowTop}.
	'footer' -> 
			{self decorationStyle.
			self decorationStyle color.
			'baseline' -> self footerBaseline}}
]
