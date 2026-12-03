"
I compare, for every matched glyph unit of a document whose font gives its code a text, that text with the text the backend reports for the matched glyph. I count the comparisons and collect a GtPdfiTextMismatch for each difference.
"
Class {
	#name : 'GtPdfiTextAgreement',
	#superclass : 'Object',
	#instVars : [
		'document',
		'compared',
		'mismatches'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiTextAgreement class >> document: aDocument [
	^self new setDocument: aDocument
]

{ #category : 'initialization' }
GtPdfiTextAgreement >> addComparisonOf: aString with: anotherString unit: anExpectedUnit [
	compared := compared + 1.
	aString = anotherString
		ifFalse: 
			[mismatches add: (GtPdfiTextMismatch
						unit: anExpectedUnit
						fontText: aString
						backendText: anotherString)]
]

{ #category : 'accessing' }
GtPdfiTextAgreement >> compared [
	^compared
]

{ #category : 'accessing' }
GtPdfiTextAgreement >> document [
	^document
]

{ #category : 'views' }
GtPdfiTextAgreement >> gtMismatchesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Mismatches';
		question: 'Which glyph codes get a different text from the font than from the backend?';
		priority: 20;
		items: [self mismatches];
		column: 'Operation'
			text: [:each | each operation printString]
			width: 260;
		column: 'Code'
			text: [:each | each codeHex]
			width: 80;
		column: 'Font text'
			text: [:each | GtPdfiTextEncodings unicodeDescriptionOf: each fontText]
			width: 160;
		column: 'Backend text'
			text: [:each | GtPdfiTextEncodings unicodeDescriptionOf: each backendText]
]

{ #category : 'views' }
GtPdfiTextAgreement >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Document' -> document.
			'Compared' -> compared.
			'Mismatches' -> mismatches size}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'How many glyph texts were compared between the fonts and the backend, and how many of them disagree?';
		yourself
]

{ #category : 'accessing' }
GtPdfiTextAgreement >> mismatches [
	^mismatches asArray
]

{ #category : 'printing' }
GtPdfiTextAgreement >> printOn: aStream [
	aStream
		nextPutAll: 'text agreement: ';
		print: compared;
		nextPutAll: ' compared, ';
		print: mismatches size;
		nextPutAll: ' mismatches'
]

{ #category : 'initialization' }
GtPdfiTextAgreement >> setDocument: aDocument [
	"INSTRUCTIONS §7.8: every glyph unit matched to a glyph whose font gives its code a text"
	document := aDocument.
	compared := 0.
	mismatches := OrderedCollection new.
	aDocument pages do: 
			[:page |
			page rendering matches
				do: [:each | each expected addTextComparisonOf: each actual to: self]]
]
