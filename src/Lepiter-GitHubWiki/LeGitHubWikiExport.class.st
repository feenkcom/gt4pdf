"
I export Lepiter databases to the folder of a GitHub wiki clone: one Markdown page per Lepiter page, the images of its examples and elements, a sidebar with the tables of contents and a footer. The start page of my first database becomes the home page. I replace the home page, the sidebar, the footer, the folders of my databases and the images folder, and keep every other file of the clone, such as its .git folder.
"
Class {
	#name : 'LeGitHubWikiExport',
	#superclass : 'Object',
	#instVars : [
		'databases',
		'directory',
		'codeRepositories',
		'pages',
		'context',
		'viewStrategy',
		'viewLimits',
		'exportedViews',
		'cellFiles'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiExport class >> databases: aCollection directory: aFileReference codeRepositories: aRepositoryCollection [
	"The start page of the first database becomes the home page of the wiki"
	^self new
		setDatabases: aCollection
		directory: aFileReference
		codeRepositories: aRepositoryCollection
]

{ #category : 'naming' }
LeGitHubWikiExport class >> escapedLabel: aString [
	"A label stays on one line, and its brackets, backslashes and emphasis marks are text"
	^String streamContents: 
			[:aStream |
			aString do: 
					[:each |
					('\[]*_<' includes: each) ifTrue: [aStream nextPut: $\].
					aStream
						nextPut: (each isSeparator ifTrue: [Character space] ifFalse: [each])]]
]

{ #category : 'naming' }
LeGitHubWikiExport class >> escapedText: aString followedBy: aSuffix [
	"GitHub reads a < before a letter, /, ! or ? as the start of an HTML tag; any other < is text. Lepiter can end a text node at the <, so the text after it decides"
	| text |
	text := aString , aSuffix.
	^String streamContents: 
			[:aStream |
			aString doWithIndex: 
					[:each :index |
					(each = $<
						and: [index < text size and: [self startsTag: (text at: index + 1)]])
							ifTrue: [aStream nextPutAll: '&lt;']
							ifFalse: [aStream nextPut: each]]]
]

{ #category : 'accessing' }
LeGitHubWikiExport class >> homePageName [
	^'Home'
]

{ #category : 'accessing' }
LeGitHubWikiExport class >> imagesFolderName [
	^'images'
]

{ #category : 'accessing' }
LeGitHubWikiExport class >> reservedFileNames [
	"The files of a GitHub wiki that are not pages of a database"
	^#('Home.md' '_Sidebar.md' '_Footer.md')
]

{ #category : 'naming' }
LeGitHubWikiExport class >> startsTag: aCharacter [
	^aCharacter isLetter or: ['/!?' includes: aCharacter]
]

{ #category : 'naming' }
LeGitHubWikiExport class >> string: aString precedesOrEquals: anotherString [
	"By code point, so that the order does not depend on the string comparison of the image"
	1 to: (aString size min: anotherString size)
		do: 
			[:index |
			| code otherCode |
			code := (aString at: index) asInteger.
			otherCode := (anotherString at: index) asInteger.
			code = otherCode ifFalse: [^code < otherCode]].
	^aString size <= anotherString size
]

{ #category : 'naming' }
LeGitHubWikiExport class >> wikiNameOf: aString [
	"Letters and digits are kept, every other run of characters becomes one hyphen: GitHub forbids some characters in page names and shows hyphens as spaces"
	| wikiName |
	wikiName := String streamContents: 
					[:aStream |
					| separated |
					separated := false.
					aString do: 
							[:each |
							each isAlphaNumeric
								ifTrue: 
									[separated ifTrue: [aStream nextPut: $-].
									aStream nextPut: each.
									separated := false]
								ifFalse: [separated := aStream position > 0]]].
	^wikiName ifEmpty: ['Page']
]

{ #category : 'exporting' }
LeGitHubWikiExport >> assembleResources [
	(LeExportResourcesAssembler new)
		resources: context resources;
		assemble
]

{ #category : 'links' }
LeGitHubWikiExport >> codeOf: aString [
	^'`' , (aString copyReplaceAll: '`' with: '''') , '`'
]

{ #category : 'accessing' }
LeGitHubWikiExport >> codeRepositories [
	^codeRepositories
]

{ #category : 'exporting' }
LeGitHubWikiExport >> collectResources [
	pages
		do: [:each | each lepiterPage acceptVisitor: (LeExportVisitor new context: context)]
]

{ #category : 'accessing' }
LeGitHubWikiExport >> context [
	^context
]

{ #category : 'exporting' }
LeGitHubWikiExport >> deleteGeneratedFiles [
	self class reservedFileNames do: [:each | (directory / each) ensureDelete].
	self generatedFolderNames do: [:each | (directory / each) ensureDeleteAll]
]

{ #category : 'accessing' }
LeGitHubWikiExport >> directory [
	^directory
]

{ #category : 'exporting' }
LeGitHubWikiExport >> export [
	"The first writing requires the resources the pages show, the assembler renders only those, and the second writing knows which ones failed"
	self
		preparePages;
		collectResources;
		writePages;
		assembleResources;
		writePages;
		save
]

{ #category : 'configuration' }
LeGitHubWikiExport >> exportViewsAsDeclared [
	"The preview of an example is written as Markdown when its view declares it, or when it is a list, table, tree or text whose items are text; the other previews stay pictures"
	viewStrategy := GtPhlowExportAsDeclared new
]

{ #category : 'previews' }
LeGitHubWikiExport >> exportedViewOf: anExampleResource [
	"Pages are written twice: both writings show the same exported view"
	^exportedViews at: anExampleResource
		ifAbsentPut: 
			[(GtPhlowExportedViewBuilder strategy: viewStrategy limits: viewLimits)
				exportedViewOf: (self previewViewOf: anExampleResource)]
]

{ #category : 'previews' }
LeGitHubWikiExport >> fileOfCell: aPictureCell [
	^cellFiles at: aPictureCell ifAbsentPut: [self renderCell: aPictureCell]
]

{ #category : 'private' }
LeGitHubWikiExport >> folderNameOf: aDatabase [
	^self class wikiNameOf: aDatabase databaseName
]

{ #category : 'navigation' }
LeGitHubWikiExport >> footer [
	^'These pages are generated from the Lepiter databases '
		, (', ' join: (databases collect: [:each | each databaseName]))
			, ' of Glamorous Toolkit: a change made here is lost when the wiki is generated again.'
]

{ #category : 'accessing' }
LeGitHubWikiExport >> generatedFiles [
	"The files of the last export, as they are on disk"
	^(self class reservedFileNames collect: [:each | directory / each])
		, (pages collect: [:each | directory / each relativePath])
			, ((self images select: [:each | each isRendered])
					collect: [:each | directory / each relativePath])
			select: [:each | each exists]
]

{ #category : 'accessing' }
LeGitHubWikiExport >> generatedFolderNames [
	^(databases collect: [:each | self folderNameOf: each])
		copyWith: self class imagesFolderName
]

{ #category : 'views' }
LeGitHubWikiExport >> gtFilesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Files';
		question: 'Which files of the wiki directory did the last export write?';
		priority: 50;
		items: [self generatedFiles];
		column: 'File' text: [:each | (each relativeTo: directory) pathString];
		column: 'Size'
			text: [:each | each size]
			width: 80
]

{ #category : 'views' }
LeGitHubWikiExport >> gtPagesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Pages';
		question: 'Which wiki page does each Lepiter page become?';
		priority: 20;
		items: [pages];
		column: 'Wiki file' text: [:each | each relativePath];
		column: 'Lepiter title' text: [:each | each title];
		column: 'Images'
			text: [:each | each images size]
			width: 60;
		column: 'Problems'
			text: 
				[:each |
				each problems isEmpty
					ifTrue: ['']
					ifFalse: 
						[each problems size printString asRopedText
							foreground: BrGlamorousColors errorBackgroundColor]]
			width: 70
]

{ #category : 'views' }
LeGitHubWikiExport >> gtProblemsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Problems';
		question: 'What of the databases could not be exported as it is in Lepiter?';
		priority: 30;
		items: [self problems];
		column: 'Page'
			text: [:each | each page relativePath]
			width: 260;
		column: 'Problem' text: [:each | each description]
]

{ #category : 'views' }
LeGitHubWikiExport >> gtSidebarFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Sidebar';
		question: 'Which navigation does the wiki show beside every page?';
		priority: 40;
		text: [self sidebar asRopedText glamorousCodeFont]
]

{ #category : 'views' }
LeGitHubWikiExport >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'What does this export write to the wiki, and what could not be exported?';
		priority: 10;
		items: [self summary];
		column: 'Item'
			text: [:each | each key]
			width: 160;
		column: 'Value' text: [:each | each value first];
		send: [:each | each value last]
]

{ #category : 'private' }
LeGitHubWikiExport >> homeLepiterPage [
	"The start page of the first database, or its first page when it has no table of contents: a GitHub wiki opens on its Home page"
	^databases first tableOfContents
		ifNil: [(self lepiterPagesOf: databases first) first]
]

{ #category : 'accessing' }
LeGitHubWikiExport >> images [
	^pages flatCollect: [:each | each images]
]

{ #category : 'private' }
LeGitHubWikiExport >> lepiterPagesOf: aDatabase [
	^(aDatabase pages asArray
		asSortedCollection: [:a :b | self class string: a title precedesOrEquals: b title])
			asArray
]

{ #category : 'links' }
LeGitHubWikiExport >> linkOfClass: aClass code: aString [
	^codeRepositories
		detect: [:each | each includesClass: aClass]
		ifFound: 
			[:each |
			'[' , (self codeOf: aString) , '](' , (each urlOfClass: aClass) , ')']
		ifNone: [self codeOf: aString]
]

{ #category : 'links' }
LeGitHubWikiExport >> linkOfMethod: aMethod code: aString [
	^codeRepositories
		detect: [:each | each includesMethod: aMethod]
		ifFound: 
			[:each |
			'[' , (self codeOf: aString) , '](' , (each urlOfMethod: aMethod) , ')']
		ifNone: [self codeOf: aString]
]

{ #category : 'links' }
LeGitHubWikiExport >> linkTo: aWikiPage label: aString [
	^'[' , (self class escapedLabel: aString) , '](' , aWikiPage name , ')'
]

{ #category : 'private' }
LeGitHubWikiExport >> newContext [
	^(LeExportContext new)
		fileStore: LeExportTempDirectoryStore new;
		yourself
]

{ #category : 'links' }
LeGitHubWikiExport >> pageOf: aLePage ifFound: aBlock ifNone: anotherBlock [
	^pages
		detect: [:each | each lepiterPage == aLePage]
		ifFound: aBlock
		ifNone: anotherBlock
]

{ #category : 'links' }
LeGitHubWikiExport >> pageTitled: aString from: aWikiPage ifFound: aBlock ifNone: anotherBlock [
	"A title is looked up in the database of the page first, then in the other databases"
	^pages
		detect: [:each | each database == aWikiPage database and: [each title = aString]]
		ifFound: aBlock
		ifNone: 
			[pages
				detect: [:each | each title = aString]
				ifFound: aBlock
				ifNone: anotherBlock]
]

{ #category : 'accessing' }
LeGitHubWikiExport >> pages [
	^pages
]

{ #category : 'private' }
LeGitHubWikiExport >> prepareContext [
	"The exported views and the files of their cells belong to one export, like the resources of its context"
	context := self newContext.
	exportedViews := IdentityDictionary new.
	cellFiles := IdentityDictionary new
]

{ #category : 'exporting' }
LeGitHubWikiExport >> preparePages [
	| names home |
	self prepareContext.
	names := (self class reservedFileNames
				collect: [:each | (each copyReplaceAll: '.md' with: '') asLowercase]) asSet.
	home := self homeLepiterPage.
	pages := databases flatCollect: 
					[:database |
					(self lepiterPagesOf: database) collect: 
							[:each |
							each == home
								ifTrue: 
									[LeGitHubWikiPage
										lepiterPage: each
										database: database
										name: self class homePageName
										folderName: '']
								ifFalse: 
									[LeGitHubWikiPage
										lepiterPage: each
										database: database
										name: (self uniqueName: (self class wikiNameOf: each title) in: names)
										folderName: (self folderNameOf: database)]]]
]

{ #category : 'previews' }
LeGitHubWikiExport >> previewViewOf: anExampleResource [
	"A forward view runs the example only when a strategy reads the view, so never when previews are exported as pictures; the resources assembler renders the pictures"
	^(GtPhlowView empty forward)
		title: 'Preview';
		object: [self returnValueOf: anExampleResource example];
		view: anExampleResource previewShowSelector asSymbol
]

{ #category : 'accessing' }
LeGitHubWikiExport >> previews [
	^pages flatCollect: [:each | each previews]
]

{ #category : 'printing' }
LeGitHubWikiExport >> printOn: aStream [
	aStream
		nextPutAll: 'GitHub wiki of ';
		nextPutAll: (', ' join: (databases collect: [:each | each databaseName]));
		nextPutAll: ' (';
		print: pages size;
		nextPutAll: ' pages)'
]

{ #category : 'accessing' }
LeGitHubWikiExport >> problems [
	^pages flatCollect: [:each | each problems]
]

{ #category : 'previews' }
LeGitHubWikiExport >> renderCell: aPictureCell [
	"A cell that cannot be rendered has no file: its image is not rendered, and its page reports it"
	| file |
	file := context fileStore
				nextFileReferenceTo: 'cells/' , (cellFiles size + 1) printString , '.png'.
	file parent ensureCreateDirectory.
	
	[BlUseAsyncFeatures disableDuring: 
			[| element |
			element := aPictureCell asElement.
			element forceLayout.
			(BlExporter png)
				scaled: LepiterConstants exportFigureScaleFactor;
				background: Color white;
				element: element;
				fileName: file;
				export]]
			on: Error
			do: [:anError | file ensureDelete].
	^file
]

{ #category : 'previews' }
LeGitHubWikiExport >> returnValueOf: aGtExample [
	| example |
	example := aGtExample asExampleWithResult.
	^example ensureResult isSuccess
		ifTrue: [example returnValue]
		ifFalse: [self error: 'The example did not succeed']
]

{ #category : 'exporting' }
LeGitHubWikiExport >> save [
	"Only what an export generates is deleted, so other files of the wiki clone, such as its .git folder, stay"
	self deleteGeneratedFiles.
	pages do: 
			[:each |
			self writeFile: each relativePath contents: each markdown.
			(each images select: [:image | image isRendered])
				do: [:image | image saveIn: directory]].
	self writeFile: '_Sidebar.md' contents: self sidebar.
	self writeFile: '_Footer.md' contents: self footer
]

{ #category : 'initialization' }
LeGitHubWikiExport >> setDatabases: aCollection directory: aFileReference codeRepositories: aRepositoryCollection [
	databases := aCollection asArray.
	directory := aFileReference.
	codeRepositories := aRepositoryCollection asArray.
	pages := #().
	viewStrategy := GtPhlowExportAsPicture new.
	viewLimits := GtPhlowExportLimits new.
	self prepareContext
]

{ #category : 'navigation' }
LeGitHubWikiExport >> sidebar [
	"The table of contents of each database, or its pages when it has none"
	^String streamContents: 
			[:aStream |
			databases do: 
					[:each |
					aStream
						nextPutAll: '**';
						nextPutAll: (self class escapedLabel: each databaseName);
						nextPutAll: '**';
						lf;
						lf.
					each tableOfContentsNodes ifEmpty: 
							[self
								writePages: (self lepiterPagesOf: each)
								level: 0
								on: aStream]
						ifNotEmpty: [:nodes | self writeNodes: nodes level: 0 on: aStream]]
				separatedBy: [aStream lf]]
]

{ #category : 'views' }
LeGitHubWikiExport >> summary [
	| renderedImages dataPreviews |
	renderedImages := self images select: [:each | each isRendered].
	dataPreviews := self previews
				reject: [:each | each exportedView isPicture].
	^
	{'Databases' -> 
			{', ' join: (databases collect: [:each | each databaseName]).
			databases}.
	'Directory' -> 
			{directory fullName.
			directory}.
	'Pages' -> 
			{pages size printString.
			pages}.
	'Images' -> 
			{renderedImages size printString , ' rendered of '
				, self images size printString.
			self images}.
	'Previews' -> 
			{dataPreviews size printString , ' as data of '
				, self previews size printString.
			self previews}.
	'Problems' -> 
			{self problems size printString.
			self problems}.
	'Code repositories' -> 
			{', ' join: (codeRepositories collect: [:each | each project]).
			codeRepositories}}
]

{ #category : 'private' }
LeGitHubWikiExport >> uniqueName: aName in: aSet [
	"GitHub finds pages by name in every folder, without regard to case"
	| candidate suffix |
	candidate := aName.
	suffix := 1.
	[aSet includes: candidate asLowercase] whileTrue: 
			[suffix := suffix + 1.
			candidate := aName , '-' , suffix printString].
	aSet add: candidate asLowercase.
	^candidate
]

{ #category : 'configuration' }
LeGitHubWikiExport >> viewLimits: anExportLimits [
	"How much of a view a preview written as Markdown shows at most"
	viewLimits := anExportLimits
]

{ #category : 'private' }
LeGitHubWikiExport >> writeFile: aRelativePath contents: aString [
	| file |
	file := directory / aRelativePath.
	file parent ensureCreateDirectory.
	file ensureDelete.
	file writeStreamDo: [:aStream | aStream nextPutAll: aString]
]

{ #category : 'navigation' }
LeGitHubWikiExport >> writeNodes: aCollection level: anInteger on: aStream [
	aCollection do: 
			[:each |
			self
				writePages: {each page}
				level: anInteger
				on: aStream.
			self
				writeNodes: each children
				level: anInteger + 1
				on: aStream]
]

{ #category : 'exporting' }
LeGitHubWikiExport >> writePages [
	pages do: [:each | each writeIn: self]
]

{ #category : 'navigation' }
LeGitHubWikiExport >> writePages: aCollection level: anInteger on: aStream [
	aCollection do: 
			[:each |
			self
				pageOf: each
				ifFound: 
					[:page |
					aStream
						next: anInteger * 2 put: Character space;
						nextPutAll: '- ';
						nextPutAll: (self linkTo: page label: page title);
						lf]
				ifNone: []]
]
