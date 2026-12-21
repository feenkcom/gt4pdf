"
I write the preview of an example for a GitHub wiki page: a picture as an image, a list as a Markdown list, a table as a Markdown table, a tree and a columned tree with a LeGitHubWikiTreeWriter, a text as a code block. My visit methods are where the format of each kind of view is chosen.
"
Class {
	#name : 'LeGitHubWikiViewWriter',
	#superclass : 'GtPhlowExportedViewVisitor',
	#instVars : [
		'pageWriter',
		'resource',
		'alternativeText'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiViewWriter class >> pageWriter: aPageWriter resource: anExampleResource alternativeText: aString [
	^self new
		setPageWriter: aPageWriter
		resource: anExampleResource
		alternativeText: aString
]

{ #category : 'cells' }
LeGitHubWikiViewWriter >> addProblem: aString [
	pageWriter page addProblem: aString , ' in ' , alternativeText
]

{ #category : 'private' }
LeGitHubWikiViewWriter >> block: aBlock [
	"Data starts and ends with an empty line, so that it never continues the paragraph of an annotation"
	^String lf , (String streamContents: aBlock) , String lf
]

{ #category : 'cells' }
LeGitHubWikiViewWriter >> htmlOf: anExportedCell [
	^anExportedCell
		acceptVisitor: (LeGitHubWikiHtmlCellWriter viewWriter: self)
]

{ #category : 'cells' }
LeGitHubWikiViewWriter >> imageOfCell: aPictureCell [
	| image |
	image := pageWriter page
				addImageOfFile: (pageWriter export fileOfCell: aPictureCell).
	image isRendered ifFalse: [self addProblem: 'Cell not rendered'].
	^image
]

{ #category : 'cells' }
LeGitHubWikiViewWriter >> markdownOf: anExportedCell [
	^anExportedCell
		acceptVisitor: (LeGitHubWikiMarkdownCellWriter viewWriter: self)
]

{ #category : 'writing' }
LeGitHubWikiViewWriter >> markdownOfColumnTitle: aString [
	"An empty title would leave the emphasis open, or start a list"
	^aString trimBoth ifEmpty: ['(no title)']
		ifNotEmpty: [:aTitle | self markdownOfText: aTitle]
]

{ #category : 'cells' }
LeGitHubWikiViewWriter >> markdownOfText: aString [
	^(LeGitHubWikiMarkdownCellWriter viewWriter: self) text: aString
]

{ #category : 'private' }
LeGitHubWikiViewWriter >> note: aString on: aStream [
	"After an empty line, so that it neither continues a list nor becomes a row of a table"
	aStream
		lf;
		lf;
		nextPutAll: '*';
		nextPutAll: aString;
		nextPutAll: '*'
]

{ #category : 'private' }
LeGitHubWikiViewWriter >> row: aCollection on: aStream [
	aCollection do: 
			[:each |
			aStream
				nextPutAll: '| ';
				nextPutAll: each;
				space].
	aStream nextPutAll: '|'
]

{ #category : 'initialization' }
LeGitHubWikiViewWriter >> setPageWriter: aPageWriter resource: anExampleResource alternativeText: aString [
	pageWriter := aPageWriter.
	resource := anExampleResource.
	alternativeText := aString
]

{ #category : 'visiting' }
LeGitHubWikiViewWriter >> visitExportedColumnedTree: anExportedColumnedTree [
	"Its columns line up in one table; a LeGitHubWikiTreeListWriter would write it as nested lists, its cells joined by a middle dot"
	^(LeGitHubWikiTreeTableWriter viewWriter: self tree: anExportedColumnedTree)
		markdown
]

{ #category : 'visiting' }
LeGitHubWikiViewWriter >> visitExportedFailure: anExportedFailure [
	self
		addProblem: 'Preview shown as a picture (' , anExportedFailure reason , ')'.
	^super visitExportedFailure: anExportedFailure
]

{ #category : 'visiting' }
LeGitHubWikiViewWriter >> visitExportedList: anExportedList [
	^self block: 
			[:aStream |
			anExportedList cells ifEmpty: [aStream nextPutAll: '*No items.*']
				ifNotEmpty: 
					[:cells |
					cells do: 
							[:each |
							aStream
								nextPutAll: '- ';
								nextPutAll: (self markdownOf: each)]
						separatedBy: [aStream lf]].
			anExportedList isTruncated
				ifTrue: 
					[self
						note: 'First ' , anExportedList cells size printString , ' of '
								, anExportedList totalCount printString , ' items.'
						on: aStream]]
]

{ #category : 'visiting' }
LeGitHubWikiViewWriter >> visitExportedPicture: anExportedPicture [
	^pageWriter imageOf: resource alternativeText: alternativeText
]

{ #category : 'visiting' }
LeGitHubWikiViewWriter >> visitExportedTable: anExportedTable [
	^self block: 
			[:aStream |
			(Array with: (anExportedTable columnTitles
						collect: [:each | self markdownOfText: each])
				with: (anExportedTable columnTitles collect: [:each | '---']))
					, (anExportedTable rows
							collect: [:each | each cells collect: [:cell | self markdownOf: cell]])
					do: [:each | self row: each on: aStream]
					separatedBy: [aStream lf].
			anExportedTable rows ifEmpty: [self note: 'No rows.' on: aStream].
			anExportedTable isTruncated
				ifTrue: 
					[self
						note: 'First ' , anExportedTable rows size printString , ' of '
								, anExportedTable totalCount printString , ' rows.'
						on: aStream]]
]

{ #category : 'visiting' }
LeGitHubWikiViewWriter >> visitExportedText: anExportedText [
	^self block: 
			[:aStream |
			aStream
				nextPutAll: (pageWriter codeBlockOf: anExportedText string language: '').
			anExportedText isTruncated
				ifTrue: 
					[self
						note: 'First ' , anExportedText string size printString , ' of '
								, anExportedText totalSize printString , ' characters.'
						on: aStream]]
]

{ #category : 'visiting' }
LeGitHubWikiViewWriter >> visitExportedTree: anExportedTree [
	^(LeGitHubWikiTreeListWriter viewWriter: self tree: anExportedTree)
		markdown
]
