"
I hold examples of the memory estimate and memory measurement of fixture documents, of a page and of a document diff, with the stored dump, without backend and with mutool rasters; they check the measured parts and that the estimate of a one-page document equals its measurement.
"
Class {
	#name : 'GtPdfiMemoryExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'examples' }
GtPdfiMemoryExamples >> f2EstimateEqualsMeasurement [
	"INSTRUCTIONS §7.9: a document of at most 8 pages is sampled completely"
	<gtExample>
	| document estimate measurement |
	document := GtPdfiFixtures document: 'f2-shapes-and-text'.
	estimate := document memoryEstimate.
	measurement := document memoryMeasurement.
	self assert: estimate sampledPageCount equals: 1.
	self assert: estimate pageCount equals: 1.
	self assert: estimate totalObjects equals: measurement totalObjects.
	self assert: estimate totalBytes equals: measurement totalBytes.
	^estimate
]

{ #category : 'examples' }
GtPdfiMemoryExamples >> f2Measurement [
	"INSTRUCTIONS §7.9: the parts in order, adding up to one walk of the document without stops"
	<gtExample>
	| document measurement whole |
	document := GtPdfiFixtures document: 'f2-shapes-and-text'.
	measurement := document memoryMeasurement.
	self assert: (measurement parts collect: [:each | each name]) asArray
		equals: #('Document' 'Rasters' 'Backend objects' 'Page contents' 'Glyphs' 'Other backend events' 'Attribution').
	whole := GtPdfiMemoryWalk new
				part: 'whole'
				source: 'whole'
				roots: {document}
				stops: #().
	self assert: measurement totalObjects equals: whole objects.
	self assert: measurement totalBytes equals: whole bytes.
	self assert: (measurement partNamed: 'Glyphs') objects > 0.
	self assert: (measurement partNamed: 'Attribution') objects > 0.
	self
		assert: (((measurement partNamed: 'Rasters') classes
				collect: [:each | each className]) includes: #ByteArray)
				not.
	self assert: (measurement sources collect: [:each | each source]) asSet
		equals: #('object model' 'PNG rasters' 'mutool glyphs' 'other mutool data')
				asSet.
	^measurement
]

{ #category : 'examples' }
GtPdfiMemoryExamples >> f2PageEstimateEqualsMeasurement [
	"INSTRUCTIONS §7.9: the estimate of a page is its measurement"
	<gtExample>
	| page estimate measurement |
	page := (GtPdfiFixtures document: 'f2-shapes-and-text') pages first.
	estimate := page memoryEstimate.
	measurement := page memoryMeasurement.
	self assert: estimate totalObjects equals: measurement totalObjects.
	self assert: estimate totalBytes equals: measurement totalBytes.
	^estimate
]

{ #category : 'examples' }
GtPdfiMemoryExamples >> f2PageMeasurement [
	"INSTRUCTIONS §7.9: a page shows what it adds to its document"
	<gtExample>
	| document measurement documentMeasurement pageParts |
	document := GtPdfiFixtures document: 'f2-shapes-and-text'.
	measurement := document pages first memoryMeasurement.
	documentMeasurement := document memoryMeasurement.
	self assert: (measurement parts collect: [:each | each name]) asArray
		equals: #('Rasters' 'Page contents' 'Glyphs' 'Other backend events' 'Attribution').
	self assert: measurement totalObjects < documentMeasurement totalObjects.
	pageParts := (documentMeasurement parts allButFirst: 3)
				, {documentMeasurement partNamed: 'Rasters'}.
	self assert: measurement totalObjects
		equals: (pageParts inject: 0 into: [:sum :each | sum + each objects]).
	^measurement
]

{ #category : 'examples' }
GtPdfiMemoryExamples >> f2RastersByMutool [
	"INSTRUCTIONS §7.9: at raster scale 1 the Rasters part holds the PNG bytes of the page"
	<gtExample>
	| backend document measurement rasters |
	backend := GtPdfiMutoolBackend rasterScale: 1.
	backend isAvailable ifFalse: [^backend].
	document := GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 by mutool'
				backend: backend.
	measurement := document memoryMeasurement.
	rasters := measurement partNamed: 'Rasters'.
	self assert: rasters source equals: 'PNG rasters'.
	self assert: rasters bytes > document pages first raster pngBytes size.
	self assert: ((rasters classes collect: [:each | each className])
				includes: #ByteArray).
	^measurement
]

{ #category : 'examples' }
GtPdfiMemoryExamples >> f2WithoutBackend [
	<gtExample>
	| measurement |
	measurement := (GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 without backend'
				backend: GtPdfiNoBackend new) memoryMeasurement.
	self assert: (measurement partNamed: 'Glyphs') objects equals: 0.
	self assert: (measurement partNamed: 'Page contents') objects > 0.
	^measurement
]

{ #category : 'examples' }
GtPdfiMemoryExamples >> f8DiffMeasurement [
	"INSTRUCTIONS §7.9: the diff's own part, then the parts of both documents"
	<gtExample>
	| diff measurement names |
	diff := GtPdfiDocumentDiff from: (GtPdfiFixtures document: 'f8-changed-a')
				to: (GtPdfiFixtures document: 'f8-changed-b').
	measurement := diff memoryMeasurement.
	names := (measurement parts collect: [:each | each name]) asArray.
	self assert: names first equals: 'Diff'.
	self assert: (names includes: 'A: Document').
	self assert: (names includes: 'B: Attribution').
	self assert: names size equals: 15.
	self assert: (measurement partNamed: 'Diff') objects > 0.
	self assert: diff memoryEstimate totalObjects
		equals: measurement totalObjects.
	^measurement
]
