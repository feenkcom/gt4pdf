"
I am the examples of the catalog and of the derivation of support, which keep them up to date with the code.
"
Class {
	#name : 'GtPdfsSpecificationExamples',
	#superclass : 'Object',
	#category : 'GtPdfs-Examples',
	#package : 'GtPdfs-Examples'
}

{ #category : 'examples' }
GtPdfsSpecificationExamples >> areaFromIndicators [
	"An area is partly supported when one of its indicator features is; its sources are those of the supported indicators"
	<gtExample>
	| specification area status |
	specification := self specification.
	area := specification featureAt: 'area transparency'.
	status := specification writerSupport statusOf: area.
	self assert: status label equals: 'partly supported'.
	self
		assert: (status limitations first text includesSubstring: 'ExtGState /ca').
	self assert: status sources size > 1.
	^area
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> catalogHasEveryNamedFilter [
	"The 10 standard filters: the 9 named filters of the reader and Crypt, which the reader reports as unsupported"
	<gtExample>
	| specification filters |
	specification := self specification.
	filters := specification filterFeatures.
	self assert: filters size equals: 10.
	self assert: (GtPdfiStreamFilter namedFilterClasses
				allSatisfy: [:each | filters anySatisfy: [:filter | filter filter = each filterName]]).
	self
		assert: (specification readerSupport
				statusOf: (filters detect: [:each | each filter = 'Crypt'])) label
		equals: 'reported unsupported'.
	^filters
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> catalogHasEveryReaderOperator [
	"Annex A has 73 operators: the 71 of the reader vocabulary and ID and EI, which the reader reads as part of BI"
	<gtExample>
	| specification catalogOperators vocabulary |
	specification := self specification.
	catalogOperators := (specification operatorFeatures
				collect: [:each | each operator]) asSet.
	vocabulary := GtPdfiOperator vocabulary keys asSet.
	self assert: specification operatorFeatures size equals: 73.
	self
		assert: (vocabulary allSatisfy: [:each | catalogOperators includes: each]).
	self
		assert: (catalogOperators reject: [:each | vocabulary includes: each])
				asSortedCollection asArray
		equals: #('EI' 'ID').
	^specification operatorFeatures
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> codeReferencesExist [
	"Every class or method a status or a limitation names exists: renaming or removing it fails this example"
	<gtExample>
	| specification references |
	specification := self specification.
	references := ((specification features
				flatCollect: [:each | each codeReferences])
					, specification readerSupport declaredCodeReferences
					, specification writerSupport declaredCodeReferences) asSet.
	self assert: (references reject: [:each | each exists]) asArray equals: #().
	^references
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> declaredKeysAreInTheCatalog [
	"A declared status or a limitation of a feature the catalog does not have would never show"
	<gtExample>
	| specification keys |
	specification := self specification.
	keys := specification readerSupport declaredKeys
				, specification writerSupport declaredKeys.
	self
		assert: (keys reject: [:each | specification includesFeatureAt: each])
				asArray
		equals: #().
	^keys
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> featuresAreUnique [
	<gtExample>
	| keys |
	keys := self specification features collect: [:each | each key].
	self assert: keys asSet size equals: keys size.
	^keys
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> limitationsShow [
	"Every declared limitation shows on its feature, which is then partly supported: a limitation cannot disappear silently"
	<gtExample>
	| specification |
	specification := self specification.
	^specification sides collect: 
			[:side |
			| hidden |
			hidden := side declaredLimitations keys reject: 
							[:each |
							| status |
							status := side statusOf: (specification featureAt: each).
							status isPartlySupported and: 
									[(side declaredLimitations at: each)
										allSatisfy: [:limitation | status limitations includes: limitation]]].
			self assert: hidden asArray equals: #().
			side -> side declaredLimitations size]
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> partsKnowTheirParents [
	"Every chapter knows the specification and every section its chapter, so that their views show the reader and writer columns"
	<gtExample>
	| specification |
	specification := self specification.
	specification chapters do: 
			[:chapter |
			self assert: chapter specification == specification.
			self assert: chapter sides equals: specification sides.
			chapter sections do: [:section | self assert: section chapter == chapter]].
	self assert: (specification chapters inject: 0
				into: [:sum :each | sum + each gaps size])
		equals: specification gaps size.
	^specification chapters
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> readerDerivation [
	"A name is supported when the code that models its type reads it, in a method the reader sends outside its views and summaries, a value only when the same method reads its key, or when a registry of the reader has it; Type 3 glyph procedures are not parsed, a colour space is not looked up by its resource name, the entries of an image and the property lists of marked content are only shown, a widget annotation only picks a display label, and Identity-V is decoded but not written vertically"
	<gtExample>
	| specification reader |
	specification := self specification.
	reader := specification readerSupport.
	self assert: reader vocabulary size equals: 71.
	self
		assert: (self readerLabelOf: 'entry Page /MediaBox' in: specification)
		equals: 'supported'.
	self assert: (self readerLabelOf: 'entry Annot /P' in: specification)
		equals: 'kept as data'.
	self
		assert: (self readerLabelOf: 'value PageLabel /S /D' in: specification)
		equals: 'kept as data'.
	self assert: (self readerLabelOf: 'value Font /Encoding /WinAnsiEncoding'
				in: specification)
		equals: 'supported'.
	self assert: (self readerLabelOf: 'operator d0' in: specification)
		equals: 'kept as data'.
	self assert: (self readerLabelOf: 'colour space CalRGB' in: specification)
		equals: 'kept as data'.
	self
		assert: (self readerLabelOf: 'entry Resources /ColorSpace' in: specification)
		equals: 'kept as data'.
	self
		assert: (self readerLabelOf: 'entry Resources /Properties' in: specification)
		equals: 'kept as data'.
	self assert: (self readerLabelOf: 'operator cs' in: specification)
		equals: 'partly supported'.
	self assert: (self readerLabelOf: 'entry XObject /BitsPerComponent'
				in: specification)
		equals: 'kept as data'.
	self
		assert: (self readerLabelOf: 'entry XObject /Width' in: specification)
		equals: 'kept as data'.
	self
		assert: (self readerLabelOf: 'entry XObject /SMask' in: specification)
		equals: 'supported'.
	self assert: (self readerLabelOf: 'object Annot Widget' in: specification)
		equals: 'kept as data'.
	self assert: (self readerLabelOf: 'value Font /Encoding /Identity-V'
				in: specification)
		equals: 'partly supported'.
	^reader
]

{ #category : 'private' }
GtPdfsSpecificationExamples >> readerLabelOf: aKey in: aSpecification [
	^(aSpecification readerSupport statusOf: (aSpecification featureAt: aKey))
		label
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> refusalsHaveExamples [
	"Every feature the writer refuses names the examples that show the refusal, and only refused features do"
	<gtExample>
	| specification writer refused |
	specification := self specification.
	writer := specification writerSupport.
	refused := (specification features
				select: [:each | (writer statusOf: each) isRefused])
					collect: [:each | each key].
	self assert: refused notEmpty.
	self
		assert: (refused
				reject: [:each | (writer refusalExamples at: each ifAbsent: [#()]) notEmpty])
					asArray
		equals: #().
	self
		assert: (writer refusalExamples keys
				reject: [:each | refused includes: each]) asArray
		equals: #().
	^writer refusalExamples
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> sectionNumbersAreWellFormed [
	"A clause, an annex or ISO 19005-2; a number has one title"
	<gtExample>
	| sections titlesByNumber |
	sections := self specification sections.
	self assert: (sections allSatisfy: [:each | each hasWellFormedNumber]).
	titlesByNumber := sections groupedBy: [:each | each number].
	self assert: (titlesByNumber values
				allSatisfy: [:each | (each collect: [:section | section title]) asSet size = 1]).
	^sections
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> specification [
	"The catalog of ISO 32000-1 and PDF/A-2b, with the support of the reader and the writer derived from their code"
	<gtExample>
	| specification |
	specification := GtPdfsSpecification iso32000.
	self assert: specification chapters size equals: 9.
	self assert: specification features size > 300.
	^specification
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> statusesOfFilters [
	"Decoding filters are supported, image filters keep their data encoded; the writer embeds JPEG data as it is"
	<gtExample>
	| specification reader lzw |
	specification := self specification.
	reader := specification readerSupport.
	lzw := specification featureAt: 'filter LZWDecode'.
	self
		assert: (reader statusOf: (specification featureAt: 'filter FlateDecode'))
				label
		equals: 'supported'.
	self
		assert: (reader statusOf: (specification featureAt: 'filter DCTDecode'))
				label
		equals: 'kept as data'.
	self assert: (reader statusOf: lzw) label equals: 'supported'.
	self assert: (reader statusOf: lzw) limitations isEmpty.
	self
		assert: (specification writerSupport
				statusOf: (specification featureAt: 'filter DCTDecode')) label
		equals: 'partly supported'.
	^lzw
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> typeModelsAreComplete [
	"Every method that reads (reader) or writes (writer) a key of the catalog is in a type model or declared as not a model, by its class or by itself: a new reading or writing method fails this example until it is classified; and every type of a model is a type of the catalog, except the colour spaces of the reader"
	<gtExample>
	| specification keys types |
	specification := self specification.
	keys := specification entryKeys.
	types := (specification features flatCollect: [:each | each typeNames])
				asSet.
	specification sides
		do: [:each | self assert: (each unclassifiedMethodsUsing: keys) asArray equals: #()].
	self assert: specification readerSupport class nonModelClasses notEmpty.
	self
		assert: (specification readerSupport typeModels keys
				reject: [:each | types includes: each]) asArray
		equals: #('ColorSpace').
	self
		assert: (specification writerSupport typeModels keys
				reject: [:each | types includes: each]) asArray
		equals: #().
	^specification sides collect: [:each | each -> each class nonModelClasses]
]

{ #category : 'examples' }
GtPdfsSpecificationExamples >> writerDerivation [
	"The operators, names and keys the writer code writes are found; the catalog knows every operator and name, and every key as an entry of the type whose model writes it, except the declared keys written for another type"
	<gtExample>
	| specification writer names |
	specification := self specification.
	writer := specification writerSupport.
	names := specification pdfNames.
	self assert: writer writtenOperators notEmpty.
	self assert: writer writtenNames notEmpty.
	self assert: writer writtenKeys notEmpty.
	self assert: (writer writtenOperators keys
				allSatisfy: [:each | specification includesFeatureAt: 'operator ' , each]).
	self
		assert: (writer writtenNames keys reject: [:each | names includes: each])
				asSortedCollection asArray
		equals: #().
	self assert: (writer keysWrittenOutsideTheCatalogOf: specification)
		equals: (writer class keysWrittenOutsideTheCatalog
				asSortedCollection: [:a :b | GtPdfiValue string: a precedes: b]) asArray.
	^writer
]
