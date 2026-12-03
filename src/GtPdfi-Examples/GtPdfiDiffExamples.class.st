"
I hold examples of document diffs of fixtures: object diffs and noise rules, content diffs with same, moved, changed, inserted and deleted blocks, page change descriptions, and pixel and cell diffs. The pixel examples rebuild the fixtures with mutool at raster scale 1, because the stored fixture dumps have no rasters.
"
Class {
	#name : 'GtPdfiDiffExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'examples' }
GtPdfiDiffExamples >> defaultNoiseRules [
	<gtExample>
	| rules |
	rules := GtPdfiNoiseRule defaultRules.
	self assert: rules size equals: 6.
	self assert: ((rules collect: [:each | each description])
				includes: '/ModDate of the Info dictionary').
	^rules
]

{ #category : 'support' }
GtPdfiDiffExamples >> diffWithoutBackendFrom: aName to: anotherName [
	^GtPdfiDocumentDiff from: (GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: aName)
				name: aName
				backend: GtPdfiNoBackend new)
		to: (GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: anotherName)
				name: anotherName
				backend: GtPdfiNoBackend new)
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f2ToF3ContentDiff [
	"EXPECTED-FACTS f3: f2's operations followed by g re f, each its own top-level block"
	<gtExample>
	| diff |
	diff := (GtPdfiDocumentDiff
				from: (GtPdfiFixtures document: 'f2-shapes-and-text')
				to: (GtPdfiFixtures document: 'f3-incremental-update')) pageDiffs
				first contentDiff.
	self assert: (diff blockChanges collect: [:each | each kindName]) asArray
		equals: #('same' 'same' 'inserted' 'inserted' 'inserted').
	self
		assert: (diff insertedOperations collect: [:each | each operatorName])
				asArray
		equals: #('g' 're' 'f').
	self assert: diff blockChanges last areaInB bounds asArray
		equals: #(150 20 180 50).
	self assert: diff blockChanges last areaInA class equals: GtPdfiNoArea.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f2ToF3ObjectDiff [
	<gtExample>
	| diff prev size |
	diff := (GtPdfiDocumentDiff
				from: (GtPdfiFixtures document: 'f2-shapes-and-text')
				to: (GtPdfiFixtures document: 'f3-incremental-update')) objectDiff.
	self assert: (diff differences collect: [:each | each path]) asArray
		equals: #('trailer/Prev' 'trailer/Size').
	prev := diff differences first change.
	self assert: prev class equals: GtPdfiAddedValue.
	self assert: prev value class equals: GtPdfiInteger.
	self assert: prev value value equals: 472.
	size := diff differences second change.
	self assert: size class equals: GtPdfiChangedValue.
	self assert: size before value equals: 6.
	self assert: size after value equals: 7.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f2ToF4ObjectDiff [
	"f4 has the bytes of f2 with broken xref offsets; MuPDF repairs it, so the objects are the same"
	<gtExample>
	| diff |
	diff := (GtPdfiDocumentDiff
				from: (GtPdfiFixtures document: 'f2-shapes-and-text')
				to: (GtPdfiFixtures document: 'f4-broken-xref-offsets')) objectDiff.
	self assert: diff differences isEmpty.
	^diff
]

{ #category : 'support' }
GtPdfiDiffExamples >> f2WithId: aHexString [
	"f2 with a trailer /ID; scanned only, so the trailer is the one of the bytes"
	| text |
	text := (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text') asString
				copyReplaceAll: '/Size 6'
				with: '/Size 6 /ID [<' , aHexString , '> <' , aHexString , '>]'.
	^GtPdfiDocument
		bytes: text asByteArray
		name: 'f2 with /ID ' , aHexString
		backend: GtPdfiNoBackend new
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f3ToF2ContentDiff [
	<gtExample>
	| diff |
	diff := (GtPdfiDocumentDiff
				from: (GtPdfiFixtures document: 'f3-incremental-update')
				to: (GtPdfiFixtures document: 'f2-shapes-and-text')) pageDiffs
				first contentDiff.
	self assert: (diff blockChanges collect: [:each | each kindName]) asArray
		equals: #('same' 'same' 'deleted' 'deleted' 'deleted').
	self assert: (diff deletedOperations collect: [:each | each operatorName])
				asArray
		equals: #('g' 're' 'f').
	self assert: diff blockChanges last areaInA bounds asArray
		equals: #(150 20 180 50).
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f7ContentDiff [
	"EXPECTED-FACTS f7: the same two blocks in the opposite order give exactly one moved block"
	<gtExample>
	| diff moved |
	diff := self f7DocumentDiff pageDiffs first contentDiff.
	self assert: diff blocksA size equals: 2.
	self assert: diff blocksB size equals: 2.
	self assert: diff movedBlocks size equals: 1.
	moved := diff movedBlocks first.
	self assert: moved blockA firstIndex equals: 0.
	self assert: moved blockA lastIndex equals: 4.
	self assert: moved blockB firstIndex equals: 5.
	self assert: moved blockB lastIndex equals: 9.
	self assert: diff changedOperations isEmpty.
	self assert: diff deletedOperations isEmpty.
	self assert: diff insertedOperations isEmpty.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f7DocumentDiff [
	"EXPECTED-FACTS f7: page /Contents is skipped by the object diff, there is no Info dictionary and no /ID"
	<gtExample>
	| diff |
	diff := GtPdfiDocumentDiff from: (GtPdfiFixtures document: 'f7-moved-a')
				to: (GtPdfiFixtures document: 'f7-moved-b').
	self assert: diff objectDiff differences isEmpty.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f7PixelDiff [
	"EXPECTED-FACTS f7: the blocks do not overlap, so their order is invisible"
	<gtExample>
	| diff |
	diff := (self rasterDiffOf: 'f7-moved-a' and: 'f7-moved-b') pageDiffs
				first pixelDiff.
	(GtPdfiMutoolBackend rasterScale: 1) isAvailable
		ifTrue: 
			[self assert: diff class equals: GtPdfiPixelDiff.
			self assert: diff cells isEmpty]
		ifFalse: [self assert: diff class equals: GtPdfiNoPixelDiff].
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f8CellDiff [
	"EXPECTED-FACTS f8: the first differing cell, where the blue rectangle turned red; 2500 differing pixels in all"
	<gtExample>
	| pixelDiff |
	pixelDiff := self f8PixelDiff.
	^(GtPdfiMutoolBackend rasterScale: 1) isAvailable
		ifTrue: 
			[| cellDiffs cellDiff |
			cellDiffs := pixelDiff cellDiffs.
			self assert: (cellDiffs inject: 0
						into: [:sum :each | sum + each pixelDifferences size])
				equals: 2500.
			cellDiff := cellDiffs first.
			self assert: cellDiff cell equals: 0 @ 8.
			self assert: cellDiff extent equals: 16 @ 16.
			self assert: cellDiff pixelDifferences size equals: 24.
			self assert: cellDiff pixelDifferences first point equals: 10 @ 140.
			self
				assert: (cellDiff pixelDifferences
						collect: [:each | each hexA -> each hexB]) asSet
						asArray
				equals: (Array with: '#0000FF' -> '#FF0000').
			self assert: cellDiff largestDelta equals: 255.
			cellDiff]
		ifFalse: [pixelDiff]
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f8ContentDiff [
	<gtExample>
	| diff changed |
	diff := self f8DocumentDiff pageDiffs first contentDiff.
	self assert: diff blocksA size equals: 3.
	self assert: diff blocksB size equals: 3.
	self assert: diff changedOperations size equals: 1.
	changed := diff changedOperations first.
	self assert: changed operationA index equals: 0.
	self assert: changed operationA name equals: 'rg'.
	self assert: changed operationA operandsKey equals: '0 0 1'.
	self assert: changed operationB operandsKey equals: '1 0 0'.
	"EXPECTED-FACTS f8: the changed rg owns no events, so its own area is empty"
	self assert: changed areaInA class equals: GtPdfiNoArea.
	self assert: changed areaInB class equals: GtPdfiNoArea.
	self assert: diff movedBlocks isEmpty.
	self assert: diff deletedOperations isEmpty.
	self assert: diff insertedOperations isEmpty.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f8DocumentDiff [
	<gtExample>
	| diff |
	diff := GtPdfiDocumentDiff from: (GtPdfiFixtures document: 'f8-changed-a')
				to: (GtPdfiFixtures document: 'f8-changed-b').
	self assert: diff objectDiff differences isEmpty.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> f8PixelDiff [
	"EXPECTED-FACTS f8: the colour change shows in the pixel diff, 16 cells i 0-3, j 8-11 of the 200 x 200 raster"
	<gtExample>
	| diff |
	diff := (self rasterDiffOf: 'f8-changed-a' and: 'f8-changed-b') pageDiffs
				first pixelDiff.
	(GtPdfiMutoolBackend rasterScale: 1) isAvailable
		ifTrue: 
			[self assert: diff class equals: GtPdfiPixelDiff.
			self assert: diff pageA raster width equals: 200.
			self assert: diff cells size equals: 16.
			self assert: (diff cells collect: [:each | each x]) asSet
				equals: (0 to: 3) asSet.
			self assert: (diff cells collect: [:each | each y]) asSet
				equals: (8 to: 11) asSet]
		ifFalse: [self assert: diff class equals: GtPdfiNoPixelDiff].
	^diff
]

{ #category : 'support' }
GtPdfiDiffExamples >> fixture: aName backend: aBackend [
	^GtPdfiDocument
		bytes: (GtPdfiFixtures sourceBytes: aName)
		name: aName
		backend: aBackend
]

{ #category : 'examples' }
GtPdfiDiffExamples >> fixturePixelDiffWithoutRasters [
	"The fixture dumps were produced at raster scale 0"
	<gtExample>
	| diff |
	diff := self f8DocumentDiff pageDiffs first pixelDiff.
	self assert: diff class equals: GtPdfiNoPixelDiff.
	self assert: diff cells isEmpty.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> pageChangesDescriptions [
	"INSTRUCTIONS §10: the Page changes view of a document diff, without a backend layer"
	<gtExample>
	| rowsOf corpus apostrophes |
	rowsOf :=
			[:diff |
			diff pageDiffs collect: 
					[:each |
					Array
						with: each operationsDescription
						with: each changesDescription
						with: each categoriesDescription
						with: each textChangesDescription]].
	apostrophes := self diffWithoutBackendFrom: 'f22-apostrophe-a'
				to: 'f22-apostrophe-b'.
	self assert: ((rowsOf value: apostrophes) first first: 3) asArray
		equals: #('7 -> 7' '3 changed' 'text changed 2, text moved 1').
	self assert: (GtPdfiTextEncodings
				unicodeDescriptionOf: (rowsOf value: apostrophes) first last)
		equals: (GtPdfiTextEncodings
				unicodeDescriptionOf: 'l''ami -> l'
						, (String with: (Character value: 16r2019)) , 'ami; d''Anne -> d'
						, (String with: (Character value: 16r2019)) , 'Anne').
	self
		assert: (rowsOf
				value: (self diffWithoutBackendFrom: 'f8-changed-a' to: 'f8-changed-b'))
					first asArray
		equals: #('3 -> 3' '1 changed' 'colour changed 1' '').
	self
		assert: (rowsOf
				value: (self diffWithoutBackendFrom: 'f7-moved-a' to: 'f7-moved-b')) first
				asArray
		equals: #('10 -> 10' '1 moved block' '' '').
	corpus := GtPdfiFileCorpus new.
	self
		assert: (rowsOf
				value: (GtPdfiDocumentDiff from: (GtPdfiDocument
								bytes: (corpus bytesOf: 'p3-update-once.pdf')
								name: 'p3-update-once'
								backend: GtPdfiNoBackend new)
						to: (GtPdfiDocument
								bytes: (corpus bytesOf: 'p3-update-twice.pdf')
								name: 'p3-update-twice'
								backend: GtPdfiNoBackend new)))
					asArray
		equals: (Array
				with: #('5 -> 5' 'no change' '' '')
				with: #('8 -> 8' 'no change' '' '')
				with: #('only in B (p3-update-twice)' '' '' '')).
	^apostrophes
]

{ #category : 'support' }
GtPdfiDiffExamples >> rasterDiffOf: aName and: anotherName [
	"INSTRUCTIONS §8.4: the pixel facts need documents built by mutool at raster scale 1 (the fixture dumps have no rasters)"
	| backend |
	backend := GtPdfiMutoolBackend rasterScale: 1.
	^GtPdfiDocumentDiff from: (self fixture: aName backend: backend)
		to: (self fixture: anotherName backend: backend)
]

{ #category : 'examples' }
GtPdfiDiffExamples >> trailerIdIsNoise [
	<gtExample>
	| diff |
	diff := GtPdfiDocumentDiff from: (self f2WithId: 'aa')
				to: (self f2WithId: 'bb').
	self assert: diff objectDiff differences isEmpty.
	^diff
]

{ #category : 'examples' }
GtPdfiDiffExamples >> trailerIdWithoutNoiseRules [
	"INSTRUCTIONS §8.1: a diff with a noise rule omitted reports those differences"
	<gtExample>
	| diff |
	diff := GtPdfiDocumentDiff
				from: (self f2WithId: 'aa')
				to: (self f2WithId: 'bb')
				noiseRules: #().
	self
		assert: (diff objectDiff differences collect: [:each | each path]) asArray
		equals: #('trailer/ID[0]' 'trailer/ID[1]').
	self assert: diff objectDiff differences first change summary
		equals: 'changed <aa> -> <bb>'.
	^diff
]
