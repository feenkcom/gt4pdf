"
I am an abstract map from the codes of a font to text. Subclasses read it from a /ToUnicode CMap or a simple font's encoding, combine two maps, or stand for no map; textOf: answers a GtPdfiCodeText or a GtPdfiNoCodeText, and my view lists the mapped codes.
"
Class {
	#name : 'GtPdfiTextMap',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiTextMap >> codeTexts [
	^self subclassResponsibility
]

{ #category : 'combining' }
GtPdfiTextMap >> fallbackTo: aTextMap [
	^GtPdfiFallbackTextMap first: self then: aTextMap
]

{ #category : 'views' }
GtPdfiTextMap >> gtCodeTextsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Text map';
		question: 'Which text does each code map to, and where does each mapping come from?';
		priority: 10;
		items: [self codeTexts];
		column: 'Code'
			text: [:each | each codeDescription]
			width: 80;
		column: 'Text'
			text: [:each | GtPdfiViewSupport oneLine: each text]
			width: 80;
		column: 'Unicode'
			text: [:each | each unicodeDescription]
			width: 160;
		column: 'Origin' text: [:each | each origin]
]

{ #category : 'testing' }
GtPdfiTextMap >> includesCodeValue: anInteger [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiTextMap >> kindName [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiTextMap >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		nextPutAll: ' text map'
]

{ #category : 'accessing' }
GtPdfiTextMap >> textOf: aCode [
	^self subclassResponsibility
]
