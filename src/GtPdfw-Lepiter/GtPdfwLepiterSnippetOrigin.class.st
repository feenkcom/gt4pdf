"
I am the origin of a block made from a Lepiter snippet: the snippet and its page. The commands laid out from the block have a GtPdfwBlockOrigin, which asks me for their description and summary, so that they keep the snippet and the page too; figure commands have me directly.
"
Class {
	#name : 'GtPdfwLepiterSnippetOrigin',
	#superclass : 'GtPdfwOrigin',
	#instVars : [
		'snippet',
		'page'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterSnippetOrigin class >> snippet: aLeSnippet page: aLePage [
	"WRITER.md §W11.3: the origin of a block made from a snippet"
	^self new setSnippet: aLeSnippet page: aLePage
]

{ #category : 'views' }
GtPdfwLepiterSnippetOrigin >> chainEntries [
	^super chainEntries , self sourceChainEntries
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> description [
	"The page first, so that a cut cell still names it"
	^'page ' , (GtPdfwDescriptionText quoted: page title) , ', snippet '
		, snippet uidString
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> descriptionOfBlock: aFlowBlock line: anIndex [
	^self description , ', ' , (aFlowBlock descriptionAtLine: anIndex)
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
GtPdfwLepiterSnippetOrigin >> sourceChainEntries [
	^
	{
	{'snippet'.
	snippet uidString.
	snippet}.

	{'page'.
	page title.
	page}}
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> summary [
	"WRITER.md §W6.7: refers to no snippet or page"
	^self summaryOfKind: 'snippet' description: self description
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> summaryOfBlock: aFlowBlock line: anIndex [
	"WRITER.md §W11.3: the commands of a block made from a snippet keep the snippet in their summary"
	^self summaryOfKind: aFlowBlock kindName
		description: (self descriptionOfBlock: aFlowBlock line: anIndex)
]

{ #category : 'accessing' }
GtPdfwLepiterSnippetOrigin >> summaryOfKind: aString description: anotherString [
	^GtPdfwLepiterOriginSummary
		kind: aString
		description: anotherString
		snippetUid: snippet uidString
		pageUid: page uid asString
		pageTitle: page title
]
