"
I stand for a preview that cannot be drawn, and say why (no page has begun, the page is not recorded, an empty path).
"
Class {
	#name : 'GtPdfwNoPagePreview',
	#superclass : 'Object',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwNoPagePreview class >> reason: aString [
	^self new setReason: aString
]

{ #category : 'views' }
GtPdfwNoPagePreview >> gtPreviewFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Preview';
		question: 'What does this page look like, drawn from its commands?';
		priority: 10;
		text: [reason asRopedText]
]

{ #category : 'printing' }
GtPdfwNoPagePreview >> printOn: aStream [
	aStream
		nextPutAll: 'no page preview: ';
		nextPutAll: reason
]

{ #category : 'accessing' }
GtPdfwNoPagePreview >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfwNoPagePreview >> setReason: aString [
	reason := aString
]
