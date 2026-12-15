"
I build, in memory, the Lepiter database the Lepiter export examples use: every mapping case, nesting, links and a table of contents, with fixed uids.
"
Class {
	#name : 'GtPdfwLepiterFixtures',
	#superclass : 'Object',
	#instVars : [
		'database'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'building' }
GtPdfwLepiterFixtures >> add: aSnippet number: anInteger to: aPageOrSnippet [
	"Snippet uids are the base 64 of 16 bytes ending with the snippet's number"
	| bytes |
	bytes := ByteArray new: 16.
	bytes
		at: 1 put: 16r67;
		at: 15 put: anInteger // 256;
		at: 16 put: anInteger \\ 256.
	aSnippet uid: (LeUID new uidString: bytes base64Encoded).
	aPageOrSnippet addSnippet: aSnippet.
	^aSnippet
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addAnnotationsTo: aDatabase [
	"WRITER.md §W11.4: every annotation kind with and without label and expanded"
	| page |
	page := self page: 'Annotations' number: 5 in: aDatabase.
	self
		text: '{{gtClass:GtPdfwLepiterFixtures}} {{gtClass:GtPdfwLepiterFixtures|label=#name}} {{gtClass:GtPdfwLepiterFixtures|label=Fixtures}} {{gtClass:GtPdfwNoSuchClass}}'
		number: 501
		to: page.
	self
		text: '{{gtClass:GtPdfwExamplesSlideshow|expanded}}'
		number: 502
		to: page.
	self
		text: '{{gtMethod:GtPdfwLepiterFixtures>>database}} {{gtMethod:GtPdfwLepiterFixtures>>database|label=#selector}} {{gtMethod:GtPdfwLepiterFixtures>>noSuchMethod}}'
		number: 503
		to: page.
	self
		text: '{{gtMethod:GtPdfwExamplesSlideshow>>firstSlide:|expanded}}'
		number: 504
		to: page.
	self
		text: '{{gtExample:GtPdfwFigureExamples>>fixtureLabelValue}} {{gtExample:GtPdfwFigureExamples>>fixtureLabelValue|label=#printString}} {{gtExample:GtPdfwFigureExamples>>noSuchExample}}'
		number: 505
		to: page.
	self
		text: 'A preview after this paragraph: {{gtExample:GtPdfwFigureExamples>>redElement|previewExpanded|previewHeight=100|previewShow=#gtLiveFor:}}'
		number: 506
		to: page.
	self
		text: '{{gtPackage:GtPdfw-Lepiter}} {{gtPragma:gtExample}} {{gtSymbol:fixture}} {{gtTodo:label=Later}}'
		number: 507
		to: page.
	self text: '{{gtChanges:fixture.ombu}} {{gtClass:}}' number: 508 to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addCodeBlocksTo: aDatabase [
	"WRITER.md §W11.4: each language case of a code block"
	| page |
	page := self page: 'Code blocks' number: 4 in: aDatabase.
	#('pharo' '3 + 4' 'smalltalk' 'self printString' 'st' '#(1 2) size' 'smalltalk-method' 'answer
	^ 42' 'python' 'print(42)' '' 'plain text' 'language=Pharo' '1 printString')
		pairsDo: 
			[:language :code |
			self
				text: '```' , language , (String with: Character cr) , code
						, (String with: Character cr) , '```'
				number: 401 + page children size
				to: page]
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addContentsTo: aDatabase [
	"The table of contents: three levels"
	| page snippet |
	page := self page: 'GtPdfw fixture' number: 1 in: aDatabase.
	snippet := self text: '[[Text nodes]]' number: 101 to: page.
	self text: '[[Tables]]' number: 102 to: snippet.
	self text: '[[Code blocks]]' number: 103 to: page.
	self text: '[[Annotations]]' number: 104 to: page.
	snippet := self text: '[[Snippets]]' number: 105 to: page.
	self text: '[[Examples]]' number: 106 to: snippet.
	self text: '[[Elements]]' number: 107 to: snippet.
	self text: '[[Pictures]]' number: 108 to: page.
	self text: '[[Nesting]]' number: 109 to: page.
	self text: '[[Links]]' number: 110 to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addElementsTo: aDatabase [
	"WRITER.md §W14.4: an element snippet with and without visible code, a slideshow, an element that fails"
	| page |
	page := self page: 'Elements' number: 8 in: aDatabase.
	self
		add: (self
				elementSnippet: 'BlElement new background: Color red; size: 200 @ 100'
				codeVisible: true)
		number: 801
		to: page.
	self
		add: (self
				elementSnippet: 'BlElement new background: Color green; size: 100 @ 50'
				codeVisible: false)
		number: 802
		to: page.
	self
		add: (self
				elementSnippet: 'GtPresenterSlideShow create: GtPdfwExamplesSlideshow new'
				codeVisible: false)
		number: 803
		to: page.
	self
		add: (self elementSnippet: 'self error: ''fixture failure'''
				codeVisible: false)
		number: 804
		to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addExamplesTo: aDatabase [
	"WRITER.md §W14.4: an example snippet in each combination of noCode, codeExpanded and previewExpanded"
	| page |
	page := self page: 'Examples' number: 7 in: aDatabase.
	#(false true) do: 
			[:noCode |
			#(false true) do: 
					[:codeExpanded |
					#(false true) do: 
							[:previewExpanded |
							self
								add: (self
										exampleSnippetNoCode: noCode
										codeExpanded: codeExpanded
										previewExpanded: previewExpanded)
								number: 701 + page children size
								to: page]]].
	self
		add: ((LeExampleSnippet new)
				exampleBehaviorName: 'GtPdfwFigureExamples';
				exampleSelector: #noSuchExample;
				noCode: true;
				yourself)
		number: 709
		to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addLinksTo: aDatabase [
	"WRITER.md §W14.4: links to pages of the export, to a page outside the export and to missing pages"
	| page |
	page := self page: 'Links' number: 11 in: aDatabase.
	self
		text: '[[Text nodes]], {{gtPage:Tables|label=the tables}} and [[No such page]].'
		number: 1101
		to: page.
	self
		text: '{{gtPage:gt4pdf Specification|db=5l8kcg0r1wa4thubp8npuijsx}} and {{gtPage:Anything|db=zzzzzzzzzzzzzzzzzzzzzzzzz}}.'
		number: 1102
		to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addNestingTo: aDatabase [
	"WRITER.md §W14.4: snippets nested five and six deep"
	| page parent |
	page := self page: 'Nesting' number: 10 in: aDatabase.
	parent := page.
	0 to: 6
		do: 
			[:depth |
			parent := self
						text: 'Depth ' , depth printString
						number: 1001 + depth
						to: parent]
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addPicturesTo: aDatabase [
	"WRITER.md §W14.4: a PNG file, with and without caption, a missing file, another format and a URL that is not a file"
	| page |
	page := self page: 'Pictures' number: 9 in: aDatabase.
	self
		add: (LePictureSnippet new urlString: (self urlOf: self pictureFile))
		number: 901
		to: page.
	self
		add: ((LePictureSnippet new)
				urlString: (self urlOf: self pictureFile);
				caption: 'A blue picture';
				yourself)
		number: 902
		to: page.
	self
		add: (LePictureSnippet new urlString: (self urlOf: self missingPictureFile))
		number: 903
		to: page.
	self
		add: (LePictureSnippet new
				urlString: (self urlOf: self unsupportedPictureFile))
		number: 904
		to: page.
	self
		add: (LePictureSnippet new
				urlString: 'https://gtoolkit.com/assets/pictures/fixture.png')
		number: 905
		to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addSnippetsTo: aDatabase [
	"WRITER.md §W14.4: the snippet kinds plain GT builds without network"
	| page |
	page := self page: 'Snippets' number: 6 in: aDatabase.
	self
		add: (LePharoSnippet code: 'self printString , 42 printString')
		number: 601
		to: page.
	self
		add: (LeShellScriptSnippet new code: 'echo fixture')
		number: 602
		to: page.
	self
		add: (LePythonSnippet new code: 'print(42)')
		number: 603
		to: page.
	self
		add: (LeJavaScriptSnippet new code: 'console.log(42)')
		number: 604
		to: page.
	self
		add: (LePharoLinkSnippet new code: '42 printString')
		number: 605
		to: page.
	self
		add: (LeUnknownSnippet new jsonString: '{}')
		number: 606
		to: page.
	self
		add: LeWordSnippet new
		number: 607
		to: page.
	self
		add: (LeChangesSnippet new fileName: 'fixture.ombu')
		number: 608
		to: page.
	self
		add: (LeYoutubeReferenceSnippet new
				youtubeUrl: 'https://www.youtube.com/watch?v=fixture')
		number: 609
		to: page.
	self
		add: (LeCommentSnippet string: 'A comment, *in italic*.')
		number: 610
		to: page.
	self
		add: (LeBlockQuoteSnippet string: 'A quote, **in bold**.')
		number: 611
		to: page.
	self
		add: LeWardleyMapSnippet new
		number: 612
		to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addTablesTo: aDatabase [
	"WRITER.md §W14.4: a table, with bold text and code in its cells"
	| page |
	page := self page: 'Tables' number: 3 in: aDatabase.
	self
		text: '| Name | Value |
| --- | --- |
| a | **7** |
| b | `x` |'
		number: 301
		to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addTextNodesTo: aDatabase [
	"WRITER.md §W14.4: text with every node kind: inline styles, links, a header, lists, quotes, a picture and paragraphs"
	| page |
	page := self page: 'Text nodes' number: 2 in: aDatabase.
	self
		text: 'Plain, **bold**, *italic*, **bold and *both***, `code`, [a label](https://gtoolkit.com/), <https://lepiter.io/> and [[Tables]].'
		number: 201
		to: page.
	self
		text: '# A header
A paragraph after the header.
Its second line.'
		number: 202
		to: page.
	self
		text: '- one
- two

3. three
4. four

> a quoted line
> another quoted line'
		number: 203
		to: page.
	self
		text: 'A picture after this paragraph: ![The picture]('
				, (self urlOf: self pictureFile) , ')'
		number: 204
		to: page.
	self
		text: 'First paragraph.

Second paragraph, with #tag and {{gtTodo}}.'
		number: 205
		to: page
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> addUnlistedTo: aDatabase [
	"Pages that the table of contents does not reach come last, by title"
	self
		text: 'Not in the table of contents.'
		number: 1301
		to: (self page: 'Zeta unlisted' number: 13 in: aDatabase).
	self
		text: 'Not in the table of contents either.'
		number: 1201
		to: (self page: 'Alpha unlisted' number: 12 in: aDatabase)
]

{ #category : 'accessing' }
GtPdfwLepiterFixtures >> database [
	^database
]

{ #category : 'files' }
GtPdfwLepiterFixtures >> directory [
	^FileLocator temp / 'gtpdfw' / 'fixtures'
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> elementSnippet: aString codeVisible: aBoolean [
	^(LeElementSnippet code: aString)
		codeVisible: aBoolean;
		elementHeight: 100;
		yourself
]

{ #category : 'pages' }
GtPdfwLepiterFixtures >> exampleSnippetNoCode: noCode codeExpanded: codeExpanded previewExpanded: previewExpanded [
	^(LeExampleSnippet new)
		exampleBehaviorName: 'GtPdfwFigureExamples';
		exampleSelector: #redElement;
		noCode: noCode;
		codeExpanded: codeExpanded;
		previewExpanded: previewExpanded;
		previewShowSelector: #gtLiveFor:;
		previewHeight: 100;
		yourself
]

{ #category : 'initialization' }
GtPdfwLepiterFixtures >> initialize [
	super initialize.
	database := self newDatabase
]

{ #category : 'files' }
GtPdfwLepiterFixtures >> missingPictureFile [
	^self directory / 'missing.png'
]

{ #category : 'building' }
GtPdfwLepiterFixtures >> newDatabase [
	"WRITER.md §W14.4: in memory, with fixed uids so that every export of it is the same"
	| newDatabase |
	newDatabase := LeDatabase new.
	newDatabase monitor: ((LeVolatileMonitor new)
				databaseName: 'GtPdfw fixtures';
				yourself).
	self writeFiles.
	self
		addContentsTo: newDatabase;
		addTextNodesTo: newDatabase;
		addTablesTo: newDatabase;
		addCodeBlocksTo: newDatabase;
		addAnnotationsTo: newDatabase;
		addSnippetsTo: newDatabase;
		addExamplesTo: newDatabase;
		addElementsTo: newDatabase;
		addPicturesTo: newDatabase;
		addNestingTo: newDatabase;
		addLinksTo: newDatabase;
		addUnlistedTo: newDatabase.
	newDatabase
		tableOfContentsPageID: (newDatabase pageNamed: 'GtPdfw fixture') uid.
	^newDatabase
]

{ #category : 'building' }
GtPdfwLepiterFixtures >> page: aTitle number: anInteger in: aDatabase [
	| page |
	page := LePage named: aTitle.
	page
		basicUid: (UUID fromString: '67747064-6677-0000-0000-'
						, (anInteger printPaddedWith: $0 to: 12)).
	aDatabase addPage: page.
	^page
]

{ #category : 'accessing' }
GtPdfwLepiterFixtures >> pageTitled: aString [
	^database pageNamed: aString
]

{ #category : 'files' }
GtPdfwLepiterFixtures >> pictureFile [
	^self directory / 'picture.png'
]

{ #category : 'building' }
GtPdfwLepiterFixtures >> text: aString number: anInteger to: aPageOrSnippet [
	^self
		add: (LeTextSnippet string: aString)
		number: anInteger
		to: aPageOrSnippet
]

{ #category : 'files' }
GtPdfwLepiterFixtures >> unsupportedPictureFile [
	^self directory / 'picture.gif'
]

{ #category : 'files' }
GtPdfwLepiterFixtures >> urlOf: aFileReference [
	^aFileReference asFileReference asUrl asString
]

{ #category : 'files' }
GtPdfwLepiterFixtures >> writeFiles [
	"WRITER.md §W14.4: a PNG (8 × 4 pixels, blue) written under FileLocator temp / 'gtpdfw'"
	| form |
	self directory ensureCreateDirectory.
	form := Form extent: 8 @ 4 depth: 32.
	form fillColor: Color blue.
	self pictureFile ensureDelete.
	self pictureFile
		binaryWriteStreamDo: [:aStream | PNGReadWriter putForm: form onStream: aStream].
	self unsupportedPictureFile ensureDelete.
	self unsupportedPictureFile
		binaryWriteStreamDo: [:aStream | aStream nextPutAll: 'GIF89a' asByteArray].
	self missingPictureFile ensureDelete
]
