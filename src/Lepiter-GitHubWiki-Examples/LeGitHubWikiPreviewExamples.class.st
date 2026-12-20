"
I show how the previews of examples are written to a GitHub wiki page: as pictures by default, as Markdown tables, lists, code blocks and HTML details trees with declared strategies.
"
Class {
	#name : 'LeGitHubWikiPreviewExamples',
	#superclass : 'Object',
	#category : 'Lepiter-GitHubWiki-Examples',
	#package : 'Lepiter-GitHubWiki-Examples'
}

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> annotationPreview [
	"The preview of an example annotation is data between empty lines, so that the text around it stays apart"
	<gtExample>
	| export |
	export := LeGitHubWikiExport
				databases: 
					{LeGitHubWikiExportExamples new databaseNamed: 'Previews'
						pages: 
							{LeGitHubWikiExportExamples new pageNamed: 'Previews'
								text: 'Names: {{gtExample:GtPhlowExportExamples>>#fixture|previewShow=#gtNamesFor:}} end.'}}
				directory: FileSystem memory root
				codeRepositories: #().
	export
		exportViewsAsDeclared;
		export.
	self assertMarkdownOf: export
		includes: 'Names: 

- alpha
- beta
- gamma

 end.'.
	^export
]

{ #category : 'fixtures' }
LeGitHubWikiPreviewExamples >> assertMarkdownOf: anExport includes: aString [
	"The Markdown of a wiki has Unix line endings; the source of a method has others"
	self assert: (anExport pages first markdown
				includesSubstring: aString withUnixLineEndings)
		description: [aString , ' is missing']
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> breakableWords [
	"Only a word longer than 16 characters may break: before a / inside it, between a lower-case and an upper-case letter, and after 16 characters without a break"
	<gtExample>
	| break words |
	break := LeGitHubWikiTableCellWriter breakOpportunity asString.
	self
		assert: (LeGitHubWikiTableCellWriter breakable: 'entry ASCIIHexDecode')
		equals: 'entry ASCIIHexDecode'.
	self
		assert: (LeGitHubWikiTableCellWriter breakable: 'a/b/cdefghijklmnopq')
		equals: 'a' , break , '/b' , break , '/cdefghijklmnopq'.
	self
		assert: (LeGitHubWikiTableCellWriter breakable: 'abcdefghijklmnopqrst')
		equals: 'abcdefghijklmnop' , break , 'qrst'.
	words := LeGitHubWikiTableCellWriter
				breakable: 'key /NonFullScreenPageMode'.
	self assert: words
		equals: 'key /Non' , break , 'Full' , break , 'Screen' , break , 'Page'
				, break , 'Mode'.
	self assert: ((LeGitHubWikiTableCellWriter viewWriter: nil)
				text: 'key /NonFullScreenPageMode')
		equals: 'key /Non&#8203;Full&#8203;Screen&#8203;Page&#8203;Mode'.
	^words
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> columnedTreeAsTable [
	"A columned tree becomes one table: a node with children folds, its triangle on its row; leaves next to each other share a table; the first column of a row is narrower by 14 pixels per level and by the triangle, so that the columns line up"
	<gtExample>
	| export |
	export := self declaredExportOf: #(#gtColumnedTreeFor:).
	self assertMarkdownOf: export
		includes: '<table>
<tr><th width="96">Number</th><th width="80">Double</th></tr>
<tr><td colspan="2"><details><summary><table align="right"><tr><td width="60" valign="top"><b>1</b></td><td width="66" valign="top">2</td></tr></table></summary>'.
	self assertMarkdownOf: export
		includes: '<details><summary><table align="right"><tr><td width="32" valign="top"><b>4</b></td><td width="38" valign="top">8</td></tr></table></summary><table align="right"><tr><td colspan="2"><table align="right"><tr><td width="18" valign="top">8</td><td width="24" valign="top">16</td></tr><tr><td width="18" valign="top">9</td><td width="24" valign="top">18</td></tr></table></td></tr>'.
	self assert: export problems isEmpty.
	^export
]

{ #category : 'fixtures' }
LeGitHubWikiPreviewExamples >> declaredExportOf: aCollection [
	| export |
	export := self exportOf: aCollection.
	export
		exportViewsAsDeclared;
		export.
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> errorCellProblem [
	"A cell that fails is written as its error, and the page reports it"
	<gtExample>
	| export |
	export := self declaredExportOf: #(#gtFailingFor:).
	self assertMarkdownOf: export includes: '| 0 | *error: ZeroDivide* |'.
	self assert: (export problems collect: [:each | each description]) asArray
		equals: #('Cell failed (ZeroDivide) in GtPhlowExportExamples>>#fixture').
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> escapedCells [
	"Texts that look like Markdown or HTML stay text, each on one line of the table"
	<gtExample>
	| export |
	export := self declaredExportOf: #(#gtMarkupFor:).
	#('| a \| b |' '| \<b\>not bold\</b\> |' '| two lines |' '| \*not emphasized\* |' '| \# not a heading |' '| \- not a list |' '| 1\. not a list |' '| \~\~\~ not code |' '| \&copy; not an entity |')
		do: [:each | self assertMarkdownOf: export includes: each].
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> escapedTreeNodes [
	"Texts that look like HTML stay text in the nodes of a tree, each on one line"
	<gtExample>
	| export |
	export := self declaredExportOf: #(#gtMarkupTreeFor:).
	#('<li>a | b</li>' '<li>&lt;b&gt;not bold&lt;/b&gt;</li>' '<li>two lines</li>')
		do: [:each | self assertMarkdownOf: export includes: each].
	^export
]

{ #category : 'fixtures' }
LeGitHubWikiPreviewExamples >> exportOf: aCollection [
	"A wiki of one page with the preview of each given view of the export fixture"
	| page |
	page := LePage named: 'Previews'.
	aCollection do: [:each | page addSnippet: (self previewOf: each)].
	^LeGitHubWikiExport
		databases: 
			{LeGitHubWikiExportExamples new databaseNamed: 'Previews' pages: {page}}
		directory: FileSystem memory root
		codeRepositories: #()
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> failingPreview [
	"A preview that fails is shown as a picture, and the page reports it"
	<gtExample>
	| export |
	export := self declaredExportOf: #(#gtBrokenFor:).
	self assert: export pages first images size equals: 1.
	self assert: (export problems collect: [:each | each description]) asArray
		equals: #('Preview shown as a picture (error: ZeroDivide) in GtPhlowExportExamples>>#fixture').
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> notes [
	"A note says that a view shows only its first items, or that it has none"
	<gtExample>
	| export |
	export := self declaredExportOf: #(#gtManyNamesFor: #gtNoNumbersFor:).
	self assertMarkdownOf: export
		includes: '- name 100

*First 100 of 101 items.*'.
	self assertMarkdownOf: export includes: '| --- |

*No rows.*'.
	^export
]

{ #category : 'fixtures' }
LeGitHubWikiPreviewExamples >> previewOf: aViewSelector [
	^(LeExampleSnippet new)
		exampleBehaviorName: GtPhlowExportExamples name;
		exampleSelector: #fixture;
		noCode: true;
		previewExpanded: true;
		previewShowSelector: aViewSelector;
		yourself
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> previewsAsData [
	"With declared strategies, a columned list becomes a Markdown table, a list a Markdown list and a text a code block; a graphical view stays a picture"
	<gtExample>
	| export page |
	export := self
				declaredExportOf: #(#gtNumbersFor: #gtNamesFor: #gtNotesFor: #gtSquareFor:).
	page := export pages first.
	self
		assert: (page previews collect: [:each | each exportedView isPicture])
				asArray
		equals: #(false false false true).
	self assertMarkdownOf: export
		includes: '| Number | Square |
| --- | --- |
| 1 | 1 |
| 2 | 4 |
| 3 | 9 |'.
	self assertMarkdownOf: export includes: '- alpha
- beta
- gamma'.
	self assertMarkdownOf: export
		includes: '````
First line
second line with ``` and |
````'.
	self assert: page images size equals: 1.
	self assert: export problems isEmpty.
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> previewsAsPictures [
	"By default every preview is a picture, also of views that could be exported as data"
	<gtExample>
	| export page |
	export := self exportOf: #(#gtNumbersFor: #gtNotesFor:).
	export export.
	page := export pages first.
	self
		assert: (page previews allSatisfy: [:each | each exportedView isPicture]).
	self assert: (page images collect: [:each | each isRendered]) asArray
		equals: #(true true).
	self assert: (page markdown
				includesSubstring: '![GtPhlowExportExamples>>#fixture](images/Home-1.png)').
	self assert: export problems isEmpty.
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> tableWithPictureCells [
	"The element cells of a view declared exportAsDataWithPictures become images of the page, saved with the wiki"
	<gtExample>
	| export page |
	export := self declaredExportOf: #(#gtSwatchesFor:).
	page := export pages first.
	self assertMarkdownOf: export
		includes: '| Name | Swatch |
| --- | --- |
| red | ![](images/Home-1.png) |
| green | ![](images/Home-2.png) |'.
	self assert: page images size equals: 2.
	self assert: (page images allSatisfy: [:each | each isRendered]).
	self assert: (page images
				allSatisfy: [:each | (export directory / each relativePath) exists]).
	self assert: export problems isEmpty.
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> treeAsDetails [
	"A tree becomes nested details elements, open where the view expands its nodes"
	<gtExample>
	| export |
	export := self declaredExportOf: #(#gtTreeFor:).
	self assertMarkdownOf: export
		includes: '<ul>
<li><details open><summary>1</summary>
<ul>
<li><details><summary>2</summary>
<ul>
<li><details><summary>4</summary>
<ul>
<li>8</li>
<li>9</li>
</ul>
</details></li>'.
	^export
]

{ #category : 'examples' }
LeGitHubWikiPreviewExamples >> viewLimits [
	"An export can show more of a view than the default limits allow"
	<gtExample>
	| export |
	export := self exportOf: #(#gtManyNamesFor:).
	export
		exportViewsAsDeclared;
		viewLimits: ((GtPhlowExportLimits new)
					maximumRows: 200;
					yourself);
		export.
	self assertMarkdownOf: export includes: '- name 101'.
	self
		assert: (export pages first markdown includesSubstring: 'First 100') not.
	^export
]
