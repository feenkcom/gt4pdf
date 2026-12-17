"
I am a limitation of the support of a feature: a short text and the methods that implement the limit.
"
Class {
	#name : 'GtPdfsLimitation',
	#superclass : 'Object',
	#instVars : [
		'text',
		'sources'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsLimitation class >> text: aString source: aCodeReference [
	^self text: aString sources: (Array with: aCodeReference)
]

{ #category : 'instance creation' }
GtPdfsLimitation class >> text: aString sources: aCollection [
	^self new setText: aString sources: aCollection
]

{ #category : 'views' }
GtPdfsLimitation >> gtSourcesFor: aView [
	<gtView>
	^(aView list)
		title: 'Sources';
		question: 'Which code sets this limit?';
		priority: 10;
		items: [sources];
		itemText: [:each | each description];
		send: [:each | each spawnTarget]
]

{ #category : 'printing' }
GtPdfsLimitation >> printOn: aStream [
	aStream nextPutAll: text
]

{ #category : 'initialization' }
GtPdfsLimitation >> setText: aString sources: aCollection [
	text := aString.
	sources := GtPdfsCodeReference sorted: aCollection
]

{ #category : 'accessing' }
GtPdfsLimitation >> sources [
	^sources
]

{ #category : 'accessing' }
GtPdfsLimitation >> sourcesText [
	^', ' join: (sources collect: [:each | each description])
]

{ #category : 'accessing' }
GtPdfsLimitation >> text [
	^text
]
