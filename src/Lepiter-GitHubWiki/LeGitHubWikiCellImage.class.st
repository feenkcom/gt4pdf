"
I am the picture of a table cell, rendered by the export into a file of its context.
"
Class {
	#name : 'LeGitHubWikiCellImage',
	#superclass : 'LeGitHubWikiAbstractImage',
	#instVars : [
		'file'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiCellImage class >> page: aWikiPage file: aFileReference fileName: aString [
	^self new setPage: aWikiPage file: aFileReference fileName: aString
]

{ #category : 'testing' }
LeGitHubWikiCellImage >> isRendered [
	^file exists
]

{ #category : 'accessing' }
LeGitHubWikiCellImage >> pictureReference [
	^file
]

{ #category : 'initialization' }
LeGitHubWikiCellImage >> setPage: aWikiPage file: aFileReference fileName: aString [
	page := aWikiPage.
	file := aFileReference.
	fileName := aString
]

{ #category : 'accessing' }
LeGitHubWikiCellImage >> stateLabel [
	^self isRendered
		ifTrue: ['rendered']
		ifFalse: ['the cell could not be rendered']
]
