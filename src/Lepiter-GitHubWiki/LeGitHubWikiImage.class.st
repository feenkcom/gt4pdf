"
I am an image of a wiki page: an export resource of Lepiter, rendered to a file, and the name under which the wiki keeps it.
"
Class {
	#name : 'LeGitHubWikiImage',
	#superclass : 'Object',
	#instVars : [
		'page',
		'resource',
		'fileName'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiImage class >> page: aWikiPage resource: anExportResource fileName: aString [
	^self new setPage: aWikiPage resource: anExportResource fileName: aString
]

{ #category : 'views' }
LeGitHubWikiImage >> gtPictureFor: aView [
	<gtView>
	^self isRendered
		ifTrue: 
			[(aView forward)
				title: 'Picture';
				question: 'What does this image of the wiki show?';
				priority: 10;
				object: [resource reference];
				view: #gtFigureFor:]
		ifFalse: 
			[(aView explicit)
				title: 'Picture';
				question: 'Why does the wiki show no picture here?';
				priority: 10;
				stencil: 
						[(BrLabel new)
							aptitude: BrGlamorousLabelAptitude;
							text: 'Not rendered: ' , resource state label asString]]
]

{ #category : 'testing' }
LeGitHubWikiImage >> isRendered [
	^resource state isReady and: [resource reference exists]
]

{ #category : 'printing' }
LeGitHubWikiImage >> printOn: aStream [
	aStream nextPutAll: self relativePath
]

{ #category : 'accessing' }
LeGitHubWikiImage >> relativePath [
	^LeGitHubWikiExport imagesFolderName , '/' , fileName
]

{ #category : 'accessing' }
LeGitHubWikiImage >> resource [
	^resource
]

{ #category : 'saving' }
LeGitHubWikiImage >> saveIn: aDirectory [
	| file |
	file := aDirectory / LeGitHubWikiExport imagesFolderName / fileName.
	file parent ensureCreateDirectory.
	file ensureDelete.
	resource reference copyTo: file
]

{ #category : 'initialization' }
LeGitHubWikiImage >> setPage: aWikiPage resource: anExportResource fileName: aString [
	page := aWikiPage.
	resource := anExportResource.
	fileName := aString
]
