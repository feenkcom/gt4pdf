"
I am an abstract font of a document, built from a font dictionary of the object table; document:object: answers a GtPdfiType0Font or a GtPdfiSimpleFont by /Subtype. Subclasses (simple, Type0 and CID fonts) provide the codespace that splits shown strings into codes, the text map from codes to text and the widths used to advance the text. My views show the pages using me and the glyphs rendered with me.
"
Class {
	#name : 'GtPdfiFont',
	#superclass : 'Object',
	#instVars : [
		'document',
		'object',
		'textMap'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFont class >> document: aDocument object: anObject [
	"The PDF /Subtype decides the font family"
	((anObject value at: 'Subtype') isName: 'Type0')
		ifTrue: [^GtPdfiType0Font new setDocument: aDocument object: anObject].
	^GtPdfiSimpleFont new setDocument: aDocument object: anObject
]

{ #category : 'testing' }
GtPdfiFont class >> isCIDFontObject: anObject [
	^((anObject value at: 'Subtype') isName: 'CIDFontType0')
		or: [(anObject value at: 'Subtype') isName: 'CIDFontType2']
]

{ #category : 'findings' }
GtPdfiFont >> addFindingsTo: aDocument [
]

{ #category : 'querying' }
GtPdfiFont >> addUsedObjectsTo: aSet [
	aSet add: object
]

{ #category : 'accessing' }
GtPdfiFont >> baseFont [
	^(self dictionary at: 'BaseFont') nameOr: ''
]

{ #category : 'content' }
GtPdfiFont >> codespace [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiFont >> descendantFonts [
	^#()
]

{ #category : 'accessing' }
GtPdfiFont >> descriptor [
	^self dictionary resolvedAt: 'FontDescriptor'
]

{ #category : 'accessing' }
GtPdfiFont >> dictionary [
	^object value dictionaryOrEmpty
]

{ #category : 'accessing' }
GtPdfiFont >> document [
	^document
]

{ #category : 'accessing' }
GtPdfiFont >> encoding [
	^(self dictionary at: 'Encoding') shortDescription
]

{ #category : 'attribution' }
GtPdfiFont >> glyphUses [
	"Code (as hex) -> unicode of the backend glyph, with the number of times it was rendered"
	| uses |
	uses := Dictionary new.
	document pages do: [:each | each rendering addGlyphUsesOf: self to: uses].
	^uses
]

{ #category : 'views' }
GtPdfiFont >> gtCodespaceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Codespace';
		question: 'How many bytes does each character code of this font take?';
		priority: 30;
		object: [self codespace];
		view: #gtRangesFor:
]

{ #category : 'views' }
GtPdfiFont >> gtGlyphsUsedFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Glyphs used';
		question: 'Which codes of this font did the backend render, as which characters, and how often?';
		priority: 35;
		items: 
				[(self glyphUses associations
					asSortedCollection: [:a :b | a key key <= b key key]) asArray];
		column: 'Code'
			text: [:each | each key key]
			width: 120;
		column: 'Unicode'
			text: [:each | GtPdfiViewSupport unicodeText: each key value]
			width: 140;
		column: 'Count' text: [:each | each value printString]
]

{ #category : 'views' }
GtPdfiFont >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Subtype' -> self subtype.
			'Base font' -> self baseFont.
			'Encoding' -> self encoding.
			'Embedded' -> self isEmbedded.
			'Object' -> object.
			'Font descriptor' -> self descriptor.
			'Type0 parent' -> self parentDescription.
			'Descendant fonts' -> self descendantFonts}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What type of font is this, which base font and encoding does it use, and is it embedded?';
		yourself
]

{ #category : 'views' }
GtPdfiFont >> gtTextMapFor: aView [
	<gtView>
	^(aView forward)
		title: 'Text map';
		question: 'Which text does this font give each character code, and where does each mapping come from?';
		priority: 32;
		object: [textMap];
		view: #gtCodeTextsFor:
]

{ #category : 'views' }
GtPdfiFont >> gtUsedByFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		pages: [self usingPages]
		on: aView
		title: 'Used by'
		priority: 20)
		question: 'Which pages use this font?';
		yourself
]

{ #category : 'views' }
GtPdfiFont >> gtWidthsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Widths';
		question: 'Which glyph width does this font declare for each code?';
		priority: 35;
		items: [self widthRows];
		column: 'Code'
			text: [:each | each key]
			width: 120;
		column: 'Width (1/1000 em)' text: [:each | each value printString]
]

{ #category : 'testing' }
GtPdfiFont >> isEmbedded [
	^#('FontFile' 'FontFile2' 'FontFile3')
		anySatisfy: [:each | self descriptor includesKey: each]
]

{ #category : 'testing' }
GtPdfiFont >> isMissing [
	^false
]

{ #category : 'text map' }
GtPdfiFont >> newTextMap [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiFont >> object [
	^object
]

{ #category : 'accessing' }
GtPdfiFont >> parentDescription [
	^''
]

{ #category : 'printing' }
GtPdfiFont >> printOn: aStream [
	aStream
		nextPutAll: self subtype;
		nextPutAll: ' font ';
		nextPutAll: self baseFont;
		nextPutAll: ' (object ';
		print: object number;
		nextPut: $)
]

{ #category : 'content' }
GtPdfiFont >> reportUnresolvedFor: anOperation to: anInterpreter [
]

{ #category : 'initialization' }
GtPdfiFont >> setDocument: aDocument object: anObject [
	document := aDocument.
	object := anObject.
	textMap := self newTextMap
]

{ #category : 'accessing' }
GtPdfiFont >> subtype [
	^(self dictionary at: 'Subtype') nameOr: ''
]

{ #category : 'accessing' }
GtPdfiFont >> textMap [
	^textMap
]

{ #category : 'content' }
GtPdfiFont >> textSpaceWidthOf: aCode ifUnknown: aBlock [
	^self subclassResponsibility
]

{ #category : 'text map' }
GtPdfiFont >> toUnicodeTextMap [
	^(self dictionary resolvedAt: 'ToUnicode') toUnicodeTextMap
]

{ #category : 'querying' }
GtPdfiFont >> usingPages [
	^document pagesUsing: object
]

{ #category : 'views' }
GtPdfiFont >> widthRows [
	^#()
]
