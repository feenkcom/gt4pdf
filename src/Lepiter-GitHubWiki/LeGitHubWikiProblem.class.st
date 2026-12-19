"
I describe something of a Lepiter page that the wiki page does not show as Lepiter does.
"
Class {
	#name : 'LeGitHubWikiProblem',
	#superclass : 'Object',
	#instVars : [
		'page',
		'description'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiProblem class >> page: aWikiPage description: aString [
	^self new setPage: aWikiPage description: aString
]

{ #category : 'accessing' }
LeGitHubWikiProblem >> description [
	^description
]

{ #category : 'accessing' }
LeGitHubWikiProblem >> page [
	^page
]

{ #category : 'printing' }
LeGitHubWikiProblem >> printOn: aStream [
	aStream
		nextPutAll: page name;
		nextPutAll: ': ';
		nextPutAll: description
]

{ #category : 'initialization' }
LeGitHubWikiProblem >> setPage: aWikiPage description: aString [
	page := aWikiPage.
	description := aString
]
