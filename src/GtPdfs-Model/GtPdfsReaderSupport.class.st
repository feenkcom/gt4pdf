"
I am the support of the reader: operators from the vocabulary of GtPdfiOperator, filters from the named filter classes, predictors from GtPdfiPredictor class>>#forParameters:. A name of a type is supported when the code that models the type reads it (typeModels: classes and methods of GtPdfi-Model, followed by GtPdfsLiteralFlow) in a method whose selector GtPdfi-Model sends outside its views and the summaries they show (summaryItems); a method sent only there, such as an accessor kept for inspection, does not count. The rule follows selectors and looks at the direct senders only, so the entries of an image and the property lists of marked content, which are read only to be shown, are declared (declareEntriesReadOnlyToBeShown). A value also needs its key read in the same method, unless a registry of the reader has it (registeredValues). Diff, dump and view code does not count (nonModelClasses). A type without a model, or a name its model does not read, is kept as data.
"
Class {
	#name : 'GtPdfsReaderSupport',
	#superclass : 'GtPdfsSideSupport',
	#instVars : [
		'vocabulary',
		'readNames',
		'filterClasses',
		'typeModels',
		'registeredValues'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsReaderSupport class >> nonModelClasses [
	"Display labels (CMapTextMap), the dump, the mutool comparison and the diff (ExtGStateOperation, ExtGStateOperator, MetadataContentNoiseRule, ObjectDiff), scan bookkeeping (ObjectSegment), inline image dictionaries and predictor parameters, which have features of their own (InlineImageOperator, RowPredictor)"
	^#(#GtPdfiCMapTextMap #GtPdfiDumpReader #GtPdfiExtGStateOperation #GtPdfiExtGStateOperator #GtPdfiInlineImageOperator #GtPdfiMetadataContentNoiseRule #GtPdfiObjectDiff #GtPdfiObjectSegment #GtPdfiRowPredictor)
		collect: [:each | GtPdfsClassReference named: each]
]

{ #category : 'accessing' }
GtPdfsReaderSupport class >> nonModelMethods [
	^#()
]

{ #category : 'accessing' }
GtPdfsReaderSupport class >> packageNames [
	^#('GtPdfi-Model')
]

{ #category : 'accessing' }
GtPdfsReaderSupport class >> readingSinks [
	"The messages whose argument is a name that the reader reads: a dictionary key, a compared name or an inherited page attribute"
	^
	{#at: -> 1.
	#resolvedAt: -> 1.
	#includesKey: -> 1.
	#isName: -> 1.
	#inherited:from: -> 1.
	#integerParameter:default: -> 1.
	#= -> 0.
	#= -> 1}
]

{ #category : 'accessing' }
GtPdfsReaderSupport class >> registeredValues [
	"Value feature name -> the registry in which the reader looks the value up instead of comparing it in its code: the base encodings of simple fonts"
	| source |
	source := GtPdfsMethodReference classSideOf: #GtPdfiTextEncodings
				selector: #baseEncodings.
	^Dictionary newFrom: (GtPdfiTextEncodings baseEncodings keys
				collect: [:each | ('Font /Encoding /' , each) -> source])
]

{ #category : 'accessing' }
GtPdfsReaderSupport class >> sentSelectors [
	"The selectors sent outside the views and the summaries they show (summaryItems)"
	^((self packageNames flatCollect: [:each | each asPackage methods])
		reject: [:each | (each hasPragmaNamed: #gtView) or: [each selector = #summaryItems]])
			inject: Set new
			into: 
				[:set :each |
				set addAll: each messages.
				set]
]

{ #category : 'accessing' }
GtPdfsReaderSupport class >> typeModels [
	"The classes and methods that interpret the dictionaries of a type: a name counts as read only where the model of its type reads it; a type without a model is kept as data"
	| class method |
	class := [:className | GtPdfsClassReference named: className].
	method := [:className :selector | GtPdfsMethodReference className: className selector: selector].
	^Dictionary newFrom: 
			{'Trailer' -> 
					{class value: #GtPdfiScanner.
					class value: #GtPdfiScan.
					class value: #GtPdfiXrefSection.
					class value: #GtPdfiTrailer.
					method value: #GtPdfiDocument value: #pageTreeObjects}.
			'XRef' -> 
					{class value: #GtPdfiScanner.
					class value: #GtPdfiXrefStream}.
			'ObjStm' -> 
					{method value: #GtPdfiScanner value: #objectStreamMembersOf:.
					method value: #GtPdfiScanner value: #membersOfObjectStream:in:}.
			'Stream' -> 
					{method value: #GtPdfiObjectReader value: #readStreamData.
					class value: #GtPdfiStreamDecoder}.
			'Catalog' -> {method value: #GtPdfiDocument value: #pageTreeObjects}.
			'Pages' -> 
					{method value: #GtPdfiDocument value: #collectPagesFrom:into:visited:.
					method value: #GtPdfiDocument value: #nodeSupplying:from:}.
			'Page' -> 
					{class value: #GtPdfiPage.
					method value: #GtPdfiDocument value: #collectPagesFrom:into:visited:.
					method value: #GtPdfiDocument value: #nodeSupplying:from:.
					method value: #GtPdfiDocument value: #annotationsFromAnnotsOf:}.
			'Resources' -> {class value: #GtPdfiResources}.
			'ExtGState' -> 
					{method value: #GtPdfiContentInterpreter value: #applyExtGState:.
					class value: #GtPdfiStateField}.
			'XObject' -> 
					{class value: #GtPdfiXObject.
					method value: #GtPdfiDocument value: #xObjectsOfTable}.
			'Font' -> 
					{class value: #GtPdfiFont.
					class value: #GtPdfiEncodingTextMap.
					method value: #GtPdfiDocument value: #fontsOfTable}.
			'FontDescriptor' -> {class value: #GtPdfiFont}.
			'Encoding' -> 
					{class value: #GtPdfiEncodingTextMap.
					method value: #GtPdfiDictionary value: #baseEncodingEntry.
					method value: #GtPdfiDictionary value: #differencesItems}.
			'Annot' -> 
					{class value: #GtPdfiAnnotation.
					method value: #GtPdfiDocument value: #appearanceIn:.
					method value: #GtPdfiDocument value: #annotationsFromAnnotsOf:}.
			'ColorSpace' -> 
					{class value: #GtPdfiColorSpace.
					method value: #GtPdfiContentInterpreter value: #initialColorOf:.
					method value: #GtPdfiResources value: #colorSpaces.
					method value: #GtPdfiImageXObject value: #colorSpace}}
]

{ #category : 'declaring' }
GtPdfsReaderSupport >> declareColorSpacesNamedByResources [
	"ISO 32000-1 §8.6.8: a CIE-based colour space is an array, so cs names it through the resources; the reader keeps the resource name as the colour space and does not resolve it"
	#('colour space CalGray' 'colour space CalRGB' 'colour space Lab') do: 
			[:each |
			self declare: each
				as: (GtPdfsKeptAsData
						source: (self method: #GtPdfiContentInterpreter selector: #setColorSpace:))]
]

{ #category : 'declaring' }
GtPdfsReaderSupport >> declareEntriesReadOnlyToBeShown [
	"The rule of removeUnsentMethodsFrom: looks at the selectors and at the direct senders only. The samples of an image are not decoded, and the selectors width, height and colorSpace are also sent to other objects; the property list of a marked-content operator is resolved only for its view, through properties and propertiesIn:, which send each other"
	#('entry XObject /Width' 'entry XObject /Height' 'entry XObject /ColorSpace')
		do: 
			[:each |
			self declare: each
				as: (GtPdfsKeptAsData
						source: (self method: #GtPdfiImageXObject selector: #summaryItems))].
	self declare: 'entry Resources /Properties'
		as: (GtPdfsKeptAsData
				source: (self method: #GtPdfiValue selector: #propertiesIn:))
]

{ #category : 'declaring' }
GtPdfsReaderSupport >> declareLimitations [
	#('operator Do' 'object XObject Form') do: 
			[:each |
			self
				limit: each
				to: 'forms nest at most 10 levels deep; deeper ones are a finding'
				in: (self classSideMethod: #GtPdfiBlockBuilder selector: #maximumFormDepth)].
	self
		limit: 'object Font Type0'
		to: 'predefined CMaps other than Identity-H and Identity-V are read as 2-byte codes, with a finding'
		in: (self method: #GtPdfiType0Font selector: #setEncoding:).
	self
		limit: 'object Font Type3'
		to: 'the glyph procedures (/CharProcs) are not parsed: their operators, d0 and d1 among them, are kept as data'
		in: (self method: #GtPdfiPage selector: #contentSources).
	#('object Font Type1' 'object Font MMType1') do: 
			[:each |
			self
				limit: each
				to: 'the font program is not read: its built-in encoding is taken to be StandardEncoding (unknown for Symbol and ZapfDingbats), and text comes only from /Encoding, /Differences and /ToUnicode'
				inAll: 
					{self method: #GtPdfiSimpleFont selector: #defaultBaseEncodingName.
					self method: #GtPdfiEncodingTextMap selector: #setBase:}].
	self
		limit: 'object Font TrueType'
		to: 'the font program is not read: its built-in encoding is not known, so text comes only from /Encoding, /Differences and /ToUnicode'
		inAll: 
			{self method: #GtPdfiSimpleFont selector: #defaultBaseEncodingName.
			self method: #GtPdfiEncodingTextMap selector: #setBase:}.
	#('operator cs' 'operator CS') do: 
			[:each |
			self
				limit: each
				to: 'a colour space named through the resources is not resolved: its initial colour is that of DeviceGray'
				inAll: 
					{self method: #GtPdfiContentInterpreter selector: #setColorSpace:.
					self method: #GtPdfiContentInterpreter selector: #initialColorOf:}].
	self
		limit: 'object ExtGState'
		to: 'only /LW, /LC, /LJ, /ML, /D and /Font are applied; the other entries are kept as data'
		in: (self method: #GtPdfiContentInterpreter selector: #applyExtGState:).
	self
		limit: 'object Annot'
		to: 'only the rectangle, the flags and the appearance are used; the entries specific to a subtype are kept as data'
		in: (self classSideMethod: #GtPdfiAnnotation
				selector: #page:object:dictionary:annotsIndex:)
]

{ #category : 'declaring' }
GtPdfsReaderSupport >> declareStatuses [
	#('operator ID' 'operator EI') do: 
			[:each |
			self declare: each
				as: (GtPdfsSupported source: (self method: #GtPdfiContentTokenizer
								selector: #readRegularTokenFrom:))].
	#('operator d0' 'operator d1') do: 
			[:each |
			self declare: each
				as: (GtPdfsKeptAsData
						source: (self method: #GtPdfiPage selector: #contentSources))].
	self declare: 'object Font TrueType'
		as: (GtPdfsSupported source: (self classNamed: #GtPdfiSimpleFont)).
	self declare: 'value Font /Encoding /Identity-H'
		as: (GtPdfsSupported sources: self type0EncodingSources).
	self declare: 'value Font /Encoding /Identity-V'
		as: (GtPdfsPartlySupported sources: self type0EncodingSources
				limitations: 
					{GtPdfsLimitation
						text: 'codes are decoded as with Identity-H, but vertical writing is not interpreted: glyphs advance horizontally and /W2 and /DW2 are not read'
						sources: 
							{self method: #GtPdfiGraphicsState selector: #advanceText:.
							self method: #GtPdfiContentInterpreter selector: #showString:for:}}).
	self declare: 'value Font /Encoding /MacExpertEncoding'
		as: (GtPdfsNotSupported
				source: (self method: #GtPdfiEncodingTextMap selector: #setBase:)).
	self declareColorSpacesNamedByResources.
	self declareEntriesReadOnlyToBeShown.
	self declare: 'colour space Pattern'
		as: (GtPdfsKeptAsData
				source: (self method: #GtPdfiContentInterpreter selector: #initialColorOf:)).
	self declare: 'object Annot Widget'
		as: (GtPdfsKeptAsData source: (self classSideMethod: #GtPdfiAnnotation
						selector: #page:object:dictionary:annotsIndex:)).
	self declare: 'file structure xref table'
		as: (GtPdfsSupported source: (self classNamed: #GtPdfiXrefTable)).
	self declare: 'file structure xref stream'
		as: (GtPdfsSupported source: (self classNamed: #GtPdfiXrefStream)).
	self declare: 'file structure object stream'
		as: (GtPdfsSupported
				source: (self method: #GtPdfiScanner selector: #objectStreamMembersOf:)).
	self declare: 'file structure incremental update'
		as: (GtPdfsSupported source: (self classNamed: #GtPdfiRevision)).
	self declare: 'file structure hybrid file'
		as: (GtPdfsSupported source: (self method: #GtPdfiRevision
						selector: #xrefStreamSectionsOfTrailers)).
	self declare: 'file structure linearization'
		as: (GtPdfsPartlySupported
				source: (self method: #GtPdfiScan selector: #isLinearized)
				limitations: 
					{GtPdfsLimitation
						text: 'detected; the file is read as an ordinary file and the hint streams are kept as data'
						source: (self method: #GtPdfiScan selector: #isLinearized)}).
	#('file structure encryption' 'entry Trailer /Encrypt') do: 
			[:each |
			self declare: each
				as: (GtPdfsReportedUnsupported
						source: (self method: #GtPdfiScanner selector: #finishScan))]
]

{ #category : 'accessing' }
GtPdfsReaderSupport >> declaredCodeReferences [
	^super declaredCodeReferences
		, (typeModels values flatCollect: [:each | each]) , registeredValues values
]

{ #category : 'census' }
GtPdfsReaderSupport >> evidenceLevels [
	^
	{GtPdfsExercisedLevel new.
	GtPdfsComparedWithMutoolLevel new.
	GtPdfsWithFindingsLevel new}
]

{ #category : 'support' }
GtPdfsReaderSupport >> fallbackStatus [
	"Every object of a file is read and shown, also when the reader does not interpret it"
	^GtPdfsKeptAsData
		source: (self method: #GtPdfiDocument selector: #objects)
]

{ #category : 'initialization' }
GtPdfsReaderSupport >> initialize [
	| flow |
	flow := GtPdfsLiteralFlow packageNames: self class packageNames.
	readNames := flow literalsSentTo: self class readingSinks.
	(flow literalArrayElementsReceiving: #includes:)
		keysAndValuesDo: [:name :methods | (readNames at: name ifAbsentPut: [Set new]) addAll: methods].
	self removeUnsentMethodsFrom: readNames.
	typeModels := self class typeModels.
	registeredValues := self class registeredValues.
	vocabulary := Dictionary new.
	GtPdfiOperator families
		do: [:family | family operators do: [:each | vocabulary at: each name put: family name]].
	filterClasses := Dictionary new.
	GtPdfiStreamFilter namedFilterClasses
		do: [:each | filterClasses at: each filterName put: each].
	super initialize
]

{ #category : 'support' }
GtPdfsReaderSupport >> methodsReading: aString inType: aTypeName [
	^self methodsOf: aString in: readNames inType: aTypeName
]

{ #category : 'census' }
GtPdfsReaderSupport >> recordsOf: aCensusExample [
	^aCensusExample readDocuments
]

{ #category : 'initialization' }
GtPdfsReaderSupport >> removeUnsentMethodsFrom: aDictionary [
	"A method counts as reading a name only when the reader packages send its selector outside the views: an accessor that nothing sends interprets nothing"
	| sent |
	sent := self class sentSelectors.
	aDictionary valuesDo: 
			[:methods |
			methods
				removeAll: (methods reject: [:each | sent includes: each selector])]
]

{ #category : 'accessing' }
GtPdfsReaderSupport >> sideName [
	^'Reader'
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfColorSpace: aColorSpaceFeature [
	^self statusOfName: aColorSpaceFeature family inType: 'ColorSpace'
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfDestination: aDestinationFeature [
	^self statusOfName: aDestinationFeature destinationType
		inType: 'Destination'
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfEntry: anEntryFeature [
	^self statusOfName: anEntryFeature entryKey inType: anEntryFeature type
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfFilter: aFilterFeature [
	^filterClasses
		at: aFilterFeature filter
		ifPresent: [:filterClass | filterClass pdfsReaderStatus]
		ifAbsent: 
			[GtPdfsReportedUnsupported
				source: (self method: #GtPdfiUnsupportedEncodingStream
						selector: #reportUndecodedFor:to:)]
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfName: aString inType: aTypeName [
	^self statusOfMethods: (self methodsReading: aString inType: aTypeName)
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfOperator: anOperatorFeature [
	^vocabulary
		at: anOperatorFeature operator
		ifPresent: 
			[:familyName |
			GtPdfsSupported
				source: (self classSideMethod: familyName selector: #operators)]
		ifAbsent: 
			[GtPdfsNotSupported
				source: (self classSideMethod: #GtPdfiOperator selector: #vocabulary)]
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfPredictor: aPredictorFeature [
	"One value is enough: the values of a feature select one predictor class (10 to 15 all select the PNG predictor, which reads the algorithm of each row)"
	^(GtPdfiPredictor
		forParameters: (GtPdfiDictionary associations: 
					{(GtPdfiName value: 'Predictor')
						-> (GtPdfiInteger value: aPredictorFeature values first)}))
			pdfsReaderStatus
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfSubtype: aSubtypeFeature [
	^self statusOfName: aSubtypeFeature subtype inType: aSubtypeFeature type
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfType: aTypeFeature [
	"Supported when the type has a model"
	^typeModels
		at: aTypeFeature type
		ifPresent: [:models | GtPdfsSupported sources: models]
		ifAbsent: [self fallbackStatus]
]

{ #category : 'support' }
GtPdfsReaderSupport >> statusOfValue: aValueFeature [
	"A value is read in the same method as its key, or looked up in a registry"
	| keyMethods |
	keyMethods := self methodsReading: aValueFeature entryKey
				inType: aValueFeature type.
	^registeredValues
		at: aValueFeature name
		ifPresent: [:source | GtPdfsSupported source: source]
		ifAbsent: 
			[self
				statusOfMethods: ((self methodsReading: aValueFeature value
						inType: aValueFeature type) select: [:each | keyMethods includes: each])]
]

{ #category : 'declaring' }
GtPdfsReaderSupport >> type0EncodingSources [
	^
	{self method: #GtPdfiType0Font selector: #setDocument:object:.
	self method: #GtPdfiType0Font selector: #setEncoding:}
]

{ #category : 'accessing' }
GtPdfsReaderSupport >> typeModels [
	^typeModels
]

{ #category : 'accessing' }
GtPdfsReaderSupport >> usedKeys [
	^readNames
]

{ #category : 'accessing' }
GtPdfsReaderSupport >> vocabulary [
	^vocabulary
]
