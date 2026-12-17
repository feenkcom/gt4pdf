"
I am the features object of a read document: the operators of its pages and of the forms and appearances they draw (and, apart, those of the page contents themselves, which the mutool comparison compares), inline images, object types and subtypes, keys and name values per type, filters, predictors, colour spaces, destinations, file-structure facts and PDF/A conformance. I am computed once per document; every feature asks me whether the document uses it.
"
Class {
	#name : 'GtPdfsDocumentUsage',
	#superclass : 'Object',
	#instVars : [
		'operators',
		'filters',
		'predictors',
		'types',
		'subtypes',
		'entries',
		'values',
		'destinationTypes',
		'fileStructures',
		'conformances',
		'colorSpaces',
		'pageContentOperators'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsDocumentUsage class >> document: aDocument [
	^self new setDocument: aDocument
]

{ #category : 'accessing' }
GtPdfsDocumentUsage class >> inlineImageColorSpaceNames [
	"PDF 32000-1 §8.9.7: the abbreviated colour space names of inline images"
	^Dictionary newFrom: 
			{'G' -> 'DeviceGray'.
			'RGB' -> 'DeviceRGB'.
			'CMYK' -> 'DeviceCMYK'.
			'I' -> 'Indexed'}
]

{ #category : 'accessing' }
GtPdfsDocumentUsage class >> inlineImageFilterNames [
	"PDF 32000-1 §8.9.7: the abbreviated filter names of inline images"
	^Dictionary newFrom: 
			{'AHx' -> 'ASCIIHexDecode'.
			'A85' -> 'ASCII85Decode'.
			'LZW' -> 'LZWDecode'.
			'Fl' -> 'FlateDecode'.
			'RL' -> 'RunLengthDecode'.
			'CCF' -> 'CCITTFaxDecode'.
			'DCT' -> 'DCTDecode'}
]

{ #category : 'accessing' }
GtPdfsDocumentUsage class >> xmpDelimiters [
	^
	{$=.
	$".
	$'.
	$>.
	Character space}
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addColorSpace: aValue [
	"PDF 32000-1 §8.6.3: a colour space is a family name, or an array whose first item is the family name followed by its parameters, which may hold further colour spaces"
	| resolved |
	resolved := aValue resolved.
	colorSpaces add: (resolved nameOr: '').
	resolved items isEmpty
		ifFalse: 
			[colorSpaces add: (resolved items first resolved nameOr: '').
			resolved items allButFirst do: [:each | self addColorSpace: each]]
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addColorSpaceName: aString [
	colorSpaces add: aString
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addContentOf: aPage [
	"The operators of the page contents themselves are also kept apart: the mutool comparison compares only these"
	aPage contentSources do: 
			[:source |
			source allContentSources
				do: [:each | each operations do: [:operation | operation addToPdfsUsage: self]]].
	aPage contents operations
		do: [:operation | pageContentOperators add: operation name]
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addDestinationType: aString [
	destinationTypes add: aString
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addFileStructureOf: aScan [
	aScan xrefSections
		do: [:each | fileStructures add: 'xref ' , each kindName].
	aScan revisions size > 1
		ifTrue: [fileStructures add: 'incremental update'].
	(aScan trailers
		anySatisfy: [:each | each dictionary includesKey: 'XRefStm'])
			ifTrue: [fileStructures add: 'hybrid file'].
	(types includes: 'ObjStm') ifTrue: [fileStructures add: 'object stream'].
	aScan isLinearized ifTrue: [fileStructures add: 'linearization'].
	aScan hasEncryption ifTrue: [fileStructures add: 'encryption']
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addFilterValue: aValue [
	aValue resolved filterItems
		do: [:each | filters add: (each resolved nameOr: '')]
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addInlineImageEntries: aCollection [
	"PDF 32000-1 §8.9.7: BI starts an inline image, ID its data and EI its end"
	operators
		add: 'ID';
		add: 'EI'.
	aCollection do: 
			[:each |
			| key |
			key := each key nameOr: ''.
			(#('F' 'Filter') includes: key)
				ifTrue: 
					[each value filterItems do: 
							[:filter |
							filters add: (self class inlineImageFilterNames at: (filter nameOr: '')
										ifAbsent: [filter nameOr: ''])]].
			(#('CS' 'ColorSpace') includes: key)
				ifTrue: 
					[colorSpaces
						add: (self class inlineImageColorSpaceNames at: (each value nameOr: '')
								ifAbsent: [each value nameOr: ''])].
			(#('DP' 'DecodeParms') includes: key)
				ifTrue: [self addPredictorsOf: each value]]
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addKey: aString inType: aTypeString [
	entries add: aTypeString , ' /' , aString
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addMetadata: aString [
	"ISO 19005-2 §6.6.4: the XMP metadata names the PDF/A part and conformance level in the pdfaid schema"
	| part |
	part := self xmpFirstCharacterOf: 'pdfaid:part' in: aString.
	part isEmpty
		ifFalse: 
			[conformances
				add: part , (self xmpFirstCharacterOf: 'pdfaid:conformance' in: aString) asUppercase]
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addOperator: aString [
	operators add: aString
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addPredictorsOf: aValue [
	"PDF 32000-1 §7.4.4.4: /Predictor 1, the default, means no prediction"
	aValue resolved filterItems
		do: [:each | predictors add: ((each resolved at: 'Predictor') resolved integerOr: 1)]
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addType: aString subtype: anotherString [
	types add: aString.
	subtypes add: aString , ' ' , anotherString
]

{ #category : 'adding' }
GtPdfsDocumentUsage >> addValue: aValueString ofKey: aString inType: aTypeString [
	values add: aTypeString , ' /' , aString , ' /' , aValueString
]

{ #category : 'accessing' }
GtPdfsDocumentUsage >> conformances [
	^conformances
]

{ #category : 'initialization' }
GtPdfsDocumentUsage >> initialize [
	super initialize.
	operators := Set new.
	filters := Set new.
	predictors := Set new.
	types := Set new.
	subtypes := Set new.
	entries := Set new.
	values := Set new.
	destinationTypes := Set new.
	colorSpaces := Set new.
	fileStructures := Set new.
	conformances := Set new.
	pageContentOperators := Set new
]

{ #category : 'initialization' }
GtPdfsDocumentUsage >> setDocument: aDocument [
	"The file structure comes last: whether the file has object streams is known from the types the walk finds"
	aDocument pages do: [:each | self addContentOf: each].
	(GtPdfsObjectWalk usage: self) walkDocument: aDocument.
	self addFileStructureOf: aDocument scan
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesColorSpace: aString [
	^colorSpaces includes: aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesConformancePart: aString level: anotherString [
	^conformances includes: aString , anotherString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesDestinationType: aString [
	^destinationTypes includes: aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesFileStructure: aString [
	^fileStructures includes: aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesFilter: aString [
	^filters includes: aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesKey: aString inType: aTypeString [
	^entries includes: aTypeString , ' /' , aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesOperator: aString [
	^operators includes: aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesOperatorInPageContents: aString [
	^pageContentOperators includes: aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesPredictor: anInteger [
	^predictors includes: anInteger
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesType: aString [
	^types includes: aString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesType: aString subtype: anotherString [
	^subtypes includes: aString , ' ' , anotherString
]

{ #category : 'testing' }
GtPdfsDocumentUsage >> usesValue: aValueString ofKey: aString inType: aTypeString [
	^values includes: aTypeString , ' /' , aString , ' /' , aValueString
]

{ #category : 'private' }
GtPdfsDocumentUsage >> xmpFirstCharacterOf: aName in: aString [
	"The first character after the property name and the delimiters that follow it, both in the attribute form and in the element form of XMP"
	| index |
	index := aString findString: aName startingAt: 1.
	index = 0 ifTrue: [^''].
	index := index + aName size.
	
	[index <= aString size
		and: [self class xmpDelimiters includes: (aString at: index)]]
			whileTrue: [index := index + 1].
	^index <= aString size ifTrue: [(aString at: index) asString] ifFalse: ['']
]
