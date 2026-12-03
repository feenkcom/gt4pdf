"
I stand in a document diff for a page number that only one of the two documents has. I keep the existing page and a description saying which document has it, and answer empty change, category and text change descriptions.
"
Class {
	#name : 'GtPdfiMissingPageDiff',
	#superclass : 'Object',
	#instVars : [
		'number',
		'page',
		'description'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMissingPageDiff class >> number: aNumber page: aPage description: aString [
	^self new setNumber: aNumber page: aPage description: aString
]

{ #category : 'printing' }
GtPdfiMissingPageDiff >> categoriesDescription [
	^''
]

{ #category : 'printing' }
GtPdfiMissingPageDiff >> changesDescription [
	^''
]

{ #category : 'views' }
GtPdfiMissingPageDiff >> gtRenderedFor: aView [
	<gtView>
	^(aView forward)
		title: 'Rendered';
		question: 'What does the page that exists in only one of the documents look like?';
		priority: 20;
		object: [page];
		view: #gtRenderedFor:
]

{ #category : 'views' }
GtPdfiMissingPageDiff >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Page' -> number.
			'Status' -> description.
			'Existing page' -> page}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which page exists in only one document, and in which one?';
		yourself
]

{ #category : 'accessing' }
GtPdfiMissingPageDiff >> number [
	^number
]

{ #category : 'printing' }
GtPdfiMissingPageDiff >> operationsDescription [
	^description
]

{ #category : 'accessing' }
GtPdfiMissingPageDiff >> page [
	^page
]

{ #category : 'printing' }
GtPdfiMissingPageDiff >> printOn: aStream [
	aStream
		nextPutAll: 'page ';
		print: number;
		nextPutAll: ': ';
		nextPutAll: description
]

{ #category : 'initialization' }
GtPdfiMissingPageDiff >> setNumber: aNumber page: aPage description: aString [
	number := aNumber.
	page := aPage.
	description := aString
]

{ #category : 'printing' }
GtPdfiMissingPageDiff >> statusDescription [
	^description
]

{ #category : 'printing' }
GtPdfiMissingPageDiff >> textChangesDescription [
	^''
]
