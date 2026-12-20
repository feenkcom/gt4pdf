"
I show how LeGitHubWikiExport writes Lepiter databases as a GitHub wiki: page names, Markdown with page and code links, the sidebar, pictures of examples, problems, and which files an export replaces. My databases and wiki directories are in memory file systems.
"
Class {
	#name : 'LeGitHubWikiExportExamples',
	#superclass : 'Object',
	#category : 'Lepiter-GitHubWiki-Examples',
	#package : 'Lepiter-GitHubWiki-Examples'
}

{ #category : 'examples' }
LeGitHubWikiExportExamples >> codeRepository [
	"The examples package of a GitHub project, with the Tonel file of this class in a memory file system"
	<gtExample>
	| directory repository |
	directory := FileSystem memory root.
	(directory / 'src' / 'Lepiter-GitHubWiki-Examples') ensureCreateDirectory.
	directory / 'src' / 'Lepiter-GitHubWiki-Examples'
		/ 'LeGitHubWikiExportExamples.class.st' writeStreamDo: 
				[:aStream |
				#('Class {' '	#name : #LeGitHubWikiExportExamples' '}' '' '{ #category : #examples }' 'LeGitHubWikiExportExamples >> database [')
					do: [:each | aStream nextPutAll: each]
					separatedBy: [aStream lf]].
	repository := LeGitHubWikiCodeRepository
				project: 'example/project'
				branch: 'main'
				directory: directory
				sourceFolder: 'src'
				packageNames: #('Lepiter-GitHubWiki-Examples').
	self assert: (repository urlOfMethod: self class >> #database)
		equals: 'https://github.com/example/project/blob/main/src/Lepiter-GitHubWiki-Examples/LeGitHubWikiExportExamples.class.st#L6'.
	self assert: (repository includesClass: LeGitHubWikiExport) not.
	^repository
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> database [
	"Two pages that link to each other, to code and to a Pharo snippet; the first one starts the table of contents"
	<gtExample>
	| database |
	database := self databaseNamed: 'Wiki examples'
				pages: 
					{(self pageNamed: 'Introduction'
						text: 'The details are in [[Second page: details]], the code in {{gtClass:LeGitHubWikiExportExamples}} and {{gtMethod:LeGitHubWikiExportExamples>>#database|label=#selector}}; a < b and a <br stay text.')
						addSnippet: (LePharoSnippet code: '3 + 4');
						yourself.
					self pageNamed: 'Second page: details' text: 'Back to [[Introduction]].'}.
	self assert: database tableOfContents title equals: 'Introduction'.
	^database
]

{ #category : 'fixtures' }
LeGitHubWikiExportExamples >> databaseNamed: aString pages: aCollection [
	"A database needs a store for its name and its table of contents; the store is in memory and stops watching once the pages are added"
	| folder database |
	folder := FileSystem memory root / 'storage'.
	folder ensureCreateDirectory.
	database := LeLocalStoreLoad current loadAndMonitorFrom: folder
				saveDelay: 0 seconds.
	database databaseName: aString.
	aCollection do: [:each | database addPage: each].
	database tableOfContentsPageID: aCollection first uid.
	database stopMonitoring.
	^database
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> exampleImage [
	"An example snippet with a preview becomes a picture in the images folder of the wiki"
	<gtExample>
	| export page |
	export := LeGitHubWikiExport
				databases: 
					{self databaseNamed: 'Pictures'
						pages: 
							{(LePage named: 'Square')
								addSnippet: ((LeExampleSnippet new)
											exampleBehaviorName: self class name;
											exampleSelector: #previewElement;
											noCode: true;
											previewExpanded: true);
								yourself}}
				directory: FileSystem memory root
				codeRepositories: #().
	export export.
	page := export pages first.
	self assert: page images size equals: 1.
	self assert: page images first isRendered.
	self assert: (export directory / page images first relativePath) exists.
	self assert: (page markdown
				includesSubstring: '![LeGitHubWikiExportExamples>>#previewElement]('
						, page images first relativePath , ')').
	^export
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> export [
	"The start page becomes Home, the other pages go to the folder of their database"
	<gtExample>
	| export |
	export := LeGitHubWikiExport
				databases: {self database}
				directory: self wikiDirectory
				codeRepositories: {self codeRepository}.
	export export.
	self assert: (export pages collect: [:each | each relativePath]) asArray
		equals: #('Home.md' 'Wiki-examples/Second-page-details.md').
	self assert: export problems isEmpty.
	^export
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> failingLabel [
	"A label that starts with # is a message to the method, as in GT; a message the method does not understand gives the error as the label, and a problem"
	<gtExample>
	| export |
	export := LeGitHubWikiExport
				databases: 
					{self databaseNamed: 'Labels'
						pages: 
							{self pageNamed: 'Start'
								text: '{{gtMethod:Object>>#printString|label=#selector}} and {{gtMethod:Object>>#printString|label=#notALabelMessage}}.'}}
				directory: FileSystem memory root
				codeRepositories: #().
	export export.
	self assert: (export problems collect: [:each | each description]) asArray
		equals: #('Label failed: Object>>#printString|label=#notALabelMessage').
	self assert: export pages first markdown
		equals: '`printString` and `Instance of RGMethodDefinition did not understand #notALabelMessage`.'
				, String lf , String lf.
	^export
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> generatedFilesReplaced [
	"The files of an earlier export are replaced; the git folder and files written by hand stay"
	<gtExample>
	| directory |
	directory := self export directory.
	self assert: (directory / '.git' / 'config') exists.
	self assert: (directory / 'Notes-by-hand.md') exists.
	self assert: (directory / 'Wiki-examples' / 'Removed-page.md') exists not.
	self assert: (directory / 'images') exists not.
	self assert: (directory / '_Footer.md') exists.
	^directory
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> homePage [
	"Page links name wiki pages, code links open the Tonel files of the project, and a < that would start an HTML tag is escaped"
	<gtExample>
	| markdown |
	markdown := (self export directory / 'Home.md') contents.
	self assert: (markdown
				includesSubstring: '[Second page: details](Second-page-details)').
	self assert: (markdown
				includesSubstring: '[`LeGitHubWikiExportExamples`](https://github.com/example/project/blob/main/src/Lepiter-GitHubWiki-Examples/LeGitHubWikiExportExamples.class.st)').
	self assert: (markdown
				includesSubstring: '[`database`](https://github.com/example/project/blob/main/src/Lepiter-GitHubWiki-Examples/LeGitHubWikiExportExamples.class.st#L6)').
	self assert: (markdown includesSubstring: 'a < b and a &lt;br stay text').
	self assert: (markdown
				includesSubstring: '```smalltalk' , String lf , '3 + 4' , String lf , '```').
	^markdown
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> missingExample [
	"An example snippet of a method that does not exist shows nothing: the export lists it as a problem"
	<gtExample>
	| export page |
	export := LeGitHubWikiExport
				databases: 
					{self databaseNamed: 'Pictures'
						pages: 
							{(LePage named: 'Missing')
								addSnippet: ((LeExampleSnippet new)
											exampleBehaviorName: self class name;
											exampleSelector: #noSuchExample;
											noCode: true;
											previewExpanded: true);
								yourself}}
				directory: FileSystem memory root
				codeRepositories: #().
	export export.
	page := export pages first.
	self assert: page images isEmpty.
	self assert: (page problems collect: [:each | each description]) asArray
		equals: #('Example not shown: LeGitHubWikiExportExamples>>#noSuchExample').
	^export
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> otherAnnotations [
	"A symbol annotation becomes code; annotations without a wiki form, such as pragmas and packages, become the code of their source and are listed as problems"
	<gtExample>
	| export |
	export := LeGitHubWikiExport
				databases: 
					{self databaseNamed: 'Other annotations'
						pages: 
							{self pageNamed: 'Start'
								text: 'A {{gtSymbol:printString}}, a {{gtPragma:gtExample}} and a {{gtPackage:Lepiter-GitHubWiki}}.'}}
				directory: FileSystem memory root
				codeRepositories: #().
	export export.
	self assert: export pages first markdown
		equals: 'A `#printString`, a `gtExample` and a `Lepiter-GitHubWiki`.'
				, String lf , String lf.
	self assert: (export problems collect: [:each | each description]) asArray
		equals: #('Annotation not exported: gtExample' 'Annotation not exported: Lepiter-GitHubWiki').
	^export
]

{ #category : 'fixtures' }
LeGitHubWikiExportExamples >> pageNamed: aTitle text: aString [
	^(LePage named: aTitle)
		addSnippet: (LeTextSnippet string: aString);
		yourself
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> previewElement [
	<gtExample>
	^(BlElement new)
		size: 40 @ 40;
		background: Color blue
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> sidebar [
	"The sidebar nests the table of contents under the name of its database"
	<gtExample>
	| sidebar |
	sidebar := (self export directory / '_Sidebar.md') contents.
	self assert: sidebar
		equals: (String lf
				join: #('**Wiki examples**' '' '- [Introduction](Home)' '  - [Second page: details](Second-page-details)' '')).
	^sidebar
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> twoDatabases [
	"A title is looked up in the database of its page first; names stay unique across folders, also against the reserved Home; a word in angle brackets is text, not a tag, and code keeps its < and backquotes"
	<gtExample>
	| export |
	export := LeGitHubWikiExport
				databases: 
					{self databaseNamed: 'Examples A'
						pages: 
							{self pageNamed: 'Start' text: 'See [[Shared]] and [[Only in B]].'.
							self pageNamed: 'Shared' text: 'Shared of A.'}.
					self databaseNamed: 'Examples B'
						pages: 
							{(self pageNamed: 'Shared'
								text: 'Back to [[Shared]], <N>, a << b and `x <y>`.')
								addSnippet: (LePharoSnippet code: '"```" 1');
								yourself.
							self pageNamed: 'home' text: 'A title the wiki reserves.'.
							self pageNamed: 'Only in B' text: 'Only in B.'}}
				directory: FileSystem memory root
				codeRepositories: #().
	export export.
	self assert: (export pages collect: [:each | each relativePath]) asArray
		equals: #('Examples-A/Shared.md' 'Home.md' 'Examples-B/Only-in-B.md' 'Examples-B/Shared-2.md' 'Examples-B/home-2.md').
	self assert: (export directory / 'Home.md') contents
		equals: 'See [Shared](Shared) and [Only in B](Only-in-B).' , String lf
				, String lf.
	self assert: (export directory / 'Examples-B' / 'Shared-2.md') contents
		equals: (String lf
				join: #('Back to [Shared](Shared-2), &lt;N&gt;, a << b and `x <y>`.' '' '````smalltalk' '"```" 1' '````' '' '')).
	self assert: export problems isEmpty.
	^export
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> unresolvedReferences [
	"A link to no page and an annotation of no class stay readable text and are listed as problems"
	<gtExample>
	| export |
	export := LeGitHubWikiExport
				databases: 
					{self databaseNamed: 'Unresolved'
						pages: 
							{self pageNamed: 'Start'
								text: 'See [[Missing page]] and {{gtClass:LeGitHubWikiNoSuchClass}}.'}}
				directory: FileSystem memory root
				codeRepositories: #().
	export export.
	self assert: (export problems collect: [:each | each description]) asArray
		equals: #('No page titled: Missing page' 'No class named: LeGitHubWikiNoSuchClass').
	self assert: export pages first markdown
		equals: 'See Missing page and `LeGitHubWikiNoSuchClass`.' , String lf
				, String lf.
	^export
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> wikiDirectory [
	"A clone of a wiki with its git folder, a file written by hand and the files of an earlier export"
	<gtExample>
	| directory |
	directory := FileSystem memory root / 'wiki'.
	#('.git/config' 'Notes-by-hand.md' 'Wiki-examples/Removed-page.md' 'images/Removed-page-1.png')
		do: 
			[:each |
			(directory / each) parent ensureCreateDirectory.
			directory / each writeStreamDo: [:aStream | aStream nextPutAll: 'old']].
	^directory
]

{ #category : 'examples' }
LeGitHubWikiExportExamples >> wikiNames [
	"Letters and digits stay, every other run becomes one hyphen, and a title without letters or digits still has a name"
	<gtExample>
	| names |
	names := #('Showcase 01: Signature replaced' 'Kerning: Tj → TJ' ' Café au lait ' '***')
				collect: [:each | each -> (LeGitHubWikiExport wikiNameOf: each)].
	self assert: (names collect: [:each | each value])
		equals: #('Showcase-01-Signature-replaced' 'Kerning-Tj-TJ' 'Café-au-lait' 'Page').
	^names
]
