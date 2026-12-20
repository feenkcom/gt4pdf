"
I write an exported tree for a GitHub wiki page; my subclasses are the layouts a LeGitHubWikiViewWriter chooses from.
"
Class {
	#name : 'LeGitHubWikiTreeWriter',
	#superclass : 'Object',
	#instVars : [
		'viewWriter',
		'tree'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiTreeWriter class >> viewWriter: aViewWriter tree: anExportedTree [
	^self new setViewWriter: aViewWriter tree: anExportedTree
]

{ #category : 'writing' }
LeGitHubWikiTreeWriter >> markdown [
	^viewWriter block: 
			[:aStream |
			tree roots ifEmpty: [aStream nextPutAll: '*No items.*']
				ifNotEmpty: [self writeNodesOn: aStream].
			tree isTruncated
				ifTrue: [viewWriter note: 'Not all nodes are shown.' on: aStream]]
]

{ #category : 'initialization' }
LeGitHubWikiTreeWriter >> setViewWriter: aViewWriter tree: anExportedTree [
	viewWriter := aViewWriter.
	tree := anExportedTree
]

{ #category : 'writing' }
LeGitHubWikiTreeWriter >> writeNodesOn: aStream [
	^self subclassResponsibility
]
