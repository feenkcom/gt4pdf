"
I am the marker of a list item, right-aligned before the item's text and drawn with its first line.
"
Class {
	#name : 'GtPdfwListMarker',
	#superclass : 'Object',
	#instVars : [
		'text',
		'right'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwListMarker class >> text: aString right: aNumber [
	^self new setText: aString right: aNumber
]

{ #category : 'placing' }
GtPdfwListMarker >> addCommandTo: aCollection baseline: aBaseline style: anInlineStyle origin: anOrigin [
	"WRITER.md §W8.1: right-aligned before the item's text"
	| markerStyle |
	markerStyle := GtPdfwInlineStyle
				face: anInlineStyle face
				size: anInlineStyle fontSize
				color: Color black.
	aCollection add: (markerStyle
				textCommand: text
				at: (right - (markerStyle widthOfString: text)) @ aBaseline
				origin: anOrigin)
]

{ #category : 'printing' }
GtPdfwListMarker >> printOn: aStream [
	aStream
		nextPutAll: 'marker ';
		nextPutAll: (GtPdfwDescriptionText quoted: text)
]

{ #category : 'initialization' }
GtPdfwListMarker >> setText: aString right: aNumber [
	text := aString.
	right := aNumber
]

{ #category : 'accessing' }
GtPdfwListMarker >> text [
	^text
]
