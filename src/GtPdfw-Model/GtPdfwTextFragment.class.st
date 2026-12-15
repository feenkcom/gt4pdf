"
I am the consecutive characters of one run on a line, with my offset and my width without trailing spaces.
"
Class {
	#name : 'GtPdfwTextFragment',
	#superclass : 'Object',
	#instVars : [
		'span',
		'string',
		'x',
		'trimmedWidth'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTextFragment class >> span: aTextSpan string: aString x: aNumber trimmedWidth: aTrimmedWidth [
	^self new
		setSpan: aTextSpan
		string: aString
		x: aNumber
		trimmedWidth: aTrimmedWidth
]

{ #category : 'printing' }
GtPdfwTextFragment >> printOn: aStream [
	aStream
		nextPutAll: (GtPdfwDescriptionText quoted: string);
		nextPutAll: ' at ';
		nextPutAll: (GtPdfwDescriptionText real: x)
]

{ #category : 'initialization' }
GtPdfwTextFragment >> setSpan: aTextSpan string: aString x: aNumber trimmedWidth: aTrimmedWidth [
	span := aTextSpan.
	string := aString.
	x := aNumber.
	trimmedWidth := aTrimmedWidth
]

{ #category : 'accessing' }
GtPdfwTextFragment >> span [
	^span
]

{ #category : 'accessing' }
GtPdfwTextFragment >> string [
	^string
]

{ #category : 'accessing' }
GtPdfwTextFragment >> trimmedWidth [
	^trimmedWidth
]

{ #category : 'accessing' }
GtPdfwTextFragment >> x [
	^x
]
