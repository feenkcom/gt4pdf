"
I am the preview of one example on a wiki page: how its view was exported and the Markdown written for it.
"
Class {
	#name : 'LeGitHubWikiPreview',
	#superclass : 'Object',
	#instVars : [
		'name',
		'exportedView',
		'markdown'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiPreview class >> name: aString exportedView: anExportedView markdown: aMarkdownString [
	^self new
		setName: aString
		exportedView: anExportedView
		markdown: aMarkdownString
]

{ #category : 'accessing' }
LeGitHubWikiPreview >> exportedView [
	^exportedView
]

{ #category : 'views' }
LeGitHubWikiPreview >> gtContentFor: aView [
	<gtView>
	^(aView forward)
		title: 'Content';
		question: 'Which content of the view is exported?';
		priority: 20;
		object: [exportedView];
		view: #gtContentFor:
]

{ #category : 'views' }
LeGitHubWikiPreview >> gtMarkdownFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Markdown';
		question: 'Which Markdown does the wiki show for this preview?';
		priority: 10;
		text: [markdown asRopedText glamorousCodeFont]
]

{ #category : 'accessing' }
LeGitHubWikiPreview >> markdown [
	^markdown
]

{ #category : 'accessing' }
LeGitHubWikiPreview >> name [
	"The example, as the page names it"
	^name
]

{ #category : 'printing' }
LeGitHubWikiPreview >> printOn: aStream [
	aStream
		nextPutAll: name;
		nextPutAll: ': ';
		nextPutAll: exportedView description
]

{ #category : 'initialization' }
LeGitHubWikiPreview >> setName: aString exportedView: anExportedView markdown: aMarkdownString [
	name := aString.
	exportedView := anExportedView.
	markdown := aMarkdownString
]
