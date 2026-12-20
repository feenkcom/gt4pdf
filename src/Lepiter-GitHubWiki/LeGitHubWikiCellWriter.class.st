"
I write one cell of an exported view for a GitHub wiki page; my subclasses write it as Markdown or as HTML.
"
Class {
	#name : 'LeGitHubWikiCellWriter',
	#superclass : 'GtPhlowExportedCellVisitor',
	#instVars : [
		'viewWriter'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiCellWriter class >> viewWriter: aViewWriter [
	^self new setViewWriter: aViewWriter
]

{ #category : 'writing' }
LeGitHubWikiCellWriter >> emphasized: aString [
	^self subclassResponsibility
]

{ #category : 'writing' }
LeGitHubWikiCellWriter >> picture: aRelativePath [
	^self subclassResponsibility
]

{ #category : 'initialization' }
LeGitHubWikiCellWriter >> setViewWriter: aViewWriter [
	viewWriter := aViewWriter
]

{ #category : 'writing' }
LeGitHubWikiCellWriter >> text: aString [
	^self subclassResponsibility
]

{ #category : 'visiting' }
LeGitHubWikiCellWriter >> visitExportedErrorCell: anExportedErrorCell [
	viewWriter addProblem: 'Cell failed (' , anExportedErrorCell string , ')'.
	^self emphasized: 'error: ' , anExportedErrorCell string
]

{ #category : 'visiting' }
LeGitHubWikiCellWriter >> visitExportedPictureCell: anExportedPictureCell [
	| image |
	image := viewWriter imageOfCell: anExportedPictureCell.
	^image isRendered
		ifTrue: [self picture: image relativePath]
		ifFalse: [self emphasized: 'not rendered']
]

{ #category : 'visiting' }
LeGitHubWikiCellWriter >> visitExportedTextCell: anExportedTextCell [
	^self text: anExportedTextCell string
]
