"
I walk the objects of a document from its trailer, giving each dictionary its /Type or the type implied by the key that leads to it, and record what I find in a GtPdfsDocumentUsage. Objects I do not reach from the trailer are walked without a type.
"
Class {
	#name : 'GtPdfsObjectWalk',
	#superclass : 'Object',
	#instVars : [
		'usage',
		'visited',
		'impliedTypes',
		'subtypeKeys'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsObjectWalk class >> impliedTypes [
	"The type of a dictionary without /Type, implied by the key that leads to it: 'Type Key' for an entry, 'Type *' for any entry of a map such as the fonts of a resource dictionary"
	^Dictionary newFrom: 
			{'Trailer Root' -> 'Catalog'.
			'Trailer Info' -> 'Info'.
			'Trailer Encrypt' -> 'Encrypt'.
			'Catalog Pages' -> 'Pages'.
			'Catalog Outlines' -> 'Outlines'.
			'Catalog Names' -> 'Names'.
			'Catalog ViewerPreferences' -> 'ViewerPreferences'.
			'Catalog PageLabels' -> 'NumberTree'.
			'Catalog AcroForm' -> 'AcroForm'.
			'Catalog Metadata' -> 'Metadata'.
			'Catalog OutputIntents' -> 'OutputIntent'.
			'Catalog StructTreeRoot' -> 'StructTreeRoot'.
			'Catalog MarkInfo' -> 'MarkInfo'.
			'Catalog OCProperties' -> 'OCProperties'.
			'Catalog OpenAction' -> 'Action'.
			'Catalog URI' -> 'URI'.
			'Pages Kids' -> 'Page'.
			'Pages Resources' -> 'Resources'.
			'Page Resources' -> 'Resources'.
			'Page Annots' -> 'Annot'.
			'Page Group' -> 'Group'.
			'Resources ExtGState' -> 'ExtGState map'.
			'Resources ColorSpace' -> 'ColorSpace map'.
			'Resources Pattern' -> 'Pattern map'.
			'Resources Shading' -> 'Shading map'.
			'Resources XObject' -> 'XObject map'.
			'Resources Font' -> 'Font map'.
			'Resources Properties' -> 'Properties map'.
			'ExtGState map *' -> 'ExtGState'.
			'Pattern map *' -> 'Pattern'.
			'Shading map *' -> 'Shading'.
			'XObject map *' -> 'XObject'.
			'Font map *' -> 'Font'.
			'Properties map *' -> 'Properties'.
			'Font FontDescriptor' -> 'FontDescriptor'.
			'Font DescendantFonts' -> 'Font'.
			'Font Encoding' -> 'Encoding'.
			'Font Resources' -> 'Resources'.
			'Font CIDSystemInfo' -> 'CIDSystemInfo'.
			'FontDescriptor FontFile' -> 'FontFile'.
			'FontDescriptor FontFile2' -> 'FontFile'.
			'FontDescriptor FontFile3' -> 'FontFile'.
			'XObject Resources' -> 'Resources'.
			'XObject Group' -> 'Group'.
			'XObject SMask' -> 'XObject'.
			'Pattern Resources' -> 'Resources'.
			'Pattern Shading' -> 'Shading'.
			'Pattern ExtGState' -> 'ExtGState'.
			'ExtGState SMask' -> 'Mask'.
			'Mask G' -> 'XObject'.
			'Annot A' -> 'Action'.
			'Annot AP' -> 'Appearance'.
			'Appearance *' -> 'XObject'.
			'Annot Popup' -> 'Annot'.
			'Action Next' -> 'Action'.
			'Outlines First' -> 'OutlineItem'.
			'Outlines Last' -> 'OutlineItem'.
			'OutlineItem First' -> 'OutlineItem'.
			'OutlineItem Last' -> 'OutlineItem'.
			'OutlineItem Next' -> 'OutlineItem'.
			'OutlineItem Prev' -> 'OutlineItem'.
			'OutlineItem A' -> 'Action'.
			'OutputIntent DestOutputProfile' -> 'ICCProfile'.
			'NumberTree Nums' -> 'PageLabel'.
			'NumberTree Kids' -> 'NumberTree'.
			'Names Dests' -> 'NameTree'.
			'NameTree Kids' -> 'NameTree'.
			'OCProperties OCGs' -> 'OCG'.
			'StructTreeRoot K' -> 'StructElem'.
			'StructElem K' -> 'StructElem'}
]

{ #category : 'accessing' }
GtPdfsObjectWalk class >> subtypeKeys [
	"Most dictionaries name their subtype with /Subtype; these use /S"
	^Dictionary newFrom: 
			{'Action' -> 'S'.
			'Group' -> 'S'.
			'OutputIntent' -> 'S'.
			'Mask' -> 'S'}
]

{ #category : 'instance creation' }
GtPdfsObjectWalk class >> usage: aDocumentUsage [
	^self new setUsage: aDocumentUsage
]

{ #category : 'walking' }
GtPdfsObjectWalk >> addColorSpacesOf: aValue type: aString [
	"PDF 32000-1 §7.8.3: the /ColorSpace entry of a resource dictionary maps names to colour spaces; elsewhere it is a colour space"
	aString = 'Resources'
		ifTrue: 
			[aValue resolved dictionaryOrEmpty associations
				do: [:each | usage addColorSpace: each value]]
		ifFalse: [usage addColorSpace: aValue]
]

{ #category : 'walking' }
GtPdfsObjectWalk >> addEntriesOf: aDictionary type: aString [
	aDictionary associations do: 
			[:each |
			| key |
			key := each key nameOr: ''.
			usage addKey: key inType: aString.
			usage
				addValue: (each value resolved nameOr: '')
				ofKey: key
				inType: aString.
			key = 'Filter' ifTrue: [usage addFilterValue: each value].
			key = 'DecodeParms' ifTrue: [usage addPredictorsOf: each value].
			key = 'ColorSpace'
				ifTrue: [self addColorSpacesOf: each value type: aString]]
]

{ #category : 'private' }
GtPdfsObjectWalk >> childTypeOf: aKey in: aString [
	^impliedTypes at: aString , ' ' , aKey
		ifAbsent: [impliedTypes at: aString , ' *' ifAbsent: ['']]
]

{ #category : 'private' }
GtPdfsObjectWalk >> isDestination: anArray [
	"PDF 32000-1 §12.3.2.2, Table 151: an explicit destination is a page, as a reference or a page number, followed by the name of one of the eight destination types"
	| items |
	items := anArray items.
	^items size >= 2 and: 
			[((items first integerOr: -1) >= 0
				or: [items first referencedObject isMissing not]) and: 
						[#('XYZ' 'Fit' 'FitH' 'FitV' 'FitR' 'FitB' 'FitBH' 'FitBV')
							includes: ((items at: 2) nameOr: '')]]
]

{ #category : 'initialization' }
GtPdfsObjectWalk >> setUsage: aDocumentUsage [
	usage := aDocumentUsage.
	visited := IdentitySet new.
	impliedTypes := self class impliedTypes.
	subtypeKeys := self class subtypeKeys
]

{ #category : 'private' }
GtPdfsObjectWalk >> typeOf: aDictionary implied: aString [
	^(aDictionary at: 'Type') resolved nameOr: aString
]

{ #category : 'walking' }
GtPdfsObjectWalk >> visitArray: anArray type: aString [
	(self isDestination: anArray)
		ifTrue: 
			[usage addDestinationType: ((anArray items at: 2) resolved nameOr: '')].
	anArray items do: [:each | each pdfsWalk: self type: aString]
]

{ #category : 'walking' }
GtPdfsObjectWalk >> visitDictionary: aDictionary type: aString [
	self walkDictionary: aDictionary
		type: (self typeOf: aDictionary implied: aString)
]

{ #category : 'walking' }
GtPdfsObjectWalk >> visitObject: anIndirectObject type: aString [
	(visited includes: anIndirectObject) ifTrue: [^self].
	visited add: anIndirectObject.
	anIndirectObject value pdfsWalk: self type: aString
]

{ #category : 'walking' }
GtPdfsObjectWalk >> visitReference: aReference type: aString [
	self visitObject: aReference referencedObject type: aString
]

{ #category : 'walking' }
GtPdfsObjectWalk >> visitStream: aStream type: aString [
	| type |
	type := self typeOf: aStream dictionary implied: aString.
	self addEntriesOf: aStream dictionary type: 'Stream'.
	type = 'Metadata'
		ifTrue: 
			[usage
				addMetadata: (aStream
						decodedOr: (GtPdfiDecodedStream bytes: #[] name: 'undecoded metadata'))
							bytes asString].
	self walkDictionary: aStream dictionary type: type
]

{ #category : 'walking' }
GtPdfsObjectWalk >> walkDictionary: aDictionary type: aString [
	usage addType: aString
		subtype: ((aDictionary at: (subtypeKeys at: aString ifAbsent: ['Subtype']))
				resolved nameOr: '').
	self addEntriesOf: aDictionary type: aString.
	aDictionary associations do: 
			[:each |
			each value pdfsWalk: self
				type: (self childTypeOf: (each key nameOr: '') in: aString)]
]

{ #category : 'walking' }
GtPdfsObjectWalk >> walkDocument: aDocument [
	"Typed from the trailer first, so that implied types are known; then every object not reached that way"
	self walkDictionary: aDocument trailer dictionary type: 'Trailer'.
	aDocument objects do: [:each | self visitObject: each type: '']
]
