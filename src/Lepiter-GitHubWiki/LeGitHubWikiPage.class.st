"
I am one Lepiter page in a GitHub wiki: its wiki name, the folder of its database, the Markdown written for it, its images and what could not be exported.
"
Class {
	#name : 'LeGitHubWikiPage',
	#superclass : 'Object',
	#instVars : [
		'lepiterPage',
		'database',
		'name',
		'folderName',
		'markdown',
		'images',
		'problems',
		'previews'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiPage class >> lepiterPage: aLePage database: aLeDatabase name: aString folderName: aFolderName [
	^self new
		setLepiterPage: aLePage
		database: aLeDatabase
		name: aString
		folderName: aFolderName
]

{ #category : 'writing' }
LeGitHubWikiPage >> addImageOf: anExportResource [
	| image |
	image := LeGitHubWikiImage
				page: self
				resource: anExportResource
				fileName: (self nextImageFileName: anExportResource path extension).
	images add: image.
	^image
]

{ #category : 'writing' }
LeGitHubWikiPage >> addImageOfFile: aFileReference [
	| image |
	image := LeGitHubWikiCellImage
				page: self
				file: aFileReference
				fileName: (self nextImageFileName: aFileReference extension).
	images add: image.
	^image
]

{ #category : 'writing' }
LeGitHubWikiPage >> addPreview: aWikiPreview [
	previews add: aWikiPreview
]

{ #category : 'writing' }
LeGitHubWikiPage >> addProblem: aString [
	problems add: (LeGitHubWikiProblem page: self description: aString)
]

{ #category : 'accessing' }
LeGitHubWikiPage >> database [
	^database
]

{ #category : 'views' }
LeGitHubWikiPage >> gtImagesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Images';
		question: 'Which images does this page show, and were they rendered?';
		priority: 20;
		items: [images];
		column: 'File' text: [:each | each relativePath];
		column: 'State'
			text: [:each | each stateLabel]
			width: 120
]

{ #category : 'views' }
LeGitHubWikiPage >> gtLepiterPageFor: aView [
	<gtView>
	^(aView forward)
		title: 'Lepiter page';
		question: 'Which Lepiter page is exported to this wiki page?';
		priority: 40;
		object: [lepiterPage];
		view: #gtLiveFor:
]

{ #category : 'views' }
LeGitHubWikiPage >> gtMarkdownFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Markdown';
		question: 'Which Markdown does the wiki show for this page?';
		priority: 10;
		text: [markdown asRopedText glamorousCodeFont]
]

{ #category : 'views' }
LeGitHubWikiPage >> gtPreviewsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Previews';
		question: 'How is the preview of each example on this page exported?';
		priority: 25;
		items: [previews];
		column: 'Example' text: [:each | each name];
		column: 'Exported as' text: [:each | each exportedView description]
]

{ #category : 'views' }
LeGitHubWikiPage >> gtProblemsFor: aView [
	<gtView>
	^(aView list)
		title: 'Problems';
		question: 'What of this page could not be exported as it is in Lepiter?';
		priority: 30;
		items: [problems];
		itemText: [:each | each description]
]

{ #category : 'accessing' }
LeGitHubWikiPage >> images [
	^images
]

{ #category : 'accessing' }
LeGitHubWikiPage >> lepiterPage [
	^lepiterPage
]

{ #category : 'accessing' }
LeGitHubWikiPage >> markdown [
	^markdown
]

{ #category : 'accessing' }
LeGitHubWikiPage >> name [
	"The name of the page in the wiki: GitHub shows it as the title, with spaces for the hyphens"
	^name
]

{ #category : 'private' }
LeGitHubWikiPage >> nextImageFileName: anExtension [
	^name , '-' , (images size + 1) printString , '.' , anExtension
]

{ #category : 'accessing' }
LeGitHubWikiPage >> previews [
	^previews
]

{ #category : 'printing' }
LeGitHubWikiPage >> printOn: aStream [
	aStream nextPutAll: self relativePath
]

{ #category : 'accessing' }
LeGitHubWikiPage >> problems [
	^problems
]

{ #category : 'accessing' }
LeGitHubWikiPage >> relativePath [
	"The home page is at the root of the wiki, the others in the folder of their database"
	^folderName isEmpty
		ifTrue: [name , '.md']
		ifFalse: [folderName , '/' , name , '.md']
]

{ #category : 'initialization' }
LeGitHubWikiPage >> setLepiterPage: aLePage database: aLeDatabase name: aString folderName: aFolderName [
	lepiterPage := aLePage.
	database := aLeDatabase.
	name := aString.
	folderName := aFolderName.
	markdown := ''.
	images := #().
	problems := #().
	previews := #()
]

{ #category : 'accessing' }
LeGitHubWikiPage >> title [
	^lepiterPage title
]

{ #category : 'writing' }
LeGitHubWikiPage >> writeIn: anExport [
	images := OrderedCollection new.
	problems := OrderedCollection new.
	previews := OrderedCollection new.
	markdown := String streamContents: 
					[:aStream |
					lepiterPage acceptVisitor: (LeGitHubWikiPageWriter
								export: anExport
								page: self
								stream: aStream)]
]
