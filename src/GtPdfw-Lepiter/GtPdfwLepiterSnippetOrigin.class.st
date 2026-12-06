"
I am the origin of a block made from a Lepiter snippet, and of the commands laid out from it: the block and line, the snippet and its page.
"
Class {
	#name : 'GtPdfwLepiterSnippetOrigin',
	#superclass : 'GtPdfwBlockOrigin',
	#instVars : [
		'snippet',
		'page'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterSnippetOrigin class >> block: aBlock line: anIndex snippet: aLeSnippet page: aLePage [
	^(self block: aBlock line: anIndex) setSnippet: aLeSnippet page: aLePage
]

{ #category : 'instance creation' }
GtPdfwLepiterSnippetOrigin class >> snippet: aLeSnippet page: aLePage [
	"The origin of a block, before the layout places it"
	^self
		block: GtPdfwNoBlock new
		line: 0
		snippet: aLeSnippet
		page: aLePage
]

{ #category : 'views' }
GtPdfwLepiterSnippetOrigin >> chainEntries [
	^super chainEntries , 
			{
			{'snippet'.
			snippet uidString.
			snippet}.

			{'page'.
			page title.
			page}}
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> description [
	"The page first, so that a cut cell still names it"
	^'page ' , (GtPdfwDescriptionText quoted: page title) , ', snippet '
		, snippet uidString , (block originSuffixAtLine: lineIndex)
]

{ #category : 'layout' }
GtPdfwLepiterSnippetOrigin >> forBlock: aBlock line: anIndex [
	"WRITER.md §W11.3: the commands of a block made from a snippet keep the snippet"
	^GtPdfwLepiterSnippetOrigin
		block: aBlock
		line: anIndex
		snippet: snippet
		page: page
]

{ #category : 'views' }
GtPdfwLepiterSnippetOrigin >> gtPageFor: aView [
	<gtView>
	^(aView forward)
		title: 'Page';
		question: 'Which Lepiter page did this come from?';
		priority: 25;
		object: [page];
		view: #gtLiveFor:
]

{ #category : 'views' }
GtPdfwLepiterSnippetOrigin >> gtSnippetFor: aView [
	<gtView>
	^(aView forward)
		title: 'Snippet';
		question: 'Which Lepiter snippet did this come from?';
		priority: 22;
		object: [snippet];
		view: #gtLiveFor:
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> page [
	^page
]

{ #category : 'initialization' }
GtPdfwLepiterSnippetOrigin >> setSnippet: aLeSnippet page: aLePage [
	snippet := aLeSnippet.
	page := aLePage
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> snippet [
	^snippet
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> summary [
	"WRITER.md §W6.7: refers to no block, snippet or page"
	^GtPdfwLepiterOriginSummary
		kind: block kindName
		description: self description
		snippetUid: snippet uidString
		pageUid: page uid asString
		pageTitle: page title
]
