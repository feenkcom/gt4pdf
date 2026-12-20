"
I write a tree as nested lists of HTML details elements, the cells of a node joined by a middle dot: compact, but the columns of a columned tree do not line up.
"
Class {
	#name : 'LeGitHubWikiTreeListWriter',
	#superclass : 'LeGitHubWikiTreeWriter',
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'private' }
LeGitHubWikiTreeListWriter >> node: aTreeNode on: aStream [
	| summary |
	summary := ' · '
				join: (aTreeNode cells collect: [:each | viewWriter htmlOf: each]).
	aTreeNode children ifEmpty: 
			[aStream
				nextPutAll: '<li>';
				nextPutAll: summary;
				nextPutAll: '</li>';
				lf]
		ifNotEmpty: 
			[:children |
			aStream
				nextPutAll: (aTreeNode isExpanded
							ifTrue: ['<li><details open><summary>']
							ifFalse: ['<li><details><summary>']);
				nextPutAll: summary;
				nextPutAll: '</summary>';
				lf.
			self nodes: children on: aStream.
			aStream
				lf;
				nextPutAll: '</details></li>';
				lf]
]

{ #category : 'private' }
LeGitHubWikiTreeListWriter >> nodes: aCollection on: aStream [
	"An HTML block ends at an empty line: the nested lists have none"
	aStream
		nextPutAll: '<ul>';
		lf.
	aCollection do: [:each | self node: each on: aStream].
	aStream nextPutAll: '</ul>'
]

{ #category : 'writing' }
LeGitHubWikiTreeListWriter >> writeNodesOn: aStream [
	"GitHub folds a details element; its summary is HTML, not Markdown"
	tree columnTitles ifNotEmpty: 
			[:titles |
			aStream
				nextPutAll: '*';
				nextPutAll: (' · '
							join: (titles collect: [:each | viewWriter markdownOfColumnTitle: each]));
				nextPutAll: '*';
				lf;
				lf].
	self nodes: tree roots on: aStream
]
