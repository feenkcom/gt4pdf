"
I stand for the text of a character code that the font does not map, neither through its /ToUnicode CMap nor through its encoding. I am not present, give way to the next text map in or:of:, and let a shown character take its text and origin from its glyph.
"
Class {
	#name : 'GtPdfiNoCodeText',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'agreement' }
GtPdfiNoCodeText >> addAgreementWith: aString unit: anExpectedUnit to: anAgreement [
]

{ #category : 'views' }
GtPdfiNoCodeText >> gtDescriptionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'The font gives this code no text: neither its /ToUnicode CMap nor its encoding maps it (INSTRUCTIONS §7.8).'
		on: aView
		title: 'Description'
		priority: 10)
		question: 'Why does the font give this code no text?';
		yourself
]

{ #category : 'testing' }
GtPdfiNoCodeText >> isPresent [
	^false
]

{ #category : 'text maps' }
GtPdfiNoCodeText >> or: aTextMap of: aCode [
	^aTextMap textOf: aCode
]

{ #category : 'shown characters' }
GtPdfiNoCodeText >> originFor: aShownCharacter [
	^aShownCharacter glyphTextOrigin
]

{ #category : 'printing' }
GtPdfiNoCodeText >> printOn: aStream [
	aStream nextPutAll: 'no text from the font'
]

{ #category : 'shown characters' }
GtPdfiNoCodeText >> textFor: aShownCharacter [
	^aShownCharacter glyphText
]
