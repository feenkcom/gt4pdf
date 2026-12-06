"
I am the kind of a numbered list starting at a number: markers are n followed by a full stop.
"
Class {
	#name : 'GtPdfwNumberedListKind',
	#superclass : 'GtPdfwListKind',
	#instVars : [
		'start'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwNumberedListKind class >> start: anInteger [
	^self new setStart: anInteger
]

{ #category : 'accessing' }
GtPdfwNumberedListKind >> description [
	^'numbered list from ' , start printString
]

{ #category : 'accessing' }
GtPdfwNumberedListKind >> markerAt: anIndex style: aStyle [
	^(start + anIndex - 1) printString , '.'
]

{ #category : 'initialization' }
GtPdfwNumberedListKind >> setStart: anInteger [
	start := anInteger
]

{ #category : 'accessing' }
GtPdfwNumberedListKind >> start [
	^start
]
