"
I stand for the PDF of the current page when there is none: before the first page, or when the page is not recorded. My view says why.
"
Class {
	#name : 'GtPdfwNoPageExecution',
	#superclass : 'Object',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwNoPageExecution class >> reason: aString [
	^self new setReason: aString
]

{ #category : 'accessing' }
GtPdfwNoPageExecution >> bytes [
	"WRITER.md §W10.2: without a recorded page, the PDF of the current page is this object too"
	^self
]

{ #category : 'views' }
GtPdfwNoPageExecution >> gtReasonFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Page';
		question: 'Why is there no PDF of the current page?';
		priority: 10;
		text: [reason asRopedText]
]

{ #category : 'accessing' }
GtPdfwNoPageExecution >> ifPageExecution: aBlock ifNone: aNoneBlock [
	^aNoneBlock value: self
]

{ #category : 'printing' }
GtPdfwNoPageExecution >> printOn: aStream [
	aStream
		nextPutAll: 'no page execution: ';
		nextPutAll: reason
]

{ #category : 'accessing' }
GtPdfwNoPageExecution >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfwNoPageExecution >> setReason: aString [
	reason := aString
]
