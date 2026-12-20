"
I am an image of a wiki page: an export resource of Lepiter, rendered to a file, and the name under which the wiki keeps it.
"
Class {
	#name : 'LeGitHubWikiImage',
	#superclass : 'LeGitHubWikiAbstractImage',
	#instVars : [
		'resource'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiImage class >> page: aWikiPage resource: anExportResource fileName: aString [
	^self new setPage: aWikiPage resource: anExportResource fileName: aString
]

{ #category : 'testing' }
LeGitHubWikiImage >> isRendered [
	^resource state isReady and: [resource reference exists]
]

{ #category : 'accessing' }
LeGitHubWikiImage >> pictureReference [
	^resource reference
]

{ #category : 'accessing' }
LeGitHubWikiImage >> resource [
	^resource
]

{ #category : 'initialization' }
LeGitHubWikiImage >> setPage: aWikiPage resource: anExportResource fileName: aString [
	page := aWikiPage.
	resource := anExportResource.
	fileName := aString
]

{ #category : 'accessing' }
LeGitHubWikiImage >> stateLabel [
	^resource state label asString
]
