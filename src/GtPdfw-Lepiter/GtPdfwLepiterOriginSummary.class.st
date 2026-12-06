"
I summarise a Lepiter origin with the snippet uid, the page uid and the page title, without referring to them.
"
Class {
	#name : 'GtPdfwLepiterOriginSummary',
	#superclass : 'GtPdfwOriginSummary',
	#instVars : [
		'snippetUid',
		'pageUid',
		'pageTitle'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterOriginSummary class >> kind: aString description: aDescription snippetUid: aSnippetUidString pageUid: aPageUidString pageTitle: aTitle [
	^self new
		setKind: aString
		description: aDescription
		snippetUid: aSnippetUidString
		pageUid: aPageUidString
		pageTitle: aTitle
]

{ #category : 'views' }
GtPdfwLepiterOriginSummary >> gtPageFor: aView [
	<gtView>
	^self
		lookedUp: 
			[LeDatabasesRegistry defaultLogicalDatabase
				pageWithID: (UUID fromString: pageUid)
				ifAbsent: [KeyNotFound signalFor: pageUid]]
		title: 'Page'
		question: 'Which Lepiter page did this come from?'
		priority: 25
		notFound: 'the page ' , (GtPdfwDescriptionText quoted: pageTitle) , ' ('
				, pageUid , ')'
		on: aView
]

{ #category : 'views' }
GtPdfwLepiterOriginSummary >> gtSnippetFor: aView [
	"WRITER.md §W13: the snippet is looked up by its uid in the registered databases"
	<gtView>
	^self
		lookedUp: 
			[LeDatabasesRegistry defaultLogicalDatabase
				snippetWithUID: (LeUID new uidString: snippetUid)]
		title: 'Snippet'
		question: 'Which Lepiter snippet did this come from?'
		priority: 20
		notFound: 'snippet ' , snippetUid , ' of the page '
				, (GtPdfwDescriptionText quoted: pageTitle)
		on: aView
]

{ #category : 'views' }
GtPdfwLepiterOriginSummary >> lookedUp: aBlock title: aTitle question: aQuestion priority: aNumber notFound: aString on: aView [
	"A snippet or page of a database that is not registered is not found: then the view says so"
	^
	[| found |
	found := aBlock value.
	(aView forward)
		title: aTitle;
		question: aQuestion;
		priority: aNumber;
		object: [found];
		view: #gtLiveFor:]
			on: Error
			do: 
				[:anError |
				(aView textEditor)
					title: aTitle;
					question: aQuestion;
					priority: aNumber;
					text: ['Not found in the registered Lepiter databases: ' , aString]]
]

{ #category : 'accessing' }
GtPdfwLepiterOriginSummary >> pageTitle [
	^pageTitle
]

{ #category : 'accessing' }
GtPdfwLepiterOriginSummary >> pageUid [
	^pageUid
]

{ #category : 'initialization' }
GtPdfwLepiterOriginSummary >> setKind: aString description: aDescription snippetUid: aSnippetUidString pageUid: aPageUidString pageTitle: aTitle [
	self setKind: aString description: aDescription.
	snippetUid := aSnippetUidString.
	pageUid := aPageUidString.
	pageTitle := aTitle
]

{ #category : 'accessing' }
GtPdfwLepiterOriginSummary >> snippetUid [
	^snippetUid
]
