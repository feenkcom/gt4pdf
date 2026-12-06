"
I am the origin of a chapter made from a Lepiter page.
"
Class {
	#name : 'GtPdfwLepiterPageOrigin',
	#superclass : 'GtPdfwOrigin',
	#instVars : [
		'page'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterPageOrigin class >> page: aLePage [
	^self new setPage: aLePage
]

{ #category : 'views' }
GtPdfwLepiterPageOrigin >> chainEntries [
	^super chainEntries , 
			{
			{'page'.
			page title.
			page}}
]

{ #category : 'accessing' }
GtPdfwLepiterPageOrigin >> description [
	^'the Lepiter page ' , (GtPdfwDescriptionText quoted: page title)
]

{ #category : 'views' }
GtPdfwLepiterPageOrigin >> gtPageFor: aView [
	<gtView>
	^(aView forward)
		title: 'Page';
		question: 'Which Lepiter page is this chapter made of?';
		priority: 20;
		object: [page];
		view: #gtLiveFor:
]

{ #category : 'accessing' }
GtPdfwLepiterPageOrigin >> page [
	^page
]

{ #category : 'initialization' }
GtPdfwLepiterPageOrigin >> setPage: aLePage [
	page := aLePage
]

{ #category : 'accessing' }
GtPdfwLepiterPageOrigin >> summary [
	^GtPdfwLepiterOriginSummary
		kind: 'page'
		description: self description
		snippetUid: ''
		pageUid: page uid asString
		pageTitle: page title
]
