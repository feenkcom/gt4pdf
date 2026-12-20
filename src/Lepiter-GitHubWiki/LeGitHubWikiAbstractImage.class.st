"
I am an image of a wiki page, saved in the images folder of the wiki; my subclasses say where the picture comes from.
"
Class {
	#name : 'LeGitHubWikiAbstractImage',
	#superclass : 'Object',
	#instVars : [
		'page',
		'fileName'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'views' }
LeGitHubWikiAbstractImage >> gtPictureFor: aView [
	<gtView>
	^self isRendered
		ifTrue: 
			[(aView forward)
				title: 'Picture';
				question: 'What does this image of the wiki show?';
				priority: 10;
				object: [self pictureReference];
				view: #gtFigureFor:]
		ifFalse: 
			[(aView explicit)
				title: 'Picture';
				question: 'Why does the wiki show no picture here?';
				priority: 10;
				stencil: 
						[(BrLabel new)
							aptitude: BrGlamorousLabelAptitude;
							text: 'Not rendered: ' , self stateLabel]]
]

{ #category : 'testing' }
LeGitHubWikiAbstractImage >> isRendered [
	^self subclassResponsibility
]

{ #category : 'accessing' }
LeGitHubWikiAbstractImage >> pictureReference [
	^self subclassResponsibility
]

{ #category : 'printing' }
LeGitHubWikiAbstractImage >> printOn: aStream [
	aStream nextPutAll: self relativePath
]

{ #category : 'accessing' }
LeGitHubWikiAbstractImage >> relativePath [
	^LeGitHubWikiExport imagesFolderName , '/' , fileName
]

{ #category : 'saving' }
LeGitHubWikiAbstractImage >> saveIn: aDirectory [
	| target |
	target := aDirectory / LeGitHubWikiExport imagesFolderName / fileName.
	target parent ensureCreateDirectory.
	target ensureDelete.
	self pictureReference copyTo: target
]

{ #category : 'accessing' }
LeGitHubWikiAbstractImage >> stateLabel [
	^self subclassResponsibility
]
