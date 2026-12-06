"
I visit one Lepiter snippet with Lepiter's visitor and answer its blocks.
"
Class {
	#name : 'GtPdfwLepiterSnippetVisitor',
	#superclass : 'Object',
	#traits : 'TLeModelVisitor',
	#classTraits : 'TLeModelVisitor classTrait',
	#instVars : [
		'build',
		'blocks'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterSnippetVisitor class >> build: aLepiterBuild [
	^self new setBuild: aLepiterBuild
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> addMissingExample: aName [
	"WRITER.md §W11.4: an example that does not exist is a failed figure and missing code"
	blocks
		addAll: (build placeholderBlocks: 'Figure failed: the example ' , aName
						, ' does not exist').
	build addProblem: (GtPdfwMissingCode subject: aName
				originSummary: build currentSummary)
]

{ #category : 'building' }
GtPdfwLepiterSnippetVisitor >> addPlainCode: aString [
	blocks
		add: (GtPdfwCodeBlock lines: (build highlighter plainLines: aString))
]

{ #category : 'building' }
GtPdfwLepiterSnippetVisitor >> addUnsupported: aString [
	"WRITER.md §W11.4: a placeholder and the problem GtPdfwUnsupportedSnippet"
	blocks addAll: (build placeholderBlocks: aString).
	build
		addProblem: (GtPdfwUnsupportedSnippet subject: build snippet class name
				originSummary: build currentSummary)
]

{ #category : 'building' }
GtPdfwLepiterSnippetVisitor >> blocksOf: aLeSnippet [
	"WRITER.md §W11.4: the snippet's own blocks; its children are visited by the build"
	aLeSnippet acceptVisitor: self.
	^blocks asArray
]

{ #category : 'initialization' }
GtPdfwLepiterSnippetVisitor >> setBuild: aLepiterBuild [
	build := aLepiterBuild.
	blocks := OrderedCollection new
]

{ #category : 'building' }
GtPdfwLepiterSnippetVisitor >> style [
	^build style
]

{ #category : 'building' }
GtPdfwLepiterSnippetVisitor >> textBlocksOf: aLeSnippet paragraphStyle: anInlineStyle [
	^(GtPdfwLepiterTextVisitor build: build paragraphStyle: anInlineStyle)
		blocksOfText: aLeSnippet ast
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitBlockQuoteSnippet: aLeSnippet [
	blocks add: (GtPdfwQuoteBlock
				blocks: (self textBlocksOf: aLeSnippet paragraphStyle: self style quoteStyle))
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitChangesSnippet: aLeChangesSnippet [
	blocks
		addAll: (build placeholderBlocks: 'Changes: '
						, (aLeChangesSnippet fileName ifNil: ['']) asString)
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitElementSnippet: aLeElementSnippet [
	"WRITER.md §W11.4: its code when visible, then a figure of its element (one per slide of a slideshow)"
	aLeElementSnippet codeVisible
		ifTrue: [self addPlainCode: aLeElementSnippet code].
	blocks
		addAll: (build figureBlocksOf: (GtPdfwLepiterElementRequest
						build: build
						snippet: aLeElementSnippet
						kindName: 'element'
						height: aLeElementSnippet elementHeight))
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitExampleSnippet: aLeExampleSnippet [
	"WRITER.md §W11.4: the code when noCode is false and codeExpanded is true; a figure of the preview when previewExpanded or noCode is true; code first"
	| definition name method |
	definition := aLeExampleSnippet referencedExample.
	name := aLeExampleSnippet exampleBehaviorName asString , '>>'
				, aLeExampleSnippet exampleSelector asString.
	(definition isNil or: [definition compiledMethod isNil])
		ifTrue: [^self addMissingExample: name].
	method := definition compiledMethod.
	(aLeExampleSnippet noCode not and: [aLeExampleSnippet codeExpanded])
		ifTrue: 
			[blocks
				add: (GtPdfwCodeBlock lines: (build highlighter methodLines: method))].
	(aLeExampleSnippet previewExpanded or: [aLeExampleSnippet noCode])
		ifTrue: 
			[blocks
				addAll: (build figureBlocksOf: (GtPdfwLepiterPreviewRequest
								build: build
								method: method
								name: name
								settingsOf: aLeExampleSnippet
								location: ''
								kindName: 'example'))]
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitGemStoneSnippet: aLeSnippet [
	self addPlainCode: aLeSnippet contentAsString
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitGitHubIssueSnippet: aLeSnippet [
	"Not in TLeModelVisitor; the last row of the mapping"
	self visitSnippet: aLeSnippet
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitGitHubSnippet: aLeSnippet [
	"Not in TLeModelVisitor; the last row of the mapping"
	self visitSnippet: aLeSnippet
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitGitHubTagSnippet: aLeSnippet [
	"Not in TLeModelVisitor; the last row of the mapping"
	self visitSnippet: aLeSnippet
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitJavaScriptSnippet: aLeSnippet [
	self addPlainCode: aLeSnippet contentAsString
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitPharoLinkSnippet: aLeSnippet [
	self addPlainCode: aLeSnippet contentAsString
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitPharoSnippet: aLePharoSnippet [
	blocks add: (GtPdfwCodeBlock
				lines: (build highlighter snippetLines: aLePharoSnippet code))
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitPictureSnippet: aLePictureSnippet [
	"WRITER.md §W11.4: captioned with its caption when it has one"
	blocks addAll: (build pictureBlocksOfUrl: aLePictureSnippet urlString
				caption: (aLePictureSnippet hasCaption
						ifTrue: [aLePictureSnippet caption]
						ifFalse: ['']))
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitPythonSnippet: aLeSnippet [
	self addPlainCode: aLeSnippet contentAsString
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitSnippet: aLeSnippet [
	self addUnsupported: 'Not exported: ' , aLeSnippet class name
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitTextSnippet: aLeTextSnippet [
	blocks addAll: (self textBlocksOf: aLeTextSnippet
				paragraphStyle: self style bodyStyle)
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitTextualSnippet: aLeSnippet [
	"Shell scripts and other textual snippets"
	self addPlainCode: aLeSnippet contentAsString
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitUnknownSnippet: aLeSnippet [
	self addUnsupported: 'Not exported: unknown snippet'
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitWardleyMapSnippet: aLeWardleyMapSnippet [
	blocks
		addAll: (build figureBlocksOf: (GtPdfwLepiterWardleyRequest
						build: build
						snippet: aLeWardleyMapSnippet
						kindName: 'Wardley map'
						height: aLeWardleyMapSnippet height))
]

{ #category : 'visiting' }
GtPdfwLepiterSnippetVisitor >> visitYoutubeReferenceSnippet: aLeYoutubeReferenceSnippet [
	"WRITER.md §W11.4: a placeholder Video: and a link run to its URL"
	| url |
	url := aLeYoutubeReferenceSnippet youtubeUrl asString.
	blocks
		add: (GtPdfwPlaceholderBlock runs: 
					{GtPdfwTextRun string: 'Video: ' style: self style placeholderStyle.
					GtPdfwLinkRun runs: 
							{GtPdfwTextRun string: url
								style: (self style linkOf: self style placeholderStyle)}
						target: (GtPdfwUriTarget uri: url)})
]
