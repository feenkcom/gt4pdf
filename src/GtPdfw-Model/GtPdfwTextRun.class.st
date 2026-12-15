"
I am a string drawn in one inline style.
"
Class {
	#name : 'GtPdfwTextRun',
	#superclass : 'GtPdfwInlineRun',
	#instVars : [
		'string',
		'style'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTextRun class >> string: aString style: anInlineStyle [
	^self new setString: aString style: anInlineStyle
]

{ #category : 'layout' }
GtPdfwTextRun >> addSpansTo: aCollection link: aLinkRunOrNoLinkRun [
	aCollection add: (GtPdfwTextSpan run: self link: aLinkRunOrNoLinkRun)
]

{ #category : 'printing' }
GtPdfwTextRun >> printOn: aStream [
	super printOn: aStream.
	aStream
		space;
		print: style
]

{ #category : 'initialization' }
GtPdfwTextRun >> setString: aString style: anInlineStyle [
	string := aString.
	style := anInlineStyle
]

{ #category : 'accessing' }
GtPdfwTextRun >> string [
	^string
]

{ #category : 'accessing' }
GtPdfwTextRun >> style [
	^style
]

{ #category : 'accessing' }
GtPdfwTextRun >> text [
	^string
]

{ #category : 'copying' }
GtPdfwTextRun >> withoutLeadingSpaces [
	^GtPdfwTextRun string: string trimLeft style: style
]
