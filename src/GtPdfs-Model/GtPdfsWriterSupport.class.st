"
I am the support of the writer: operators, names and keys from the literals that reach writeOperator:operands:, GtPdfwName class>>#named: and at:put: in GtPdfw-Model (GtPdfsLiteralFlow). A key or a value of a type counts as written only where the model of the type writes it (typeModels: the classes and methods that write the dictionaries of the type, the XMP metadata stream included); a value also needs its key written in the same method. The keys the flow finds for a type but that are written for another are declared (keysWrittenOutsideTheCatalog). Refusals are declared with the methods that raise them and the examples that show them. What the writer does not write is not supported.
"
Class {
	#name : 'GtPdfsWriterSupport',
	#superclass : 'GtPdfsSideSupport',
	#instVars : [
		'writtenOperators',
		'writtenNames',
		'writtenKeys',
		'refusalExamples',
		'typeModels'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsWriterSupport class >> keysWrittenOutsideTheCatalog [
	"Found for a type, but written for another: a method that writes a dictionary and the one nested in it (Action /A, Annot /S and /URI, Catalog /Nums, Names /Names, NumberTree /PageLabels), the subtype key of an output intent (OutputIntent /S), and alpha keys that the literal flow follows through generic dictionary methods (Info, Resources and Stream /CA and /ca)"
	^#('Action /A' 'Annot /S' 'Annot /URI' 'Catalog /Nums' 'Info /CA' 'Info /ca' 'Names /Names' 'NumberTree /PageLabels' 'OutputIntent /S' 'Resources /CA' 'Resources /ca' 'Stream /CA' 'Stream /ca')
]

{ #category : 'accessing' }
GtPdfsWriterSupport class >> nonModelClasses [
	^#()
]

{ #category : 'accessing' }
GtPdfsWriterSupport class >> nonModelMethods [
	^#()
]

{ #category : 'accessing' }
GtPdfsWriterSupport class >> packageNames [
	^#('GtPdfw-Model')
]

{ #category : 'accessing' }
GtPdfsWriterSupport class >> typeModels [
	"The classes and methods that write the dictionaries of a type: a key or a value counts as written only where the model of its type writes it"
	| class method |
	class := [:className | GtPdfsClassReference named: className].
	method := [:className :selector | GtPdfsMethodReference className: className selector: selector].
	^Dictionary newFrom: 
			{'Trailer' -> 
					{method value: #GtPdfwFileWriter value: #writeTrailerWithRoot:info:.
					method value: #GtPdfwReference value: #addAsInfoTo:.
					class value: #GtPdfwDocumentIdRule}.
			'Catalog' -> 
					{method value: #GtPdfwDocumentWriter value: #catalog.
					method value: #GtPdfwDocumentWriter value: #writeOutlineInto:.
					method value: #GtPdfwDocumentWriter value: #writeNameTreeInto:.
					method value: #GtPdfwDocumentWriter value: #writePageLabelsInto:.
					method value: #GtPdfwPdfA2b value: #addEntriesTo:information:fileWriter:}.
			'Pages' -> {method value: #GtPdfwDocumentWriter value: #pageTree}.
			'Page' -> 
					{method value: #GtPdfwPage value: #pageDictionaryWithParent:annotations:.
					method value: #GtPdfwDeferredPage value: #deferredPageDictionaryWithParent:}.
			'Resources' -> {class value: #GtPdfwResourceNames}.
			'ExtGState' -> {class value: #GtPdfwExtGState}.
			'XObject' -> 
					{method value: #GtPdfwImage value: #imageDictionaryWithColorSpace:.
					class value: #GtPdfwSoftMask.
					method value: #GtPdfwFormContent value: #stream}.
			'Stream' -> 
					{method value: #GtPdfwStream value: #writtenDictionaryFor:encoding:.
					method value: #GtPdfwDctEncoding value: #addFilterTo:.
					method value: #GtPdfwDeflaterEncoding value: #addFilterTo:}.
			'Font' -> 
					{method value: #GtPdfwFontResource value: #type0DictionaryNamed:.
					method value: #GtPdfwFontResource value: #cidFontDictionaryNamed:}.
			'FontDescriptor'
				-> {method value: #GtPdfwFontResource value: #descriptorNamed:}.
			'CIDSystemInfo'
				-> {method value: #GtPdfwFontResource value: #cidSystemInfo}.
			'FontFile' -> {method value: #GtPdfwFontResource value: #fontFileStream}.
			'Annot' -> 
					{class value: #GtPdfwLinkAnnotation.
					method value: #GtPdfwUriTarget value: #addEntryTo:.
					method value: #GtPdfwDestinationTarget value: #addEntryTo:}.
			'Action' -> {method value: #GtPdfwUriTarget value: #addEntryTo:}.
			'Outlines' -> {method value: #GtPdfwOutline value: #writeOn:}.
			'OutlineItem' -> 
					{method value: #GtPdfwOutlineItem
						value: #dictionaryWithParent:previous:next:references:}.
			'Info' -> {class value: #GtPdfwDocumentInformation}.
			'Names'
				-> {method value: #GtPdfwDocumentWriter value: #writeNameTreeInto:}.
			'NameTree' -> {method value: #GtPdfwDocumentWriter value: #nameTree}.
			'NumberTree'
				-> {method value: #GtPdfwDocumentWriter value: #writePageLabelsInto:}.
			'PageLabel' -> {class value: #GtPdfwPageLabel}.
			'OutputIntent'
				-> {method value: #GtPdfwPdfA2b value: #outputIntentWithProfile:}.
			'Metadata' -> {method value: #GtPdfwPdfA2b value: #metadataStreamFor:}.
			'ICCProfile' -> {method value: #GtPdfwPdfA2b value: #outputProfileStream}}
]

{ #category : 'declaring' }
GtPdfsWriterSupport >> declareKeysOfNestedDictionaries [
	"A model method that also writes a dictionary of another type nested in its own: its keys are found for both types"
	self declare: 'entry Catalog /Dests'
		as: (GtPdfsNotSupported
				source: (self method: #GtPdfwDocumentWriter selector: #writeNameTreeInto:))
]

{ #category : 'declaring' }
GtPdfsWriterSupport >> declareLimitations [
	self
		limit: 'object Font Type0'
		to: 'always /Encoding /Identity-H'
		in: (self method: #GtPdfwFontResource selector: #type0DictionaryNamed:).
	self
		limit: 'object Font Type0'
		to: 'a character without a glyph in the font is drawn as .notdef, with a problem'
		in: (self method: #GtPdfwDocumentWriter
				selector: #addMissingGlyphsOf:origin:).
	self
		limit: 'object Font CIDFontType2'
		to: 'font collections (ttcf) are refused'
		in: (self method: #GtPdfwTrueTypeFile selector: #checkSfntVersion).
	self
		limit: 'filter DCTDecode'
		to: 'Huffman-coded baseline, extended or progressive JPEG data (SOF0 to SOF2) with 1 or 3 components is embedded as it is; arithmetic-coded, lossless and CMYK JPEG data is refused'
		inAll: 
			{self classSideMethod: #GtPdfwJpegImage selector: #frameOf:.
			self classSideMethod: #GtPdfwJpegImage selector: #frameAt:in:}.
	self
		limit: 'colour space DeviceGray'
		to: 'only for gray JPEG images and soft masks'
		in: (self method: #GtPdfwJpegImage selector: #colorSpaceName).
	self
		limit: 'object ExtGState'
		to: 'only constant opacity, /CA and /ca'
		in: (self method: #GtPdfwExtGState selector: #dictionary).
	self
		limit: 'conformance PDF/A-2b'
		to: 'an sRGB output intent only'
		in: (self method: #GtPdfwPdfA2b selector: #outputIntentWithProfile:)
]

{ #category : 'declaring' }
GtPdfsWriterSupport >> declareRefusalExamples [
	#('object Font Type1' 'object Font MMType1' 'entry FontDescriptor /FontFile')
		do: 
			[:each |
			refusalExamples at: each
				put: {self method: #GtPdfwFontExamples selector: #type1File}].
	#('object Font CIDFontType0' 'entry FontDescriptor /FontFile3') do: 
			[:each |
			refusalExamples at: each
				put: {self method: #GtPdfwFontExamples selector: #cffFile}].
	refusalExamples at: 'colour space DeviceCMYK'
		put: {self method: #GtPdfwImageExamples selector: #jpegWithFourComponents}
]

{ #category : 'declaring' }
GtPdfsWriterSupport >> declareStatuses [
	#('object Font Type1' 'object Font MMType1' 'object Font CIDFontType0' 'entry FontDescriptor /FontFile' 'entry FontDescriptor /FontFile3')
		do: 
			[:each |
			self declare: each
				as: (GtPdfsRefused
						source: (self method: #GtPdfwTrueTypeFile selector: #checkSfntVersion))].
	self declare: 'colour space DeviceCMYK'
		as: (GtPdfsRefused
				source: (self classSideMethod: #GtPdfwJpegImage selector: #frameAt:in:)).
	self declare: 'file structure xref table'
		as: (GtPdfsSupported
				source: (self method: #GtPdfwFileWriter selector: #writeXref)).
	self declare: 'conformance PDF/A-2b'
		as: (GtPdfsSupported source: (self classNamed: #GtPdfwPdfA2b)).
	#('entry Resources /ExtGState' 'entry Resources /Font' 'entry Resources /XObject')
		do: 
			[:each |
			self declare: each
				as: (GtPdfsSupported
						source: (self method: #GtPdfwResourceNames selector: #dictionary))].
	self declareKeysOfNestedDictionaries
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> declaredCodeReferences [
	^super declaredCodeReferences
		, (refusalExamples values flatCollect: [:each | each])
			, (typeModels values flatCollect: [:each | each])
]

{ #category : 'census' }
GtPdfsWriterSupport >> evidenceLevels [
	^
	{GtPdfsExercisedLevel new.
	GtPdfsReadBackLevel new.
	GtPdfsCheckedByOracleLevel new.
	GtPdfsCheckedByMutoolLevel new.
	GtPdfsWithFindingsLevel new.
	GtPdfsRefusalLevel new}
]

{ #category : 'support' }
GtPdfsWriterSupport >> fallbackStatus [
	^GtPdfsNotSupported sources: #()
]

{ #category : 'initialization' }
GtPdfsWriterSupport >> initialize [
	| flow |
	flow := GtPdfsLiteralFlow packageNames: self class packageNames.
	writtenOperators := flow literalsSentTo: {#writeOperator:operands: -> 1}.
	writtenNames := flow literalsSentTo: {#named: -> 1}.
	writtenKeys := flow literalsSentTo: {#at:put: -> 1}.
	typeModels := self class typeModels.
	refusalExamples := Dictionary new.
	super initialize.
	self declareRefusalExamples
]

{ #category : 'checking' }
GtPdfsWriterSupport >> keysWrittenOutsideTheCatalogOf: aSpecification [
	"Type /key for every key that a model method of the type writes but that is not an entry of the type in the catalog; /Type and /Subtype are given by the object features"
	| found |
	found := Set new.
	typeModels keysAndValuesDo: 
			[:type :models |
			writtenKeys keysAndValuesDo: 
					[:key :methods |
					((#('Type' 'Subtype') includes: key) not and: 
							[(methods
								anySatisfy: [:method | models anySatisfy: [:each | each includesMethod: method]])
									and: [(aSpecification includesFeatureAt: 'entry ' , type , ' /' , key) not]])
						ifTrue: [found add: type , ' /' , key]]].
	^(found asSortedCollection: [:a :b | GtPdfiValue string: a precedes: b])
		asArray
]

{ #category : 'census' }
GtPdfsWriterSupport >> recordsOf: aCensusExample [
	^aCensusExample writtenFiles
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> refusalExamples [
	"Feature key -> the examples that show the writer refusing it"
	^refusalExamples
]

{ #category : 'census' }
GtPdfsWriterSupport >> refusalExamplesOf: aFeature [
	^refusalExamples at: aFeature key ifAbsent: [#()]
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> sideName [
	^'Writer'
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfColorSpace: aColorSpaceFeature [
	^self statusOfName: aColorSpaceFeature family
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfDestination: aDestinationFeature [
	^self statusOfName: aDestinationFeature destinationType
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfEntry: anEntryFeature [
	^self statusOfMethods: (self
				methodsOf: anEntryFeature entryKey
				in: writtenKeys
				inType: anEntryFeature type)
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfFilter: aFilterFeature [
	^self statusOfName: aFilterFeature filter
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfName: aString [
	^self statusOfMethods: (self methodsOf: aString in: writtenNames)
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfOperator: anOperatorFeature [
	^self statusOfMethods: (self methodsOf: anOperatorFeature operator
				in: writtenOperators)
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfPredictor: aPredictorFeature [
	^self statusOfMethods: (self methodsOf: 'Predictor' in: writtenKeys)
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfSubtype: aSubtypeFeature [
	"By the name alone, as statusOfType:"
	^self statusOfName: aSubtypeFeature subtype
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfType: aTypeFeature [
	"By the name alone, unlike the reader (statusOfName:inType:): the name counts wherever the writer writes it, also as a key such as Resources /Font. No type is written today only in that way, so the status is the same"
	^self statusOfName: aTypeFeature type
]

{ #category : 'support' }
GtPdfsWriterSupport >> statusOfValue: aValueFeature [
	"A value is written in the same method as its key, by the model of the type"
	| keyMethods |
	keyMethods := self
				methodsOf: aValueFeature entryKey
				in: writtenKeys
				inType: aValueFeature type.
	^self
		statusOfMethods: ((self
				methodsOf: aValueFeature value
				in: writtenNames
				inType: aValueFeature type) select: [:each | keyMethods includes: each])
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> typeModels [
	^typeModels
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> usedKeys [
	^writtenKeys
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> writtenKeys [
	^writtenKeys
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> writtenNames [
	^writtenNames
]

{ #category : 'accessing' }
GtPdfsWriterSupport >> writtenOperators [
	^writtenOperators
]
