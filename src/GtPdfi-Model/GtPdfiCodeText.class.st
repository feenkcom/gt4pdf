"
I am the text a font's text map gives one code, with the code value and the origin of the mapping (ToUnicode, Differences or a base encoding name). A shown character takes its text and text origin from me; GtPdfiNoCodeText stands for a code without text.
"
Class {
	#name : 'GtPdfiCodeText',
	#superclass : 'Object',
	#instVars : [
		'code',
		'text',
		'origin'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiCodeText class >> code: anInteger text: aString origin: anOriginName [
	^self new setCode: anInteger text: aString origin: anOriginName
]

{ #category : 'agreement' }
GtPdfiCodeText >> addAgreementWith: aString unit: anExpectedUnit to: anAgreement [
	anAgreement addComparisonOf: text with: aString unit: anExpectedUnit
]

{ #category : 'accessing' }
GtPdfiCodeText >> code [
	^code
]

{ #category : 'printing' }
GtPdfiCodeText >> codeDescription [
	^'<'
		, (code
				printPaddedWith: $0
				to: (code < 256 ifTrue: [2] ifFalse: [4])
				base: 16) asLowercase
			, '>'
]

{ #category : 'views' }
GtPdfiCodeText >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Code' -> self codeDescription.
			'Text' -> text.
			'Unicode' -> self unicodeDescription.
			'Origin' -> origin}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which text does this code map to, and which part of the font gives it?';
		yourself
]

{ #category : 'testing' }
GtPdfiCodeText >> isPresent [
	^true
]

{ #category : 'text maps' }
GtPdfiCodeText >> or: aTextMap of: aCode [
	^self
]

{ #category : 'accessing' }
GtPdfiCodeText >> origin [
	^origin
]

{ #category : 'shown characters' }
GtPdfiCodeText >> originFor: aShownCharacter [
	^origin
]

{ #category : 'printing' }
GtPdfiCodeText >> printOn: aStream [
	aStream
		nextPutAll: self codeDescription;
		space;
		nextPutAll: text;
		nextPutAll: ' (';
		nextPutAll: origin;
		nextPut: $)
]

{ #category : 'initialization' }
GtPdfiCodeText >> setCode: anInteger text: aString origin: anOriginName [
	code := anInteger.
	text := aString.
	origin := anOriginName
]

{ #category : 'accessing' }
GtPdfiCodeText >> text [
	^text
]

{ #category : 'shown characters' }
GtPdfiCodeText >> textFor: aShownCharacter [
	^text
]

{ #category : 'printing' }
GtPdfiCodeText >> unicodeDescription [
	^GtPdfiTextEncodings unicodeDescriptionOf: text
]
