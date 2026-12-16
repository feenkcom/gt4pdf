"
I hold examples that open every GT view of representative objects of the model, the mutool backend, the diffs and the examples, and check that every class with a gtView method in the GtPdfi packages has a representative.
"
Class {
	#name : 'GtPdfiViewsExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiViewsExamples >> assertViewsOf: aCollection [
	aCollection do: [:each | self assertObjectPhlowViewsFor: each].
	^aCollection
]

{ #category : 'support' }
GtPdfiViewsExamples >> backendRepresentatives [
	| document check |
	document := GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 by mutool with raster'
				backend: (GtPdfiMutoolBackend rasterScale: 1).
	check := GtPdfiCorpusCheck
				corpus: GtPdfiFileCorpus new
				phase: 1
				keys: #('c01-graphics.pdf').
	^(OrderedCollection new)
		add: document pages first;
		add: document pages first raster;
		add: check;
		addAll: check results;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> contentRepresentatives [
	| f2 f3 f5 page5 invocation |
	f2 := (GtPdfiFixtures document: 'f2-shapes-and-text') pages first contents.
	f3 := (GtPdfiFixtures document: 'f3-incremental-update') pages first
				contents.
	page5 := (GtPdfiFixtures document: 'f5-form-and-widget') pages first.
	invocation := page5 contents formInvocations first.
	^(OrderedCollection new)
		add: f2;
		add: f3;
		add: invocation contents;
		add: page5 appearanceContents first;
		add: (GtPdfiStandaloneFormContents form: invocation contents form);
		add: f2 nodes first;
		add: page5 appearanceContents first nodes last;
		add: GtPdfiContentExamples new interleavedMarkedContentAndSave nodes first;
		add: invocation;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> coveredViewClasses [
	^(GtPdfiMutoolBackend rasterScale: 1) isAvailable
		ifTrue: [self viewClasses asArray]
		ifFalse: 
			[(self viewClasses
				reject: [:each | self viewClassesNeedingMutool includes: each]) asArray]
]

{ #category : 'support' }
GtPdfiViewsExamples >> diffRepresentatives [
	"The corpus pair p3 adds a page in an incremental update, so its last page diff is a page only in B"
	| examples rasterDiff pageDiff objectDiff corpus updateDiff |
	examples := GtPdfiDiffExamples new.
	rasterDiff := examples rasterDiffOf: 'f8-changed-a' and: 'f8-changed-b'.
	pageDiff := rasterDiff pageDiffs first.
	objectDiff := examples f2ToF3ObjectDiff.
	corpus := GtPdfiFileCorpus new.
	updateDiff := GtPdfiDocumentDiff from: (GtPdfiDocument
						bytes: (corpus bytesOf: 'p3-update-once.pdf')
						name: 'p3-update-once without backend'
						backend: GtPdfiNoBackend new)
				to: (GtPdfiDocument
						bytes: (corpus bytesOf: 'p3-update-twice.pdf')
						name: 'p3-update-twice without backend'
						backend: GtPdfiNoBackend new).
	^(OrderedCollection new)
		add: rasterDiff;
		add: pageDiff;
		add: pageDiff contentDiff;
		add: pageDiff pixelDiff;
		add: examples f8CellDiff;
		add: (GtPdfiPixelComparison
					point: 10 @ 140
					valueA: 16rFF0000FF
					valueB: 16rFFFF0000);
		add: objectDiff;
		add: objectDiff differences first;
		add: objectDiff differences second change;
		add: GtPdfiNoiseRule defaultRules second;
		add: examples f7ContentDiff movedBlocks first;
		add: examples f8ContentDiff changedOperations first;
		add: examples fixturePixelDiffWithoutRasters;
		add: updateDiff pageDiffs first;
		add: updateDiff pageDiffs last;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> documentsOfFixtures: aCollection [
	^aCollection collect: [:each | GtPdfiFixtures document: each]
]

{ #category : 'support' }
GtPdfiViewsExamples >> filterRepresentatives [
	| filters streams |
	filters := GtPdfiFilterExamples new.
	streams := filters imageViewsOfStreams.
	^(OrderedCollection new)
		add: filters encodedJpegImage;
		add: filters damagedJpegImageView;
		add: filters encodedJpxImage;
		add: filters chainedStreamsImage;
		add: streams first;
		add: streams second;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> firstHalfOf: aCollection [
	^aCollection first: (aCollection size + 1) // 2
]

{ #category : 'support' }
GtPdfiViewsExamples >> memoryRepresentatives [
	| document |
	document := GtPdfiFixtures document: 'f2-shapes-and-text'.
	^(OrderedCollection new)
		add: document memoryEstimate;
		add: document memoryMeasurement;
		add: (document memoryMeasurement partNamed: 'Glyphs');
		yourself
]

{ #category : 'representatives' }
GtPdfiViewsExamples >> nullObjectRepresentatives [
	| document page |
	document := GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f5-form-and-widget')
				name: 'f5 without backend'
				backend: GtPdfiNoBackend new.
	page := document pages first.
	^(OrderedCollection new)
		add: document;
		add: page;
		add: document dump;
		add: page pageDump;
		add: (document table resolve: 99);
		add: (GtPdfiMissingFont name: 'F9');
		add: (GtPdfiMissingXObject name: 'X9');
		add: GtPdfiNoAppearance new;
		add: GtPdfiNoRange new;
		add: (GtPdfiFailedPageDump number: 1 file: 'pages/0001.json');
		add: (GtPdfiFixtures document: 'f1-minimal') pages first contents;
		add: page rendering;
		add: GtPdfiDumpReaderExamples new f2Dump pages first sources first events
					first sourceRendering;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> objectRepresentatives [
	| f2 f3 f4 f6 f9 |
	f2 := GtPdfiFixtures document: 'f2-shapes-and-text'.
	f3 := GtPdfiFixtures document: 'f3-incremental-update'.
	f4 := GtPdfiFixtures document: 'f4-broken-xref-offsets'.
	f6 := GtPdfiFixtures document: 'f6-object-streams'.
	f9 := GtPdfiFixtures document: 'f9-predictor-and-filters'.
	^(OrderedCollection new)
		add: (f2 table resolve: 3);
		add: (f6 table resolve: 2);
		add: (f2 scan table resolve: 3) value;
		add: (f2 table resolve: 3) value;
		add: (f2 table resolve: 4) value;
		add: (f6 table resolve: 6) value;
		add: (f9 scan table resolve: 5) value;
		add: f3 trailer;
		add: f6 scan revisions first trailer;
		add: (f4 findingsOfClass: GtPdfiXrefOffsetDriftFinding) first;
		add: (f4 findingsOfClass: GtPdfiBackendRepairedFinding) first;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> operationRepresentatives [
	| f2 f3 f10 |
	f2 := (GtPdfiFixtures document: 'f2-shapes-and-text') pages first contents.
	f3 := (GtPdfiFixtures document: 'f3-incremental-update') pages first
				contents.
	f10 := (GtPdfiFixtures document: 'f10-inline-images') pages first contents.
	^(OrderedCollection new)
		add: (f2 operations at: 5);
		add: (f2 operations at: 11);
		add: (f3 operations at: 13);
		add: (f10 operations at: 3);
		add: (f2 operations at: 6) operator;
		add: (f2 operations at: 2) operator;
		add: (f2 operations at: 11) stateAfter;
		add: GtPdfiContentExamples new mixedWidthCodespace;
		add: GtPdfiContentExamples new leftoverOperands;
		yourself
]

{ #category : 'representatives' }
GtPdfiViewsExamples >> operationTypeRepresentatives [
	"One f11 operation of each type (the inline image is in operationRepresentatives), and f5's form Do"
	| operations |
	operations := (GtPdfiFixtures document: 'f11-typed-a') pages first
				operations.
	^((#(13 12 11 10 2 18 5 1 6 28 7 24 30 0 32)
		collect: [:each | operations at: each + 1]) asOrderedCollection)
		add: ((GtPdfiFixtures document: 'f5-form-and-widget') pages first
					operations at: 3);
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> part: anIndex of: aCount in: aCollection [
	| size |
	size := (aCollection size + aCount - 1) // aCount.
	^aCollection copyFrom: (anIndex - 1) * size + 1
		to: (anIndex * size min: aCollection size)
]

{ #category : 'representatives' }
GtPdfiViewsExamples >> renderingRepresentatives [
	| f2 f5 widget textEvent |
	f2 := GtPdfiAttributionExamples new f2Rendering.
	f5 := (GtPdfiFixtures document: 'f5-form-and-widget') pages first
				rendering.
	widget := f5 sourceRenderings second.
	textEvent := widget sourceDump events
				detect: [:each | each glyphs notEmpty].
	^(OrderedCollection new)
		add: f5;
		add: widget;
		add: widget attribution;
		add: (f2 pointQueryAt: 24 @ 46);
		add: f2 actualUnits third;
		add: f5 sourceRenderings first expectedUnits first;
		add: widget expectedUnits third;
		add: widget matches second;
		add: (f2 areaOf: (f2 page contents operations at: 6));
		add: textEvent;
		add: textEvent glyphs first;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> representatives [
	^(OrderedCollection new)
		addAll: self scanRepresentatives;
		addAll: self objectRepresentatives;
		addAll: self structureRepresentatives;
		addAll: self nullObjectRepresentatives;
		addAll: self backendRepresentatives;
		addAll: self contentRepresentatives;
		addAll: self operationRepresentatives;
		addAll: self renderingRepresentatives;
		addAll: self diffRepresentatives;
		addAll: self operationTypeRepresentatives;
		addAll: self typedChangeRepresentatives;
		addAll: self typedNullObjectRepresentatives;
		addAll: self textRepresentatives;
		addAll: self memoryRepresentatives;
		addAll: self filterRepresentatives;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> scanRepresentatives [
	| f2 f3 f4 f6 |
	f2 := GtPdfiFixtures scan: 'f2-shapes-and-text'.
	f3 := GtPdfiFixtures scan: 'f3-incremental-update'.
	f4 := GtPdfiFixtures scan: 'f4-broken-xref-offsets'.
	f6 := GtPdfiFixtures scan: 'f6-object-streams'.
	^(OrderedCollection new)
		add: f2 file;
		add: (f6 table resolve: 5) value decoded;
		add: (f2 table resolve: 3) range;
		add: f3;
		add: f3 revisions last;
		add: f2 segments first;
		add: (f2 segments at: 8);
		add: (f2 segments at: 12);
		add: (f3 segments at: 24);
		add: f4 xrefSections first;
		add: (f4 xrefSections first entries at: 2);
		add: f6 xrefSections first;
		add: (f6 xrefSections first entries at: 3);
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> secondHalfOf: aCollection [
	^aCollection allButFirst: (aCollection size + 1) // 2
]

{ #category : 'support' }
GtPdfiViewsExamples >> structureRepresentatives [
	| f2 f4 f5 page text |
	f2 := GtPdfiFixtures document: 'f2-shapes-and-text'.
	f4 := GtPdfiFixtures document: 'f4-broken-xref-offsets'.
	f5 := GtPdfiFixtures document: 'f5-form-and-widget'.
	page := f5 pages first.
	text := f2 pages first pageDump sources first events at: 3.
	^(OrderedCollection new)
		add: page;
		add: page resources;
		add: page resources entries first;
		add: f2 fonts first;
		add: f5 xObjects first;
		add: page annotations first;
		add: f4 dump;
		add: f4 dump runRecord;
		add: page pageDump;
		add: (page pageDump sources at: 2);
		add: page pageDump sources first events first;
		add: text;
		add: text glyphs first;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> textRepresentatives [
	| examples f20 type0 agreement mismatch |
	examples := GtPdfiTextExamples new.
	f20 := examples f20Texts.
	type0 := (f20 pages first operations at: 13) stateBefore font.
	agreement := (GtPdfiFixtures document: 'f20-to-unicode') textAgreement.
	mismatch := GtPdfiTextMismatch
				unit: agreement document pages first rendering sourceRenderings first
						expectedUnits first
				fontText: 'a'
				backendText: 'b'.
	^(OrderedCollection new)
		add: (f20 pages first operations at: 4) stateBefore font textMap;
		add: type0 textMap;
		add: type0 descendant textMap;
		add: examples f21SimpleFontTextMaps first;
		add: type0 textMap codeTexts first;
		add: GtPdfiNoCodeText new;
		add: agreement;
		add: mismatch;
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> typedChangeRepresentatives [
	| examples diff |
	examples := GtPdfiOperationTypeExamples new.
	diff := examples f11ContentDiff.
	^(OrderedCollection new)
		addAll: (#('Tj' 'Td' 'rg' 'Tf' 'cm')
					collect: [:each | examples changedOperationOf: each]);
		add: diff deletedOperations first;
		add: diff insertedOperations first;
		add: diff changeCategories first;
		add: (examples changedOperationOf: 'Tj') operationA shownCharacters first;
		add: diff picture asPageA;
		yourself
]

{ #category : 'representatives' }
GtPdfiViewsExamples >> typedNullObjectRepresentatives [
	"Null objects of the phase-5 forward views, and a text-showing and a text-positioning operation without a rendering"
	| operations unrendered |
	operations := (GtPdfiFixtures document: 'f11-typed-a') pages first
				operations.
	unrendered := (GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 without backend'
				backend: GtPdfiNoBackend new) pages
				first operations.
	^(OrderedCollection new)
		add: GtPdfiNoBlock new;
		add: GtPdfiNoGlyph new;
		add: GtPdfiNoOperation new;
		add: (operations at: 25) formInvocation;
		add: (unrendered at: 11);
		add: (unrendered at: 10);
		yourself
]

{ #category : 'support' }
GtPdfiViewsExamples >> viewClasses [
	^((#('GtPdfi-Model' 'GtPdfi-Mutool' 'GtPdfi-Examples')
		flatCollect: [:each | each asPackage definedClasses])
			select: [:each | each methods anySatisfy: [:method | method hasPragmaNamed: #gtView]])
			asSortedCollection: [:a :b | a name <= b name]
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewClassesCovered [
	<gtExample>
	| representatives |
	representatives := self representatives.
	^self coveredViewClasses collect: 
			[:class |
			self assert: (representatives
						anySatisfy: [:each | each class includesBehavior: class])
				description: [class name , ' has no representative'].
			class
				-> (representatives detect: [:each | each class includesBehavior: class])]
]

{ #category : 'support' }
GtPdfiViewsExamples >> viewClassesNeedingMutool [
	^Array
		with: GtPdfiCellDiff
		with: GtPdfiCorpusEntry
		with: GtPdfiPixelDiff
		with: GtPdfiRaster
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsBackendRepresentatives [
	<gtExample>
	^self assertViewsOf: self backendRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsContentRepresentatives [
	<gtExample>
	^self assertViewsOf: self contentRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsDiffRepresentativesPart1 [
	<gtExample>
	^self assertViewsOf: (self firstHalfOf: self diffRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsDiffRepresentativesPart2 [
	<gtExample>
	^self assertViewsOf: (self secondHalfOf: self diffRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsFilterRepresentatives [
	<gtExample>
	^self assertViewsOf: self filterRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsFixtureDocumentsPart1 [
	<gtExample>
	^self assertViewsOf: (self
				documentsOfFixtures: (GtPdfiFixtures fixtureNames first: 6))
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsFixtureDocumentsPart2 [
	<gtExample>
	^self assertViewsOf: (self
				documentsOfFixtures: (GtPdfiFixtures fixtureNames last: 6))
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsFixtureDocumentsPart3 [
	<gtExample>
	^self
		assertViewsOf: (self documentsOfFixtures: GtPdfiFixtures typedFixtureNames)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsFixtureDocumentsPart4 [
	<gtExample>
	^self
		assertViewsOf: (self
				documentsOfFixtures: (GtPdfiFixtures laterFixtureNames first: 8))
					, GtPdfiDumpReaderExamples new f12DumpCharacterContinuations
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsFixtureDocumentsPart5 [
	<gtExample>
	^self assertViewsOf: (self
				documentsOfFixtures: (GtPdfiFixtures laterFixtureNames allButFirst: 8))
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsMemoryRepresentatives [
	<gtExample>
	^self assertViewsOf: self memoryRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsNullObjects [
	<gtExample>
	^self assertViewsOf: self nullObjectRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsObjectRepresentativesPart1 [
	<gtExample>
	^self assertViewsOf: (self firstHalfOf: self objectRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsObjectRepresentativesPart2 [
	<gtExample>
	^self assertViewsOf: (self secondHalfOf: self objectRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsOperationRepresentatives [
	<gtExample>
	^self assertViewsOf: self operationRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsOperationTypeRepresentativesPart1 [
	<gtExample>
	^self assertViewsOf: (self
				part: 1
				of: 3
				in: self operationTypeRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsOperationTypeRepresentativesPart2 [
	<gtExample>
	^self assertViewsOf: (self
				part: 2
				of: 3
				in: self operationTypeRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsOperationTypeRepresentativesPart3 [
	<gtExample>
	^self assertViewsOf: (self
				part: 3
				of: 3
				in: self operationTypeRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsRenderingRepresentatives [
	<gtExample>
	^self assertViewsOf: self renderingRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsScanRepresentativesPart1 [
	<gtExample>
	^self assertViewsOf: (self firstHalfOf: self scanRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsScanRepresentativesPart2 [
	<gtExample>
	^self assertViewsOf: (self secondHalfOf: self scanRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsStructureRepresentativesPart1 [
	<gtExample>
	^self assertViewsOf: (self firstHalfOf: self structureRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsStructureRepresentativesPart2 [
	<gtExample>
	^self assertViewsOf: (self secondHalfOf: self structureRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsTextRepresentatives [
	<gtExample>
	^self assertViewsOf: self textRepresentatives
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsTypedChangeRepresentativesPart1 [
	<gtExample>
	^self assertViewsOf: (self firstHalfOf: self typedChangeRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsTypedChangeRepresentativesPart2 [
	<gtExample>
	^self assertViewsOf: (self secondHalfOf: self typedChangeRepresentatives)
]

{ #category : 'examples' }
GtPdfiViewsExamples >> viewsTypedNullObjects [
	<gtExample>
	^self assertViewsOf: self typedNullObjectRepresentatives
]
