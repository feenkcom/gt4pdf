"
I add an item to the document outline; I write nothing into the content.
"
Class {
	#name : 'GtPdfwOutlineCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'title',
		'level',
		'destinationName'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwOutlineCommand class >> title: aString level: anInteger destination: aName [
	^self new setTitle: aString level: anInteger destinationName: aName
]

{ #category : 'accessing' }
GtPdfwOutlineCommand >> description [
	^'outline ' , level printString , ' '
		, (GtPdfwDescriptionText quoted: title) , ' to '
		, (GtPdfwDescriptionText quoted: destinationName)
]

{ #category : 'accessing' }
GtPdfwOutlineCommand >> destinationName [
	^destinationName
]

{ #category : 'executing' }
GtPdfwOutlineCommand >> executeOn: aTarget [
	aTarget executeOutline: self
]

{ #category : 'accessing' }
GtPdfwOutlineCommand >> level [
	^level
]

{ #category : 'initialization' }
GtPdfwOutlineCommand >> setTitle: aString level: anInteger destinationName: aName [
	title := aString.
	level := anInteger.
	destinationName := aName
]

{ #category : 'accessing' }
GtPdfwOutlineCommand >> title [
	^title
]
