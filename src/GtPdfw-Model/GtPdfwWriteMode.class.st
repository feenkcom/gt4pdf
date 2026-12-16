"
I am the abstract write mode of a document: how dictionaries are laid out and whether content streams are compressed, and the options every document written in me follows: the deflater, the header version, the /ID rule and the conformance (WRITER.md §W4.4).
"
Class {
	#name : 'GtPdfwWriteMode',
	#superclass : 'Object',
	#instVars : [
		'deflater',
		'headerVersion',
		'documentIdRule',
		'conformance'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwWriteMode class >> headerVersions [
	^#('1.4' '1.5' '1.6' '1.7' '2.0')
]

{ #category : 'private' }
GtPdfwWriteMode >> checked [
	conformance checkMode: self.
	^self
]

{ #category : 'writing' }
GtPdfwWriteMode >> commentLineFor: aCommand index: anInteger [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwWriteMode >> conformance [
	^conformance
]

{ #category : 'writing' }
GtPdfwWriteMode >> contentEncoding [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwWriteMode >> deflater [
	^deflater
]

{ #category : 'accessing' }
GtPdfwWriteMode >> description [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwWriteMode >> documentIdRule [
	^documentIdRule
]

{ #category : 'writing' }
GtPdfwWriteMode >> flateEncoding [
	^GtPdfwDeflaterEncoding deflater: deflater
]

{ #category : 'views' }
GtPdfwWriteMode >> gtSettingsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Settings';
		question: 'How does this mode write a document: layout, compression, header, /ID and conformance?';
		priority: 10;
		items: 
				[
				{'mode' -> self description.
				'deflater' -> deflater.
				'header version' -> headerVersion.
				'document /ID' -> documentIdRule.
				'conformance' -> conformance}];
		column: 'Setting'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'accessing' }
GtPdfwWriteMode >> headerVersion [
	^headerVersion
]

{ #category : 'initialization' }
GtPdfwWriteMode >> initialize [
	super initialize.
	deflater := GtPdfwSmalltalkDeflater new.
	headerVersion := '1.7'.
	documentIdRule := GtPdfwContentDocumentId new.
	conformance := GtPdfwNoConformance new
]

{ #category : 'printing' }
GtPdfwWriteMode >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwWriteMode >> setConformance: aConformance [
	conformance := aConformance
]

{ #category : 'initialization' }
GtPdfwWriteMode >> setDeflater: aDeflater [
	deflater := aDeflater
]

{ #category : 'initialization' }
GtPdfwWriteMode >> setDocumentIdRule: aDocumentIdRule [
	documentIdRule := aDocumentIdRule
]

{ #category : 'initialization' }
GtPdfwWriteMode >> setHeaderVersion: aString [
	headerVersion := aString
]

{ #category : 'copying' }
GtPdfwWriteMode >> withConformance: aConformance [
	^(self copy setConformance: aConformance) checked
]

{ #category : 'copying' }
GtPdfwWriteMode >> withDeflater: aDeflater [
	"A mode is a value: every option answers a new mode"
	^(self copy setDeflater: aDeflater) checked
]

{ #category : 'copying' }
GtPdfwWriteMode >> withDocumentId: aDocumentIdRule [
	^(self copy setDocumentIdRule: aDocumentIdRule) checked
]

{ #category : 'copying' }
GtPdfwWriteMode >> withHeaderVersion: aString [
	"WRITER.md §W4.4: GtPdfw uses soft masks and constant alpha, which need PDF 1.4"
	(self class headerVersions includes: aString)
		ifFalse: 
			[GtPdfwWriterError
				signal: 'The header version ' , aString printString , ' is not one of '
						, (', ' join: self class headerVersions)].
	^(self copy setHeaderVersion: aString) checked
]

{ #category : 'writing' }
GtPdfwWriteMode >> writeDictionary: aDictionary on: aByteSink [
	self subclassResponsibility
]
