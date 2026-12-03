"
I am one expected glyph unit whose text from the font differs from the text the backend reports for it. I answer both texts, the code in hex and the operation that shows the glyph.
"
Class {
	#name : 'GtPdfiTextMismatch',
	#superclass : 'Object',
	#instVars : [
		'unit',
		'fontText',
		'backendText'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiTextMismatch class >> unit: anExpectedUnit fontText: aString backendText: anotherString [
	^self new
		setUnit: anExpectedUnit
		fontText: aString
		backendText: anotherString
]

{ #category : 'accessing' }
GtPdfiTextMismatch >> backendText [
	^backendText
]

{ #category : 'accessing' }
GtPdfiTextMismatch >> codeHex [
	^unit codeHex
]

{ #category : 'accessing' }
GtPdfiTextMismatch >> fontText [
	^fontText
]

{ #category : 'views' }
GtPdfiTextMismatch >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Operation' -> self operation.
			'Code' -> self codeHex.
			'Font text' -> (GtPdfiTextEncodings unicodeDescriptionOf: fontText).
			'Backend text' -> (GtPdfiTextEncodings unicodeDescriptionOf: backendText)}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which operation and code get a different text from the font than from the backend?';
		yourself
]

{ #category : 'accessing' }
GtPdfiTextMismatch >> operation [
	^unit owner
]

{ #category : 'printing' }
GtPdfiTextMismatch >> printOn: aStream [
	aStream
		nextPutAll: self codeHex;
		nextPutAll: ': font ';
		nextPutAll: fontText;
		nextPutAll: ', backend ';
		nextPutAll: backendText
]

{ #category : 'initialization' }
GtPdfiTextMismatch >> setUnit: anExpectedUnit fontText: aString backendText: anotherString [
	unit := anExpectedUnit.
	fontText := aString.
	backendText := anotherString
]

{ #category : 'accessing' }
GtPdfiTextMismatch >> unit [
	^unit
]
