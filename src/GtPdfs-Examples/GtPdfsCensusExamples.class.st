"
I am the examples of the census; censusCheck runs every example and is slow, so it is marked noTest and run on demand.
"
Class {
	#name : 'GtPdfsCensusExamples',
	#superclass : 'Object',
	#category : 'GtPdfs-Examples',
	#package : 'GtPdfs-Examples'
}

{ #category : 'examples' }
GtPdfsCensusExamples >> censusCheck [
	"The slow check, run on demand: run every example of the reader and the writer and check that what the writer is found to support is what its examples write, that every refusal is shown by an example, and that every reader claim is exercised except the known reader test gaps; the reader is not checked in the other direction, and the weakly tested features are data, not failures"
	<gtExample>
	<noTest>
	<timeLimit: 3600000>
	| census reader writer |
	census := GtPdfsCensus gt4pdf.
	census run.
	reader := census specification readerSupport.
	writer := census specification writerSupport.
	self assert: census failedExamples asArray equals: #().
	self assert: (self keysOf: (census supportedButNotExercisedOn: writer))
		equals: #().
	self assert: (self keysOf: (census exercisedButNotSupportedOn: writer))
		equals: #().
	self assert: (self
				keysOf: (census evidences select: 
							[:each |
							(writer refusalExamplesOf: each feature) notEmpty
								and: [((each evidenceOn: writer) examplesAtLevel: GtPdfsRefusalLevel) isEmpty]]))
		equals: #().
	self assert: (self keysOf: (census supportedButNotExercisedOn: reader))
		equals: (self sortedKeys: self knownReaderTestGaps).
	^census
]

{ #category : 'examples' }
GtPdfsCensusExamples >> failedCheckGivesNoCredit [
	"An example whose check 2 fails on purpose: check 1 passed and counts for the file structure, check 2 counts for nothing"
	<gtExample>
	| census writer file |
	census := GtPdfsCensus gt4pdf.
	census
		runExamples: {GtPdfwFileWriterExamples >> #oracleRejectsWrongPageCount}.
	writer := census specification writerSupport.
	file := census examples first writtenFiles first.
	self assert: (file hasPassedCheck: 1).
	self assert: (file hasPassedCheck: 2) not.
	self
		assert: (((census
				evidenceOf: (census specification featureAt: 'file structure xref table'))
					evidenceOn: writer) examplesAtLevel: GtPdfsCheckedByOracleLevel)
				size
		equals: 1.
	self
		assert: (((census
				evidenceOf: (census specification featureAt: 'entry Pages /Kids'))
					evidenceOn: writer) examplesAtLevel: GtPdfsCheckedByOracleLevel)
				isEmpty.
	^census
]

{ #category : 'private' }
GtPdfsCensusExamples >> keysOf: aCollectionOfFeatureEvidences [
	^self sortedKeys: (aCollectionOfFeatureEvidences
				collect: [:each | each feature key])
]

{ #category : 'support' }
GtPdfsCensusExamples >> knownReaderTestGaps [
	"Reader features the code supports but no example document contains; an example that reads one removes it from this list"
	^#('file structure hybrid file' 'object Font MMType1' 'object Font CIDFontType0' 'value Font /Encoding /Identity-V' 'entry FontDescriptor /MissingWidth')
]

{ #category : 'examples' }
GtPdfsCensusExamples >> smallCensus [
	"A census of three examples: one reads a recorded document, one writes a file without reading it back, one writes a PDF/A-2b file that the oracle checks with checks 1 to 4; a recording inside an example hides what it records from the census, and the oracle checks do not verify a conformance"
	<gtExample>
	| census writer conformance evidence |
	census := GtPdfsCensus gt4pdf.
	census runExamples: 
			{GtPdfiDocumentExamples >> #documentRecording.
			GtPdfwFileWriterExamples >> #fileRecording.
			GtPdfwConformanceExamples >> #pdfA2bEmptyPage}.
	self assert: census examples size equals: 3.
	self assert: (census examples allSatisfy: [:each | each hasPassed]).
	self assert: census examples first readDocuments size equals: 1.
	self assert: census examples second writtenFiles size equals: 1.
	self assert: census examples second writtenFiles first isReadBack not.
	self
		assert: (census examples third writtenFiles allSatisfy: 
					[:each |
					each isReadBack
						and: [(each hasPassedCheck: 4) and: [(each hasPassedCheck: 5) not]]]).
	writer := census specification writerSupport.
	conformance := census specification featureAt: 'conformance PDF/A-2b'.
	evidence := (census evidenceOf: conformance) evidenceOn: writer.
	self assert: (evidence exercising collect: [:each | each method]) asArray
		equals: {GtPdfwConformanceExamples >> #pdfA2bEmptyPage}.
	self assert: (evidence examplesAtLevel: GtPdfsReadBackLevel) size equals: 1.
	self
		assert: (evidence examplesAtLevel: GtPdfsCheckedByOracleLevel) isEmpty.
	self assert: evidence hasCheck not.
	self
		assert: (((census
				evidenceOf: (census specification featureAt: 'entry Pages /Kids'))
					evidenceOn: writer) examplesAtLevel: GtPdfsCheckedByOracleLevel)
				size
		equals: 1.
	self
		assert: ((census evidenceOf: conformance)
				evidenceOn: census specification readerSupport) exercising
				size
		equals: 1.
	^census
]

{ #category : 'private' }
GtPdfsCensusExamples >> sortedKeys: aCollection [
	^(aCollection
		asSortedCollection: [:a :b | GtPdfiValue string: a precedes: b]) asArray
]

{ #category : 'examples' }
GtPdfsCensusExamples >> unrecordedPagesGiveNoOperatorCredit [
	"A streaming run records no page: checks 3 and 4 compare nothing, are not run, and give no credit; checks 1 and 2 still do"
	<gtExample>
	| census writer file |
	census := GtPdfsCensus gt4pdf.
	census runExamples: {GtPdfwFlowExamples >> #streamingFiveChapters}.
	writer := census specification writerSupport.
	file := census examples first writtenFiles first.
	self assert: (file hasPassedCheck: 1).
	self assert: (file hasPassedCheck: 2).
	self assert: (file hasPassedCheck: 3) not.
	self assert: (file hasPassedCheck: 4) not.
	#('operator Tj' 'object Font') do: 
			[:each |
			self
				assert: (((census evidenceOf: (census specification featureAt: each))
						evidenceOn: writer) examplesAtLevel: GtPdfsExercisedLevel)
						size
				equals: 1.
			self
				assert: (((census evidenceOf: (census specification featureAt: each))
						evidenceOn: writer) examplesAtLevel: GtPdfsCheckedByOracleLevel)
						isEmpty].
	^census
]
