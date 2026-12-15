"
I am the context of building one chapter, or one snippet of it: the chapter source, the page and the snippet.
"
Class {
	#name : 'GtPdfwLepiterBuild',
	#superclass : 'Object',
	#instVars : [
		'page',
		'snippet',
		'chapterRun'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterBuild class >> chapterRun: aLepiterChapterRun page: aLePage [
	"The page stands for the snippet until a snippet is built"
	^self chapterRun: aLepiterChapterRun page: aLePage snippet: aLePage
]

{ #category : 'instance creation' }
GtPdfwLepiterBuild class >> chapterRun: aLepiterChapterRun page: aLePage snippet: aLeSnippet [
	^self new
		setChapterRun: aLepiterChapterRun
		page: aLePage
		snippet: aLeSnippet
]

{ #category : 'building' }
GtPdfwLepiterBuild >> addProblem: aProblem [
	chapterRun addProblem: aProblem
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> appendix [
	^chapterRun appendix
]

{ #category : 'building' }
GtPdfwLepiterBuild >> blocksOfSnippet: aLeSnippet depth: anInteger [
	"WRITER.md §W11.3, §W11.4: the snippet's blocks with its origin, then its children inside an indent, at most nestingMaximumLevels levels deep"
	| build origin own children |
	build := self forSnippet: aLeSnippet.
	origin := build snippetOrigin.
	own := ((GtPdfwLepiterSnippetVisitor build: build) blocksOf: aLeSnippet)
				collect: [:each | each withOrigin: origin].
	children := self blocksOfSnippets: aLeSnippet children depth: anInteger + 1.
	children isEmpty ifTrue: [^own].
	^anInteger < self style nestingMaximumLevels
		ifTrue: [own , {(GtPdfwIndentBlock blocks: children) withOrigin: origin}]
		ifFalse: [own , children]
]

{ #category : 'building' }
GtPdfwLepiterBuild >> blocksOfSnippets: aCollectionOfSnippets depth: anInteger [
	| result |
	result := OrderedCollection new.
	aCollectionOfSnippets
		do: [:each | result addAll: (self blocksOfSnippet: each depth: anInteger)].
	^result asArray
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> builtFiguresOf: aFigureRequest counts: aFigureCounts [
	"WRITER.md §W11.7: an error while building gives a failed figure"
	| captioned milliseconds |
	self export figureLog logFigureOf: snippet uidString
		example: aFigureRequest exampleName.
	milliseconds := Time millisecondsToRun: 
					[captioned := [aFigureRequest captionedFigures asArray] on: Error
								do: [:anError | {(GtPdfwFailedFigure reason: anError description) -> ''}]].
	aFigureCounts addMilliseconds: milliseconds.
	captioned do: [:each | aFigureCounts addFigure: each key].
	^captioned
]

{ #category : 'building' }
GtPdfwLepiterBuild >> captionRunsOf: aString [
	^aString isEmpty
		ifTrue: [#()]
		ifFalse: [{GtPdfwTextRun string: aString style: self style captionStyle}]
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> captionedFiguresOf: aFigureRequest counts: aFigureCounts [
	"WRITER.md §W11.7: the figures and their captions from the cache, or built and stored; failed and timed-out figures are not cached"
	| cache key |
	cache := aFigureRequest figureCacheIn: self export.
	key := aFigureRequest cacheKey.
	^cache
		captionedFiguresAt: key
		ifPresent: 
			[:found |
			aFigureCounts addCached: (found collect: [:each | each key]).
			found]
		ifAbsent: 
			[| built |
			built := self builtFiguresOf: aFigureRequest counts: aFigureCounts.
			(built allSatisfy: [:each | each key isCacheable])
				ifTrue: [cache store: built at: key].
			built]
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> currentSummary [
	^self snippetOrigin summary
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> export [
	^chapterRun export
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> exportedFigureBlocksOf: aFigureRequest counts: aFigureCounts [
	"WRITER.md §W11.7: the problems of a figure, cached or built, are about its snippet, and the commands of a vector figure get the snippet's origin"
	| origin |
	origin := self snippetOrigin.
	^(self captionedFiguresOf: aFigureRequest counts: aFigureCounts)
		flatCollect: 
			[:each |
			each key problems do: 
					[:problem |
					self addProblem: (problem withFigureSubject: snippet uidString
								originSummary: origin summary)].
			(each key withCommandOrigin: origin)
				blocksWithCaption: (self captionRunsOf: each value)
				style: self style]
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> failedLabel: aLabelArgumentNode reason: aString [
	"WRITER.md §W11.4: the raw label, and the failure as a problem"
	self addProblem: (GtPdfwFigureFailed
				subject: snippet uidString
				reason: aString
				originSummary: self currentSummary).
	^aLabelArgumentNode stringValue
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> figureBlocksOf: aFigureRequest [
	"WRITER.md §W11.1, §W11.7: skipped, not exported, cached or built"
	| counts |
	counts := self statistics countsOfKind: aFigureRequest kindName.
	(aFigureRequest isSkippedIn: self export)
		ifTrue: 
			[counts addSkipped.
			^self placeholderBlocks: 'Figure skipped'].
	^self export figures
		ifExporting: [self exportedFigureBlocksOf: aFigureRequest counts: counts]
		ifNot: 
			[counts addSkipped.
			self placeholderBlocks: 'Figure not exported']
]

{ #category : 'building' }
GtPdfwLepiterBuild >> forSnippet: aLeSnippet [
	^GtPdfwLepiterBuild
		chapterRun: chapterRun
		page: page
		snippet: aLeSnippet
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> highlighter [
	^GtPdfwLepiterHighlighter style: self style
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> labelOfExample: aCompiledMethod name: aString label: aLabelArgumentNode [
	"WRITER.md §W11.4: labelFor: of the example's value; the raw label when it fails, is skipped or figures are not exported"
	^self export figures ifExporting: 
			[(self export skippedExamples includes: aString)
				ifTrue: [aLabelArgumentNode stringValue]
				ifFalse: 
					[self
						labelOfRunningExample: aCompiledMethod
						name: aString
						label: aLabelArgumentNode]]
		ifNot: [aLabelArgumentNode stringValue]
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> labelOfRunningExample: aCompiledMethod name: aString label: aLabelArgumentNode [
	"WRITER.md §W11.1: logged like a figure, so that the figure log names the example when the image dies while it runs"
	self export figureLog logFigureOf: snippet uidString example: aString.
	^
	[| result |
	result := aCompiledMethod gtExample run.
	result isSuccess
		ifTrue: [aLabelArgumentNode labelFor: result returnValue]
		ifFalse: 
			[self failedLabel: aLabelArgumentNode
				reason: 'the example ' , aString , ' failed']]
			on: Error
			do: [:anError | self failedLabel: aLabelArgumentNode reason: anError description]
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> linkResolver [
	^chapterRun linkResolver
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> page [
	^page
]

{ #category : 'figures' }
GtPdfwLepiterBuild >> pictureBlocksOfUrl: aUrlString caption: aCaption [
	"WRITER.md §W11.7: the attachment as LeExportPictureResourceBuilder finds it; a URL that is not a file is a placeholder with a link"
	| utility |
	utility := (LeUrlStringUtilityBuilder new)
				database: page database;
				urlString: aUrlString;
				build;
				urlStringUtility.
	^utility isFile
		ifTrue: 
			[self figureBlocksOf: (GtPdfwLepiterPictureRequest
						build: self
						file: utility asFileReference
						caption: aCaption)]
		ifFalse: 
			[
			{GtPdfwPlaceholderBlock runs: 
					{GtPdfwTextRun string: 'Picture: ' style: self style placeholderStyle.
					GtPdfwLinkRun runs: 
							{GtPdfwTextRun string: aUrlString
								style: (self style linkOf: self style placeholderStyle)}
						target: (GtPdfwUriTarget uri: aUrlString)}}]
]

{ #category : 'building' }
GtPdfwLepiterBuild >> placeholderBlocks: aString [
	^
	{GtPdfwPlaceholderBlock
		runs: {GtPdfwTextRun string: aString style: self style placeholderStyle}}
]

{ #category : 'initialization' }
GtPdfwLepiterBuild >> setChapterRun: aLepiterChapterRun page: aLePage snippet: aLeSnippet [
	chapterRun := aLepiterChapterRun.
	page := aLePage.
	snippet := aLeSnippet
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> snippet [
	^snippet
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> snippetOrigin [
	^GtPdfwLepiterSnippetOrigin snippet: snippet page: page
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> statistics [
	^chapterRun statistics
]

{ #category : 'accessing' }
GtPdfwLepiterBuild >> style [
	^chapterRun export style
]
