"
I am one entry of the table of contents: a title, a level and a destination name.
"
Class {
	#name : 'GtPdfwTableOfContentsEntry',
	#superclass : 'Object',
	#instVars : [
		'title',
		'level',
		'destinationName'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTableOfContentsEntry class >> title: aString level: anInteger destinationName: aName [
	^self new setTitle: aString level: anInteger destinationName: aName
]

{ #category : 'accessing' }
GtPdfwTableOfContentsEntry >> destinationName [
	^destinationName
]

{ #category : 'accessing' }
GtPdfwTableOfContentsEntry >> level [
	^level
]

{ #category : 'printing' }
GtPdfwTableOfContentsEntry >> printOn: aStream [
	aStream
		print: level;
		space;
		nextPutAll: (GtPdfwDescriptionText quoted: title);
		nextPutAll: ' to ';
		nextPutAll: (GtPdfwDescriptionText quoted: destinationName)
]

{ #category : 'initialization' }
GtPdfwTableOfContentsEntry >> setTitle: aString level: anInteger destinationName: aName [
	title := aString.
	level := anInteger.
	destinationName := aName
]

{ #category : 'accessing' }
GtPdfwTableOfContentsEntry >> title [
	^title
]
