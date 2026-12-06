"
I record the pages of an interval of page indexes.
"
Class {
	#name : 'GtPdfwRecordPages',
	#superclass : 'GtPdfwRecordingPolicy',
	#instVars : [
		'pages'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwRecordPages class >> pages: anInterval [
	^self new setPages: anInterval
]

{ #category : 'printing' }
GtPdfwRecordPages >> description [
	^'record pages ' , pages first printString , ' to '
		, pages last printString
]

{ #category : 'accessing' }
GtPdfwRecordPages >> pages [
	^pages
]

{ #category : 'testing' }
GtPdfwRecordPages >> recordsPageIndex: anInteger [
	^pages includes: anInteger
]

{ #category : 'initialization' }
GtPdfwRecordPages >> setPages: anInterval [
	pages := anInterval
]
