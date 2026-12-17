"
I am the catalog of the PDF specification, ISO 32000-1 with notes on ISO 32000-2 and ISO 19005-2 for PDF/A-2b: chapters, sections and features. I ask GtPdfsReaderSupport and GtPdfsWriterSupport for the status of every feature when I am built (iso32000), so my views show the support of gt4pdf without running anything.
"
Class {
	#name : 'GtPdfsSpecification',
	#superclass : 'GtPdfsCatalogPart',
	#instVars : [
		'chapters',
		'readerSupport',
		'writerSupport'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> area: aString indicators: aCollection [
	^{GtPdfsAreaFeature area: aString indicatorKeys: aCollection}
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> colorSpaces: aString [
	^aString substrings
		collect: [:each | GtPdfsColorSpaceFeature family: each]
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> destinations: aString [
	^aString substrings
		collect: [:each | GtPdfsDestinationFeature destinationType: each]
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> entries: aString of: aType [
	^aString substrings
		collect: [:each | GtPdfsEntryFeature type: aType key: each]
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> fileStructure: aString [
	^{GtPdfsFileStructureFeature fact: aString}
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> filters: aString [
	^aString substrings collect: [:each | GtPdfsFilterFeature filter: each]
]

{ #category : 'catalog' }
GtPdfsSpecification class >> graphicsChapter [
	^GtPdfsChapter
		number: '8'
		title: 'Graphics'
		sections: 
			{self
				section: '8.4.4'
				title: 'Graphics state operators'
				features: (self operators: 'w J j M d ri i gs q Q cm').
			self
				section: '8.4.5'
				title: 'Graphics state parameter dictionaries'
				features: (self types: 'ExtGState') , (self
								entries: 'LW LC LJ ML D RI OP op OPM Font BG BG2 UCR UCR2 TR TR2 HT FL SM SA BM SMask CA ca AIS TK'
								of: 'ExtGState').
			self
				section: '8.5.2'
				title: 'Path construction'
				features: (self operators: 'm l c v y h re').
			self
				section: '8.5.3'
				title: 'Path painting'
				features: (self operators: 'S s f F f* B B* b b* n').
			self
				section: '8.5.4'
				title: 'Clipping'
				features: (self operators: 'W W*').
			self
				section: '8.6.4'
				title: 'Device colour spaces'
				features: (self colorSpaces: 'DeviceGray DeviceRGB DeviceCMYK').
			self
				section: '8.6.5'
				title: 'CIE-based colour spaces'
				features: (self colorSpaces: 'CalGray CalRGB Lab ICCBased')
						, (self entries: 'N Alternate' of: 'ICCProfile')
				note: self selectedEntries.
			self
				section: '8.6.6'
				title: 'Special colour spaces'
				features: (self colorSpaces: 'Indexed Pattern Separation DeviceN').
			self
				section: '8.6.8'
				title: 'Colour operators'
				features: (self operators: 'CS cs SC SCN sc scn G g RG rg K k').
			self
				section: '8.7'
				title: 'Patterns'
				features: (self types: 'Pattern').
			self
				section: '8.7.4.2'
				title: 'Shading operator'
				features: (self operators: 'sh').
			self
				section: '8.8'
				title: 'External objects'
				features: (self operators: 'Do') , (self types: 'XObject')
						, (self subtypes: 'Image Form PS' of: 'XObject')
				note: 'PDF 2.0 removes PostScript XObjects'.
			self
				section: '8.9.5'
				title: 'Image dictionaries'
				features: (self
						entries: 'Width Height ColorSpace BitsPerComponent Intent Decode Interpolate SMask'
						of: 'XObject')
				note: self selectedEntries.
			self
				section: '8.9.6'
				title: 'Masked images'
				features: (self entries: 'ImageMask Mask' of: 'XObject').
			self
				section: '8.9.7'
				title: 'Inline images'
				features: (self operators: 'BI ID EI').
			self
				section: '8.10'
				title: 'Form XObjects'
				features: (self entries: 'BBox Matrix Resources Group' of: 'XObject')
				note: self selectedEntries.
			self
				section: '8.11'
				title: 'Optional content'
				features: (self types: 'OCG OCMD') , (self area: 'optional content'
								indicators: #('entry Catalog /OCProperties' 'object OCG' 'object OCMD'))}
]

{ #category : 'catalog' }
GtPdfsSpecification class >> interactiveChapter [
	^GtPdfsChapter
		number: '12'
		title: 'Interactive features'
		sections: 
			{self
				section: '12.2'
				title: 'Viewer preferences'
				features: (self
						entries: 'HideToolbar HideMenubar HideWindowUI FitWindow CenterWindow DisplayDocTitle NonFullScreenPageMode Direction PrintScaling Duplex'
						of: 'ViewerPreferences')
				note: self selectedEntries.
			self
				section: '12.3.2'
				title: 'Destinations'
				features: (self destinations: 'XYZ Fit FitH FitV FitR FitB FitBH FitBV').
			self
				section: '12.3.3'
				title: 'Document outline'
				features: (self types: 'Outlines')
						, (self entries: 'First Last Count' of: 'Outlines')
							, (self entries: 'Title Parent Prev Next First Last Count Dest A SE C F'
									of: 'OutlineItem').
			self
				section: '12.4.2'
				title: 'Page labels'
				features: (self entries: 'S P St' of: 'PageLabel')
						, (self values: 'D R r A a' ofKey: 'S' inType: 'PageLabel').
			self
				section: '12.5'
				title: 'Annotations'
				features: (self types: 'Annot')
						, (self entries: 'Rect Contents P NM M F AP AS Border C StructParent OC'
								of: 'Annot')
				note: self selectedEntries.
			self
				section: '12.5.6'
				title: 'Annotation types'
				features: (self
						subtypes: 'Text Link FreeText Line Square Circle Polygon PolyLine Highlight Underline Squiggly StrikeOut Stamp Caret Ink Popup FileAttachment Sound Movie Widget Screen PrinterMark TrapNet Watermark 3D Redact'
						of: 'Annot')
				note: 'PDF 2.0 adds Projection and RichMedia annotations and deprecates Sound and Movie annotations'.
			self
				section: '12.5.6.5'
				title: 'Link annotations'
				features: (self entries: 'A Dest H PA QuadPoints BS' of: 'Annot').
			self
				section: '12.6'
				title: 'Actions'
				features: (self entries: 'S Next URI' of: 'Action')
				note: self selectedEntries.
			self
				section: '12.6.4'
				title: 'Action types'
				features: (self
						subtypes: 'GoTo GoToR GoToE Launch Thread URI Sound Movie Hide Named SubmitForm ResetForm ImportData JavaScript SetOCGState Rendition Trans GoTo3DView'
						of: 'Action')
				note: 'PDF 2.0 adds GoToDp and RichMediaExecute actions and deprecates Sound and Movie actions'.
			self
				section: '12.7'
				title: 'Interactive forms'
				features: (self area: 'AcroForm' indicators: #('entry Catalog /AcroForm')).
			self
				section: '12.8'
				title: 'Digital signatures'
				features: (self types: 'Sig') , (self area: 'signatures'
								indicators: #('object Sig' 'entry Catalog /Perms'))}
]

{ #category : 'catalog' }
GtPdfsSpecification class >> interchangeChapter [
	^GtPdfsChapter
		number: '14'
		title: 'Document interchange'
		sections: 
			{self
				section: '14.3.2'
				title: 'Metadata streams'
				features: (self types: 'Metadata') , (self subtypes: 'XML' of: 'Metadata').
			self
				section: '14.3.3'
				title: 'Document information dictionary'
				features: (self
						entries: 'Title Author Subject Keywords Creator Producer CreationDate ModDate Trapped'
						of: 'Info')
				note: 'PDF 2.0 deprecates the document information dictionary except /CreationDate and /ModDate'.
			self
				section: '14.6'
				title: 'Marked content'
				features: (self operators: 'MP DP BMC BDC EMC').
			self
				section: '14.7'
				title: 'Logical structure'
				features: (self types: 'StructTreeRoot') , (self area: 'logical structure'
								indicators: #('entry Catalog /StructTreeRoot' 'entry Catalog /MarkInfo' 'object StructTreeRoot')).
			self
				section: '14.11.2'
				title: 'Page boundaries'
				features: (self entries: 'BleedBox TrimBox ArtBox' of: 'Page').
			self
				section: '14.11.5'
				title: 'Output intents'
				features: (self types: 'OutputIntent')
						, (self subtypes: 'GTS_PDFA1' of: 'OutputIntent') , (self
									entries: 'OutputCondition OutputConditionIdentifier RegistryName Info DestOutputProfile'
									of: 'OutputIntent')}
]

{ #category : 'instance creation' }
GtPdfsSpecification class >> iso32000 [
	"ISO 32000-1 (PDF 1.7) by clause, with the differences of ISO 32000-2 (PDF 2.0) as notes, and ISO 19005-2 (PDF/A-2b)"
	^self new setChapters: 
			{self syntaxChapter.
			self graphicsChapter.
			self textChapter.
			self renderingChapter.
			self transparencyChapter.
			self interactiveChapter.
			self multimediaChapter.
			self interchangeChapter.
			self pdfAChapter}
]

{ #category : 'catalog' }
GtPdfsSpecification class >> multimediaChapter [
	^GtPdfsChapter
		number: '13'
		title: 'Multimedia'
		sections: 
			{self
				section: '13'
				title: 'Multimedia'
				features: (self area: 'multimedia'
						indicators: #('object Annot Screen' 'object Annot Sound' 'object Annot Movie' 'object Annot 3D' 'object Action Rendition' 'object Action Sound' 'object Action Movie'))}
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> operators: aString [
	^aString substrings
		collect: [:each | GtPdfsOperatorFeature operator: each]
]

{ #category : 'catalog' }
GtPdfsSpecification class >> pdfAChapter [
	^GtPdfsChapter
		number: 'PDF/A'
		title: 'Archiving (ISO 19005-2)'
		sections: 
			{self
				section: 'ISO 19005-2'
				title: 'PDF/A-2, level B'
				features: {GtPdfsConformanceFeature part: '2' level: 'B'}}
]

{ #category : 'catalog' }
GtPdfsSpecification class >> renderingChapter [
	^GtPdfsChapter
		number: '10'
		title: 'Rendering'
		sections: 
			{self
				section: '10'
				title: 'Rendering parameters'
				features: (self area: 'rendering'
						indicators: #('entry ExtGState /BG' 'entry ExtGState /BG2' 'entry ExtGState /UCR' 'entry ExtGState /UCR2' 'entry ExtGState /TR' 'entry ExtGState /TR2' 'entry ExtGState /HT' 'entry ExtGState /FL' 'entry ExtGState /SM'))}
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> section: aNumber title: aTitle features: aCollection [
	^GtPdfsSection number: aNumber title: aTitle features: aCollection
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> section: aNumber title: aTitle features: aCollection note: aString [
	^GtPdfsSection
		number: aNumber
		title: aTitle
		features: aCollection
		notes: {aString}
]

{ #category : 'catalog' }
GtPdfsSpecification class >> selectedEntries [
	^'selected entries; the other entries of the clause are not in the catalog'
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> subtypes: aString of: aType [
	^aString substrings
		collect: [:each | GtPdfsSubtypeFeature type: aType subtype: each]
]

{ #category : 'catalog' }
GtPdfsSpecification class >> syntaxChapter [
	^GtPdfsChapter
		number: '7'
		title: 'Syntax and file structure'
		sections: 
			{self
				section: '7.3.8'
				title: 'Streams'
				features: (self entries: 'Length Filter DecodeParms' of: 'Stream')
				note: self selectedEntries.
			self
				section: '7.4.2'
				title: 'Hexadecimal text'
				features: (self filters: 'ASCIIHexDecode').
			self
				section: '7.4.3'
				title: 'Base-85 text'
				features: (self filters: 'ASCII85Decode').
			self
				section: '7.4.4'
				title: 'LZW and deflate compression'
				features: (self filters: 'LZWDecode FlateDecode').
			self
				section: '7.4.4.4'
				title: 'Predictors'
				features: 
					{GtPdfsPredictorFeature family: 'TIFF' values: #(2).
					GtPdfsPredictorFeature family: 'PNG' values: (10 to: 15)}.
			self
				section: '7.4.5'
				title: 'Run-length compression'
				features: (self filters: 'RunLengthDecode').
			self
				section: '7.4.6'
				title: 'Fax image compression'
				features: (self filters: 'CCITTFaxDecode').
			self
				section: '7.4.7'
				title: 'JBIG2 image compression'
				features: (self filters: 'JBIG2Decode').
			self
				section: '7.4.8'
				title: 'JPEG image compression'
				features: (self filters: 'DCTDecode').
			self
				section: '7.4.9'
				title: 'JPEG 2000 image compression'
				features: (self filters: 'JPXDecode').
			self
				section: '7.4.10'
				title: 'Encryption filter'
				features: (self filters: 'Crypt').
			self
				section: '7.5.4'
				title: 'Cross-reference table'
				features: (self fileStructure: 'xref table').
			self
				section: '7.5.5'
				title: 'Trailer'
				features: (self entries: 'Size Prev Root Encrypt Info ID' of: 'Trailer').
			self
				section: '7.5.6'
				title: 'Incremental updates'
				features: (self fileStructure: 'incremental update').
			self
				section: '7.5.7'
				title: 'Object streams'
				features: (self fileStructure: 'object stream') , (self types: 'ObjStm').
			self
				section: '7.5.8'
				title: 'Cross-reference streams'
				features: (self fileStructure: 'xref stream') , (self types: 'XRef').
			self
				section: '7.5.8.4'
				title: 'Files with both kinds of cross-reference'
				features: (self fileStructure: 'hybrid file').
			self
				section: '7.6'
				title: 'Encryption'
				features: (self fileStructure: 'encryption')
				note: 'PDF 2.0 deprecates the RC4 based security handlers and adds AES-256'.
			self
				section: '7.7.2'
				title: 'Document catalog'
				features: (self types: 'Catalog') , (self
								entries: 'Version Extensions Pages PageLabels Names Dests ViewerPreferences PageLayout PageMode Outlines Threads OpenAction AA URI AcroForm Metadata StructTreeRoot MarkInfo Lang SpiderInfo OutputIntents PieceInfo OCProperties Perms Legal Requirements Collection NeedsRendering'
								of: 'Catalog')
						, (self
								values: 'UseNone UseOutlines UseThumbs FullScreen UseOC UseAttachments'
								ofKey: 'PageMode'
								inType: 'Catalog')
							, (self
									values: 'SinglePage OneColumn TwoColumnLeft TwoColumnRight TwoPageLeft TwoPageRight'
									ofKey: 'PageLayout'
									inType: 'Catalog')
				note: 'PDF 2.0 adds catalog entries such as /AF and /DPartRoot'.
			self
				section: '7.7.3'
				title: 'Page tree'
				features: (self types: 'Pages')
						, (self entries: 'Kids Count Parent' of: 'Pages').
			self
				section: '7.7.3.3'
				title: 'Pages'
				features: (self types: 'Page') , (self
								entries: 'Parent Resources MediaBox CropBox Rotate Contents Annots Group UserUnit'
								of: 'Page')
				note: self selectedEntries.
			self
				section: '7.7.4'
				title: 'Name dictionary'
				features: (self entries: 'Dests' of: 'Names')
				note: self selectedEntries.
			self
				section: '7.8.2'
				title: 'Content streams'
				features: (self operators: 'BX EX').
			self
				section: '7.8.3'
				title: 'Resource dictionaries'
				features: (self
						entries: 'ExtGState ColorSpace Pattern Shading XObject Font ProcSet Properties'
						of: 'Resources').
			self
				section: '7.9.6'
				title: 'Name trees'
				features: (self entries: 'Kids Names Limits' of: 'NameTree').
			self
				section: '7.9.7'
				title: 'Number trees'
				features: (self entries: 'Kids Nums Limits' of: 'NumberTree').
			self
				section: '7.11'
				title: 'File specifications'
				features: (self types: 'Filespec').
			self
				section: 'Annex F'
				title: 'Linearized files'
				features: (self fileStructure: 'linearization')}
]

{ #category : 'catalog' }
GtPdfsSpecification class >> textChapter [
	^GtPdfsChapter
		number: '9'
		title: 'Text and fonts'
		sections: 
			{self
				section: '9.3'
				title: 'Text state'
				features: (self operators: 'Tc Tw Tz TL Tf Tr Ts').
			self
				section: '9.4'
				title: 'Text objects'
				features: (self operators: 'BT ET').
			self
				section: '9.4.2'
				title: 'Text positioning'
				features: (self operators: 'Td TD Tm T*').
			self
				section: '9.4.3'
				title: 'Text showing'
				features: (self operators: 'Tj '' " TJ').
			self
				section: '9.6'
				title: 'Simple fonts'
				features: (self types: 'Font') , (self
								entries: 'BaseFont FirstChar LastChar Widths FontDescriptor Encoding'
								of: 'Font').
			self
				section: '9.6.2'
				title: 'Type 1 fonts'
				features: (self subtypes: 'Type1 MMType1' of: 'Font')
				note: 'PDF 2.0 deprecates using the standard 14 fonts without embedding them'.
			self
				section: '9.6.3'
				title: 'TrueType fonts'
				features: (self subtypes: 'TrueType' of: 'Font').
			self
				section: '9.6.5'
				title: 'Type 3 fonts'
				features: (self subtypes: 'Type3' of: 'Font') , (self operators: 'd0 d1')
						, (self entries: 'FontMatrix CharProcs' of: 'Font')
				note: self selectedEntries.
			self
				section: '9.6.6'
				title: 'Character encoding'
				features: (self types: 'Encoding')
						, (self entries: 'BaseEncoding Differences' of: 'Encoding') , (self
									values: 'MacRomanEncoding WinAnsiEncoding MacExpertEncoding'
									ofKey: 'Encoding'
									inType: 'Font').
			self
				section: '9.7'
				title: 'Composite fonts'
				features: (self subtypes: 'Type0' of: 'Font')
						, (self entries: 'DescendantFonts CIDSystemInfo' of: 'Font')
							, (self entries: 'Registry Ordering Supplement' of: 'CIDSystemInfo').
			self
				section: '9.7.4'
				title: 'CIDFonts'
				features: (self subtypes: 'CIDFontType0 CIDFontType2' of: 'Font')
						, (self entries: 'W DW W2 DW2 CIDToGIDMap' of: 'Font')
							, (self values: 'Identity' ofKey: 'CIDToGIDMap' inType: 'Font').
			self
				section: '9.7.5'
				title: 'CMaps'
				features: (self
						values: 'Identity-H Identity-V'
						ofKey: 'Encoding'
						inType: 'Font').
			self
				section: '9.8'
				title: 'Font descriptors'
				features: (self types: 'FontDescriptor') , (self
								entries: 'FontName Flags FontBBox ItalicAngle Ascent Descent CapHeight StemV MissingWidth'
								of: 'FontDescriptor')
				note: self selectedEntries.
			self
				section: '9.9'
				title: 'Embedded font programs'
				features: (self entries: 'FontFile FontFile2 FontFile3' of: 'FontDescriptor')
						, (self entries: 'Length1 Length2 Length3' of: 'FontFile').
			self
				section: '9.10.3'
				title: 'Mapping to Unicode'
				features: (self entries: 'ToUnicode' of: 'Font')}
]

{ #category : 'catalog' }
GtPdfsSpecification class >> transparencyChapter [
	^GtPdfsChapter
		number: '11'
		title: 'Transparency'
		sections: 
			{self
				section: '11'
				title: 'Transparency'
				features: (self subtypes: 'Transparency' of: 'Group')
						, (self area: 'transparency'
								indicators: #('entry ExtGState /CA' 'entry ExtGState /ca' 'entry ExtGState /BM' 'entry ExtGState /SMask' 'entry XObject /SMask' 'object Group Transparency'))}
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> types: aString [
	^aString substrings collect: [:each | GtPdfsTypeFeature type: each]
]

{ #category : 'catalog helpers' }
GtPdfsSpecification class >> values: aString ofKey: aKey inType: aType [
	^aString substrings
		collect: [:each | GtPdfsValueFeature type: aType key: aKey value: each]
]

{ #category : 'accessing' }
GtPdfsSpecification >> chapters [
	^chapters
]

{ #category : 'accessing' }
GtPdfsSpecification >> entryKeys [
	^(self features flatCollect: [:each | each entryKeys]) asSet
]

{ #category : 'accessing' }
GtPdfsSpecification >> featureAt: aKey [
	^self features detect: [:each | each key = aKey]
		ifNone: [self error: 'the catalog has no feature ' , aKey]
]

{ #category : 'views' }
GtPdfsSpecification >> featureListOn: aView items: aBlock [
	"A list of features with their section and their status on each side, shared by the lists of features"
	| view |
	view := (aView columnedList)
				items: aBlock;
				column: 'Section'
					text: [:each | each section number]
					width: 80;
				column: 'Feature'
					text: [:each | each key]
					width: 300.
	self sides do: 
			[:side |
			view
				column: side sideName
				text: [:each | each statusTextOn: side]
				width: 140].
	^view
]

{ #category : 'accessing' }
GtPdfsSpecification >> features [
	^self sections flatCollect: [:each | each features]
]

{ #category : 'accessing' }
GtPdfsSpecification >> featuresUsedBy: aDocumentUsage [
	^self features select: [:each | each isUsedBy: aDocumentUsage]
]

{ #category : 'accessing' }
GtPdfsSpecification >> filterFeatures [
	^self features select: [:each | each isFilter]
]

{ #category : 'accessing' }
GtPdfsSpecification >> gaps [
	^self features select: [:each | each isGap]
]

{ #category : 'views' }
GtPdfsSpecification >> gtGapsFor: aView [
	<gtView>
	^(self featureListOn: aView items: [self gaps])
		title: 'Gaps';
		question: 'Which features are not fully supported on one side at least: partly supported, kept as data, reported unsupported, refused or not supported?';
		priority: 20;
		yourself
]

{ #category : 'views' }
GtPdfsSpecification >> gtLimitationsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Limitations';
		question: 'Which limitations do the features have that the reader or the writer partly supports, and which code sets each limit?';
		priority: 15;
		items: [self limitations];
		column: 'Feature'
			text: [:each | each key key]
			width: 260;
		column: 'Side'
			text: [:each | each value key sideName]
			width: 60;
		column: 'Limitation' text: [:each | each value value text];
		column: 'Sources'
			text: [:each | each value value sourcesText]
			width: 300;
		send: [:each | each value value]
]

{ #category : 'views' }
GtPdfsSpecification >> gtOperatorsFor: aView [
	<gtView>
	| view |
	view := (aView columnedList)
				title: 'Operators';
				question: 'Which content stream operators of Annex A do the reader and the writer support?';
				priority: 30;
				items: [self operatorFeatures];
				column: 'Operator'
					text: [:each | each operator]
					width: 70;
				column: 'Section'
					text: [:each | each section label]
					width: 260.
	self sides do: 
			[:side |
			view
				column: side sideName
				text: [:each | each statusTextOn: side]
				width: 140].
	^view
]

{ #category : 'views' }
GtPdfsSpecification >> gtSummaryFor: aView [
	<gtView>
	| view sideNames |
	sideNames := ' / '
				join: (self sides collect: [:each | each sideName asLowercase]).
	view := (aView columnedList)
				title: 'Summary';
				question: 'How many features of each chapter does gt4pdf support, per status? Each status cell gives the count for the '
							, sideNames , '.';
				priority: 5;
				items: [chapters , {self}];
				column: 'Chapter'
					text: [:each | each label]
					width: 260;
				column: 'Features'
					text: [:each | each featureCount printString]
					width: 70.
	GtPdfsSupportStatus statusClasses do: 
			[:status |
			view
				column: status label
				text: 
					[:each |
					' / ' join: (self sides
								collect: [:side | (each countOf: status on: side) printString])]
				width: 150].
	^view
]

{ #category : 'views' }
GtPdfsSpecification >> gtSupportFor: aView [
	<gtView>
	| view |
	view := (aView columnedTree)
				title: 'Support';
				question: 'Which parts of the PDF specification do the gt4pdf reader and writer support, chapter by chapter, with which limitations?';
				priority: 10;
				items: [chapters];
				children: [:each | each treeChildren];
				column: 'Specification'
					text: [:each | each treeLabel]
					width: 300.
	self sides do: 
			[:side |
			view
				column: side sideName
				text: [:each | each statusTextOn: side]
				width: 480].
	^view
		column: 'Limitations' text: [:each | each limitationsText];
		column: 'Notes' text: [:each | each notesText];
		yourself
]

{ #category : 'accessing' }
GtPdfsSpecification >> includesFeatureAt: aKey [
	^self features anySatisfy: [:each | each key = aKey]
]

{ #category : 'accessing' }
GtPdfsSpecification >> label [
	^'All chapters'
]

{ #category : 'accessing' }
GtPdfsSpecification >> limitations [
	"Feature -> (side -> limitation) for every limitation of every feature"
	^self features
		flatCollect: [:feature | feature limitations collect: [:each | feature -> each]]
]

{ #category : 'accessing' }
GtPdfsSpecification >> operatorFeatures [
	^self features select: [:each | each isOperator]
]

{ #category : 'accessing' }
GtPdfsSpecification >> pdfNames [
	^(self features flatCollect: [:each | each pdfNames]) asSet
]

{ #category : 'printing' }
GtPdfsSpecification >> printOn: aStream [
	aStream
		nextPutAll: 'PDF specification support (';
		print: self featureCount;
		nextPutAll: ' features)'
]

{ #category : 'accessing' }
GtPdfsSpecification >> readerSupport [
	^readerSupport
]

{ #category : 'accessing' }
GtPdfsSpecification >> sections [
	^chapters flatCollect: [:each | each sections]
]

{ #category : 'initialization' }
GtPdfsSpecification >> setChapters: aCollection [
	chapters := aCollection asArray.
	self features do: [:each | each resolveIn: self].
	readerSupport := GtPdfsReaderSupport new.
	writerSupport := GtPdfsWriterSupport new.
	self features do: 
			[:each |
			each setStatuses: (self sides
						collect: [:side | side -> (side derivedStatusOf: each)])]
]

{ #category : 'accessing' }
GtPdfsSpecification >> sides [
	^Array with: readerSupport with: writerSupport
]

{ #category : 'accessing' }
GtPdfsSpecification >> treeChildren [
	^chapters
]

{ #category : 'accessing' }
GtPdfsSpecification >> writerSupport [
	^writerSupport
]
