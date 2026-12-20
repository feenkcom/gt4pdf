"
I write a columned tree as one HTML table whose rows with children fold, with the triangle on the row and the nesting as indentation. The columns line up at every level because every cell gets a width from what fits the wiki page.
"
Class {
	#name : 'LeGitHubWikiTreeTableWriter',
	#superclass : 'LeGitHubWikiTreeWriter',
	#instVars : [
		'widths'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> cellOffset [
	"The padding (13 px) and border (1 px) of a GitHub table cell on one side"
	^14
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> cellRoom [
	"What a cell takes beside the width it is given: its padding on both sides and one border"
	^27
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> characterWidth [
	"A generous width of a character of the 16 px font of GitHub"
	^9
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> fittingWidths [
	"No unbreakable part of a text may be wider than its cell at any level: it would widen its table, and the columns would no longer line up. Within the page width, the rest goes to the columns with longer texts"
	| titles floors lengths wanted spare |
	titles := tree columnTitles.
	floors := titles
				collect: [:each | (self longestFragmentOf: each) * self characterWidth].
	lengths := titles collect: [:each | each size].
	tree roots do: 
			[:each |
			self
				measure: each
				level: 1
				floors: floors
				lengths: lengths].
	wanted := floors with: lengths
				collect: [:floor :length | floor max: (self wantedWidthOfLength: length)].
	spare := (wanted inject: 0 into: [:sum :each | sum + each])
				- (self pageWidth - (self cellRoom * titles size)).
	spare > 0
		ifTrue: 
			[| rooms cut |
			rooms := wanted with: floors collect: [:width :floor | width - floor].
			cut := 1
						min: spare / ((rooms inject: 0 into: [:sum :each | sum + each]) max: 1).
			wanted := wanted with: rooms collect: [:width :room | width - (room * cut)]].
	^wanted collect: [:each | each floor]
]

{ #category : 'private' }
LeGitHubWikiTreeTableWriter >> folding: aTreeNode level: anInteger on: aStream [
	"Every table floats right: a nested table is only as wide as its content, so all of them end at the same right edge, whatever the width of the triangle in the browser"
	self spanningOn: aStream
		do: 
			[aStream
				nextPutAll: (aTreeNode isExpanded
							ifTrue: ['<details open><summary>']
							ifFalse: ['<details><summary>']);
				nextPutAll: '<table align="right">'.
			self row: aTreeNode level: anInteger on: aStream.
			aStream nextPutAll: '</table></summary><table align="right">'.
			self
				rows: aTreeNode children
				level: anInteger + 1
				on: aStream.
			aStream nextPutAll: '</table></details>']
]

{ #category : 'private' }
LeGitHubWikiTreeTableWriter >> htmlOf: anExportedCell [
	^anExportedCell
		acceptVisitor: (LeGitHubWikiTableCellWriter viewWriter: viewWriter)
]

{ #category : 'private' }
LeGitHubWikiTreeTableWriter >> leaves: aCollection level: anInteger on: aStream [
	aCollection ifNotEmpty: 
			[self spanningOn: aStream
				do: 
					[aStream nextPutAll: '<table align="right">'.
					aCollection do: [:each | self row: each level: anInteger on: aStream].
					aStream nextPutAll: '</table>']]
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> longestFragmentOf: aString [
	^((LeGitHubWikiTableCellWriter breakable: aString)
		copyReplaceAll: LeGitHubWikiTableCellWriter breakOpportunity asString
		with: ' ') substrings
		inject: 0
		into: [:longest :each | longest max: each size]
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> markerWidth [
	"The disclosure triangle of a summary and its space"
	^22
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> measure: aTreeNode level: anInteger floors: aFloorArray lengths: aLengthArray [
	"The first cell starts after the triangle, and a label with children is bold; the first and the last cell lose the offsets of the cells their row is nested in"
	(aTreeNode cells collect: [:each | self textOf: each]) doWithIndex: 
			[:each :index |
			| floor |
			floor := (self longestFragmentOf: each) * self characterWidth.
			index = 1
				ifTrue: 
					[floor := floor + (self cellOffset * anInteger) + self markerWidth
								+ (aTreeNode children ifEmpty: [0] ifNotEmpty: [self characterWidth])].
			index = aFloorArray size
				ifTrue: [floor := floor + (self cellOffset * anInteger)].
			aFloorArray at: index put: ((aFloorArray at: index) max: floor).
			aLengthArray at: index put: ((aLengthArray at: index) max: each size)].
	aTreeNode children do: 
			[:each |
			self
				measure: each
				level: anInteger + 1
				floors: aFloorArray
				lengths: aLengthArray]
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> pageWidth [
	"The content column of a wiki page beside its sidebar"
	^880
]

{ #category : 'private' }
LeGitHubWikiTreeTableWriter >> row: aTreeNode level: anInteger on: aStream [
	"The row starts after the triangle, in a table nested in anInteger cells, each of which takes its padding and border from the first and the last column"
	| rowWidths htmls |
	rowWidths := widths copy.
	rowWidths at: 1
		put: (rowWidths at: 1) - (self cellOffset * anInteger) - self markerWidth.
	rowWidths at: rowWidths size
		put: (rowWidths at: rowWidths size) - (self cellOffset * anInteger).
	htmls := aTreeNode cells collect: [:each | self htmlOf: each].
	aTreeNode children
		ifNotEmpty: [htmls at: 1 put: '<b>' , htmls first , '</b>'].
	aStream nextPutAll: '<tr>'.
	htmls with: rowWidths
		do: 
			[:html :width |
			aStream
				nextPutAll: '<td width="';
				print: width;
				nextPutAll: '" valign="top">';
				nextPutAll: html;
				nextPutAll: '</td>'].
	aStream nextPutAll: '</tr>'
]

{ #category : 'private' }
LeGitHubWikiTreeTableWriter >> rows: aCollection level: anInteger on: aStream [
	"Leaves next to each other share one table, so that they start where the rows of their siblings with children start"
	| leaves |
	leaves := OrderedCollection new.
	aCollection do: 
			[:each |
			each children ifEmpty: [leaves add: each]
				ifNotEmpty: 
					[self leaves: leaves level: anInteger on: aStream.
					leaves := OrderedCollection new.
					self folding: each level: anInteger on: aStream]].
	self leaves: leaves level: anInteger on: aStream
]

{ #category : 'initialization' }
LeGitHubWikiTreeTableWriter >> setViewWriter: aViewWriter tree: anExportedTree [
	super setViewWriter: aViewWriter tree: anExportedTree.
	widths := self fittingWidths
]

{ #category : 'private' }
LeGitHubWikiTreeTableWriter >> spanningOn: aStream do: aBlock [
	aStream
		nextPutAll: '<tr><td colspan="';
		print: widths size;
		nextPutAll: '">'.
	aBlock value.
	aStream
		nextPutAll: '</td></tr>';
		lf
]

{ #category : 'private' }
LeGitHubWikiTreeTableWriter >> textOf: anExportedCell [
	^anExportedCell acceptVisitor: LeGitHubWikiCellText new
]

{ #category : 'layout' }
LeGitHubWikiTreeTableWriter >> wantedWidthOfLength: anInteger [
	"A column as wide as its longest text, within bounds that keep short and long columns readable"
	^(anInteger * 7.5 max: 80) min: 260
]

{ #category : 'writing' }
LeGitHubWikiTreeTableWriter >> writeNodesOn: aStream [
	"One table whose columns line up at every level: a node with children is a details element in a cell spanning the columns, its summary the row of the node and its body the table of its children"
	aStream
		nextPutAll: '<table>';
		lf;
		nextPutAll: '<tr>'.
	tree columnTitles with: widths
		do: 
			[:title :width |
			aStream
				nextPutAll: '<th width="';
				print: width;
				nextPutAll: '">';
				nextPutAll: ((LeGitHubWikiTableCellWriter viewWriter: viewWriter)
							text: title);
				nextPutAll: '</th>'].
	aStream
		nextPutAll: '</tr>';
		lf.
	self
		rows: tree roots
		level: 1
		on: aStream.
	aStream nextPutAll: '</table>'
]
