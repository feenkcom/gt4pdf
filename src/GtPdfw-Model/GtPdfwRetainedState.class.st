"
I count, per kind, what a document writer keeps in memory while it writes, to show that writing streams.
"
Class {
	#name : 'GtPdfwRetainedState',
	#superclass : 'Object',
	#instVars : [
		'counts'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwRetainedState class >> counts: aCollectionOfAssociations [
	^self new setCounts: aCollectionOfAssociations asArray
]

{ #category : 'accessing' }
GtPdfwRetainedState >> countOf: aString [
	^(counts detect: [:each | each key = aString]) value
]

{ #category : 'accessing' }
GtPdfwRetainedState >> counts [
	^counts
]

{ #category : 'views' }
GtPdfwRetainedState >> gtCountsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Counts';
		question: 'How many of each kind of thing does the writer keep in memory?';
		priority: 10;
		items: [counts];
		column: 'Kind' text: [:each | each key];
		column: 'Count'
			text: [:each | each value]
			width: 80
]

{ #category : 'printing' }
GtPdfwRetainedState >> printOn: aStream [
	aStream nextPutAll: 'retained state: '.
	counts do: 
			[:each |
			aStream
				nextPutAll: each key;
				space;
				print: each value]
		separatedBy: [aStream nextPutAll: ', ']
]

{ #category : 'initialization' }
GtPdfwRetainedState >> setCounts: anArray [
	counts := anArray
]
