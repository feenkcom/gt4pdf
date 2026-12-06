"
I am the deferred content of the table of contents: the titles, levels and destination names of the chapters. At finish I write one linked line per chapter with its page label.
"
Class {
	#name : 'GtPdfwTableOfContents',
	#superclass : 'GtPdfwDeferredContent',
	#instVars : [
		'entries',
		'style',
		'template'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTableOfContents class >> chapterSource: aChapterSource style: aStyle template: aPageTemplate [
	^self
		entries: ((1 to: aChapterSource size) collect: 
					[:each |
					GtPdfwTableOfContentsEntry
						title: (aChapterSource titleAt: each)
						level: (aChapterSource levelAt: each)
						destinationName: (aChapterSource destinationNameAt: each)])
		style: aStyle
		template: aPageTemplate
]

{ #category : 'instance creation' }
GtPdfwTableOfContents class >> entries: aCollection style: aStyle template: aPageTemplate [
	^self new
		setEntries: aCollection asArray
		style: aStyle
		template: aPageTemplate
]

{ #category : 'commands' }
GtPdfwTableOfContents >> commandsForPage: anInteger context: aDeferredContext [
	"WRITER.md §W8.7: the footer, the title on the first page, then one linked line per chapter"
	| commands top |
	commands := OrderedCollection
				withAll: (template decorateContentsPageLabelled: (aDeferredContext
								labelTextOfPageIndex: anInteger)).
	top := template frameTop.
	anInteger = 1
		ifTrue: 
			[commands add: self titleCommand.
			top := top + self titleHeight].
	(self entriesOfPage: anInteger) do: 
			[:each |
			commands
				addAll: (self commandsOf: each top: top context: aDeferredContext).
			top := top + style contentsLineHeight].
	^commands asArray
]

{ #category : 'commands' }
GtPdfwTableOfContents >> commandsOf: anEntry top: aTop context: aDeferredContext [
	"WRITER.md §W8.7: the title indented per level and cut to fit, the page label right-aligned at least 12 after it, the whole line a link"
	| entryStyle label labelWidth indent height baseline |
	entryStyle := style contentsStyle.
	label := aDeferredContext labelTextOfPageIndex: (aDeferredContext
						destinationPageIndexOf: anEntry destinationName).
	labelWidth := entryStyle widthOfString: label.
	indent := style contentsLevelIndent
				* ((anEntry level min: style contentsMaximumLevels) - 1).
	height := style contentsLineHeight.
	baseline := template pageSize height
				- (entryStyle baselineAt: aTop height: height).
	^
	{entryStyle
		textCommand: (entryStyle cut: anEntry title
				toWidth: template frameWidth - indent - style contentsLabelGap - labelWidth)
		at: (template frameLeft + indent) @ baseline
		origin: GtPdfwNoOrigin new.
	entryStyle
		textCommand: label
		at: (template frameRight - labelWidth) @ baseline
		origin: GtPdfwNoOrigin new.
	GtPdfwLinkCommand
		rectangle: (template frameLeft @ (template pageSize height - aTop - height)
				extent: template frameWidth @ height)
		target: (GtPdfwDestinationTarget name: anEntry destinationName)}
]

{ #category : 'accessing' }
GtPdfwTableOfContents >> description [
	^'table of contents of ' , entries size printString , ' chapters'
]

{ #category : 'accessing' }
GtPdfwTableOfContents >> entries [
	^entries
]

{ #category : 'accessing' }
GtPdfwTableOfContents >> entriesOfPage: aPageIndex [
	| first last |
	first := aPageIndex = 1
				ifTrue: [1]
				ifFalse: 
					[self entriesOnFirstPage + ((aPageIndex - 2) * self entriesPerPage) + 1].
	last := aPageIndex = 1
				ifTrue: [self entriesOnFirstPage]
				ifFalse: [first + self entriesPerPage - 1].
	^entries copyFrom: (first min: entries size + 1)
		to: (last min: entries size)
]

{ #category : 'accessing' }
GtPdfwTableOfContents >> entriesOnFirstPage [
	"WRITER.md §W8.7: e1 = ⌊(H - 40) / 14⌋"
	^((template frameHeight - self titleHeight) / style contentsLineHeight)
		floor
]

{ #category : 'accessing' }
GtPdfwTableOfContents >> entriesPerPage [
	"WRITER.md §W8.7: e = ⌊H / 14⌋"
	^(template frameHeight / style contentsLineHeight) floor
]

{ #category : 'views' }
GtPdfwTableOfContents >> gtEntriesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Entries';
		question: 'Which chapters does the table of contents list, at which levels and with which destinations?';
		priority: 10;
		items: [entries];
		column: 'Level'
			text: [:each | each level]
			width: 50;
		column: 'Title' text: [:each | each title];
		column: 'Destination'
			text: [:each | GtPdfwDescriptionText quoted: each destinationName]
			width: 160
]

{ #category : 'accessing' }
GtPdfwTableOfContents >> pageCount [
	"WRITER.md §W8.7: pages = 1 + ⌈max(0, n - e1) / e⌉, computed before chapter 1 is laid out"
	^1
		+ ((0 max: entries size - self entriesOnFirstPage) / self entriesPerPage)
				ceiling
]

{ #category : 'initialization' }
GtPdfwTableOfContents >> setEntries: anArray style: aStyle template: aPageTemplate [
	entries := anArray.
	style := aStyle.
	template := aPageTemplate
]

{ #category : 'commands' }
GtPdfwTableOfContents >> titleCommand [
	| titleStyle |
	titleStyle := style contentsTitleStyle.
	^titleStyle
		textCommand: style contentsTitle
		at: template frameLeft
				@ (template pageSize height - (titleStyle baselineAt: template frameTop
								height: style contentsTitleLineHeight))
		origin: GtPdfwNoOrigin new
]

{ #category : 'accessing' }
GtPdfwTableOfContents >> titleHeight [
	^style contentsTitleLineHeight + style contentsTitleSpaceAfter
]
