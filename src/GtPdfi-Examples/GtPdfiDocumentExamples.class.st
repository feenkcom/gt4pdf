"
I hold examples of GtPdfiDocument built from the fixtures, mostly from their stored dumps, and also with mutool, without backend, with a simulated mutool crash, with a missing mutool executable and with a dump that lacks objects.json; they check objects, findings, fonts, annotations, form XObjects and compressed objects. GtPdfiAttributionExamples reuses my documents.
"
Class {
	#name : 'GtPdfiDocumentExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiDocumentExamples >> assertBasics: aDocument objectCount: anInteger [
	self assert: aDocument dump isPresent.
	self assert: aDocument dump pageCount equals: 1.
	self assert: aDocument pages size equals: 1.
	self assert: aDocument dump objectCount equals: anInteger.
	self assert: aDocument dump byteSize equals: aDocument file size.
	self assert: aDocument backendDescription equals: 'mutool 1.25.0'.
	self assert: (aDocument objects
				allSatisfy: [:each | each table == aDocument table]).
	self assert: (aDocument objects allSatisfy: [:each | each range hasRange]).
	self assert: aDocument pages first object
		equals: (aDocument table resolve: aDocument pages first pageDump objectNum)
]

{ #category : 'support' }
GtPdfiDocumentExamples >> assertNoFindings: aDocument [
	self
		assert: (aDocument findings
				reject: [:each | each class = GtPdfiBackendMessageFinding]) isEmpty
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> documentRecording [
	<gtExample>
	| recorder document |
	recorder := GtPdfiExamplesDocumentRecorder new.
	document := GtPdfiCurrentDocumentRecorder value: recorder
				during: [GtPdfiFixtures document: 'f2-shapes-and-text'].
	GtPdfiFixtures document: 'f2-shapes-and-text'.
	self assert: recorder documents size equals: 1.
	self assert: recorder documents first == document.
	^recorder
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> documentWithCrashingBackend [
	<gtExample>
	| backend document invocations page |
	backend := GtPdfiCrashingMutoolBackend rasterScale: 0.
	document := GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 with crashing pages'
				backend: backend.
	backend isAvailable ifFalse: [^document].
	invocations := document dump runRecord invocations.
	self assert: (invocations collect: [:each | each arguments at: 6]) asArray
		equals: #('all' 'document' 'page:1').
	self assert: (invocations collect: [:each | each succeeded]) asArray
		equals: #(false true false).
	self assert: (invocations first stderr
				anySatisfy: [:each | each includesSubstring: 'simulated crash']).
	self assert: document dump runRecord failedPages asArray equals: #(1).
	page := document pages first.
	self assert: page pageDump isFailed.
	self assert: page object number equals: 3.
	self assert: page annotations isEmpty.
	self
		assert: ((document findingsOfClass: GtPdfiBackendFailedFinding)
				collect: [:each | each subject]) asArray
		equals: {page}.
	self
		assert: (document findingsOfClass: GtPdfiBackendMessageFinding) notEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> documentWithoutMutoolExecutable [
	<gtExample>
	| backend document findings |
	backend := GtPdfiMutoolBackend
				executable: (FileLocator temp / 'gtpdfi-no-such-folder' / 'mutool.exe')
						asFileReference
				rasterScale: 0.
	self assert: backend isAvailable not.
	self assert: backend version equals: 'unknown'.
	document := GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 without mutool'
				backend: backend.
	self assert: document dump isPresent not.
	self assert: document table == document scan table.
	findings := document findingsOfClass: GtPdfiBackendFailedFinding.
	self assert: findings size equals: 1.
	self assert: findings first subject equals: document.
	self assert: findings first severity equals: GtPdfiError new.
	self assert: document pages size equals: 1.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f10Document [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f10-inline-images'.
	self assertBasics: document objectCount: 5.
	self assert: (document table resolve: 4) value decoded size equals: 124.
	self
		assert: (document pages first pageDump sources first events
				collect: [:each | each kindName]) asArray
		equals: #('image' 'imageMask').
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f13Document [
	<gtExample>
	| document withoutBackend |
	document := GtPdfiFixtures document: 'f13-linearized'.
	self assertBasics: document objectCount: 9.
	self assert: document scan isLinearized.
	self assert: document scan revisions size equals: 1.
	self assertNoFindings: document.
	withoutBackend := self withoutBackend: 'f13-linearized'.
	self assert: withoutBackend pages size equals: 1.
	self assert: withoutBackend pages first object number equals: 6.
	self assert: withoutBackend findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f14Document [
	<gtExample>
	| document annotations |
	document := GtPdfiFixtures document: 'f14-links'.
	self assertBasics: document objectCount: 8.
	self
		assert: (document pages first pageDump sources collect: [:each | each kind])
				asArray
		equals: #('pageContents').
	annotations := document pages first annotations.
	self assert: (annotations collect: [:each | each object number]) asArray
		equals: #(6 7).
	self
		assert: (annotations allSatisfy: [:each | each appearance isPresent not]).
	self assert: (annotations allSatisfy: [:each | each isHidden not]).
	self
		assert: ((self withoutBackend: 'f14-links') pages first annotations
				collect: [:each | each object number]) asArray
		equals: #(6 7).
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f17Document [
	<gtExample>
	| document annotations |
	document := GtPdfiFixtures document: 'f17-direct-annotations'.
	self assertBasics: document objectCount: 8.
	annotations := document pages first annotations.
	self assert: (annotations collect: [:each | each annotsIndex]) asArray
		equals: #(0 1 2).
	self assert: (annotations collect: [:each | each subtype]) asArray
		equals: #('Link' 'Square' 'Link').
	self assert: (annotations collect: [:each | each class name]) asArray
		equals: #(#GtPdfiDirectAnnotation #GtPdfiDirectAnnotation #GtPdfiAnnotation).
	self assert: annotations second appearance object number equals: 7.
	self assert: annotations third object number equals: 6.
	self
		assert: ((self withoutBackend: 'f17-direct-annotations') pages first
				annotations collect: [:each | each annotsIndex])
				asArray
		equals: #(0 1 2).
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f18Document [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f18-object-gaps'.
	self assert: (document dump table resolve: 5) isMissing.
	self assert: document dump runRecord distinctStderrLines size equals: 2.
	self
		assert: (document findingsOfClass: GtPdfiBackendMessageFinding) isEmpty.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f1Document [
	<gtExample>
	| document stream |
	document := GtPdfiFixtures document: 'f1-minimal'.
	self assertBasics: document objectCount: 5.
	self assert: document dump repaired not.
	stream := (document table resolve: 4) value.
	self assert: stream isStream.
	self assert: stream raw size equals: 0.
	self assert: stream decoded size equals: 0.
	self assert: document pages first pageDump sources first events isEmpty.
	self assertNoFindings: document.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f2Document [
	<gtExample>
	| document page |
	document := GtPdfiFixtures document: 'f2-shapes-and-text'.
	self assertBasics: document objectCount: 6.
	self assert: document dump repaired not.
	page := document pages first.
	self assert: page object number equals: 3.
	self assert: page pageDump bounds
		equals: (GtPdfiRect
				left: 0
				top: 0
				right: 200
				bottom: 200).
	self assert: page pageDump userToDevice
		equals: (GtPdfiMatrix
				a: 1
				b: 0
				c: 0
				d: -1
				e: 0
				f: 200).
	self assert: page mediaBox
		equals: (GtPdfiRect
				left: 0
				top: 0
				right: 200
				bottom: 200).
	self assert: page cropBox equals: page mediaBox.
	self assert: page rotation equals: 0.
	self assert: page resources supplier equals: page object.
	self assert: (document trailer at: 'Root') referencedObject
		equals: (document table resolve: 1).
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f2DocumentByMutool [
	<gtExample>
	| backend document fixture |
	backend := GtPdfiMutoolBackend rasterScale: 0.
	document := GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 by mutool'
				backend: backend.
	backend isAvailable
		ifFalse: 
			[self assert: (document findingsOfClass: GtPdfiBackendFailedFinding) size
				equals: 1.
			^document].
	fixture := self f2Document.
	self assert: document dump backendDescription
		equals: 'mutool ' , backend version.
	self assert: document dump fileName equals: 'input.pdf'.
	self assert: document dump objectCount equals: fixture dump objectCount.
	self assert: (document pages first pageDump sources first events
				collect: [:each | each factKey])
		equals: (fixture pages first pageDump sources first events
				collect: [:each | each factKey]).
	self assert: document pages first pageDump sources first operatorNames
		equals: fixture pages first pageDump sources first operatorNames.
	self assert: document dump runRecord invocations size equals: 1.
	self assert: (document dump runRecord invocations first arguments at: 6)
		equals: 'all'.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f2DocumentByMutoolWithRaster [
	<gtExample>
	| backend document raster |
	backend := GtPdfiMutoolBackend rasterScale: 1.
	document := GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 by mutool with raster'
				backend: backend.
	backend isAvailable ifFalse: [^document].
	raster := document pages first raster.
	self assert: raster isPresent.
	self assert: raster scale equals: 1.
	self assert: raster width @ raster height equals: 200 @ 200.
	self assert: raster form extent equals: 200 @ 200.
	^raster
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f2DocumentWithoutBackend [
	<gtExample>
	| document |
	document := self withoutBackend: 'f2-shapes-and-text'.
	self assert: document dump isPresent not.
	self assert: document backendDescription equals: 'none'.
	self assert: document table == document scan table.
	self assert: document trailer == document scan lastTrailer.
	self
		assert: (document pages collect: [:each | each object number]) asArray
		equals: #(3).
	self assert: document pages first pageDump class equals: GtPdfiNoPageDump.
	self assert: document fonts size equals: 1.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f2Font [
	<gtExample>
	| document font |
	document := self f2Document.
	self assert: document fonts size equals: 1.
	font := document fonts first.
	self assert: font class equals: GtPdfiSimpleFont.
	self assert: font subtype equals: 'Type1'.
	self assert: font baseFont equals: 'Helvetica'.
	self assert: font encoding equals: '/WinAnsiEncoding'.
	self assert: font isEmbedded not.
	self assert: font object number equals: 5.
	self
		assert: (document pages first resources fonts
				collect: [:each | each key -> each value]) asArray
		equals: {'F1' -> font}.
	self assert: font usingPages asArray equals: document pages asArray.
	^font
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f3Document [
	<gtExample>
	| document page |
	document := GtPdfiFixtures document: 'f3-incremental-update'.
	self assertBasics: document objectCount: 7.
	self assert: document dump repaired not.
	self assert: document trailer dictionary keys asArray
		equals: #('Size' 'Root' 'Prev').
	page := document pages first.
	self assert: (page object value at: 'Contents') printString
		equals: '[4 0 R 6 0 R]'.
	self assert: page object revision equals: document revisions second.
	self assert: page object range start equals: 655.
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f3DocumentWithoutBackend [
	<gtExample>
	| document page |
	document := self withoutBackend: 'f3-incremental-update'.
	self assert: document trailer dictionary keys asArray
		equals: #('Size' 'Root' 'Prev').
	page := document pages first.
	self assert: page object revision equals: document revisions second.
	self assert: (page object value at: 'Contents') printString
		equals: '[4 0 R 6 0 R]'.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f4Document [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f4-broken-xref-offsets'.
	self assertBasics: document objectCount: 6.
	self assert: document dump repaired.
	self assert: (document findingsOfClass: GtPdfiBackendRepairedFinding) size
		equals: 1.
	self
		assert: ((document findingsOfClass: GtPdfiBackendMessageFinding)
				collect: [:each | each description]) asArray
		equals: #('syntax error: expected ''obj'' keyword (6 0 ?)' 'warning: trying to repair broken xref' 'warning: repairing PDF document').
	self assert: (document findingsOfClass: GtPdfiXrefOffsetDriftFinding) size
		equals: 5.
	self
		assert: (document findingsOfClass: GtPdfiStartxrefMismatchFinding) size
		equals: 1.
	self assert: document findings size equals: 10.
	self
		assert: (document findingsOfClass: GtPdfiBackendRepairedFinding) first
				subject
		equals: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f5Annotation [
	<gtExample>
	| document annotation |
	document := self f5Document.
	self assert: document pages first annotations size equals: 1.
	annotation := document pages first annotations first.
	self assert: annotation kind equals: 'widget'.
	self assert: annotation subtype equals: 'Widget'.
	self assert: annotation object number equals: 7.
	self assert: annotation isHidden not.
	self assert: annotation appearance class equals: GtPdfiFormXObject.
	self assert: annotation appearance object number equals: 8.
	self assert: annotation appearance bbox
		equals: (GtPdfiRect
				left: 0
				top: 0
				right: 80
				bottom: 20).
	self assert: annotation appearance appearanceOf asArray
		equals: {annotation}.
	self assert: annotation page equals: document pages first.
	^annotation
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f5Document [
	<gtExample>
	| document sources |
	document := GtPdfiFixtures document: 'f5-form-and-widget'.
	self assertBasics: document objectCount: 9.
	self
		assert: ((document objects select: [:each | each isStream])
				collect: [:each | each number]) asArray
		equals: #(4 6 8).
	sources := document pages first pageDump sources.
	self
		assert: (sources collect: [:each | each kind -> each objectNum]) asArray
		equals: 
			{'pageContents' -> 3.
			'widget' -> 7}.
	self assert: sources second annotationType equals: 'Widget'.
	self assert: sources second appearanceObjectNum number equals: 8.
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f5DocumentWithoutBackend [
	<gtExample>
	| document annotation |
	document := self withoutBackend: 'f5-form-and-widget'.
	self assert: document pages first annotations size equals: 1.
	annotation := document pages first annotations first.
	self assert: annotation kind equals: 'widget'.
	self assert: annotation object number equals: 7.
	self assert: annotation appearance object number equals: 8.
	self assert: document findings isEmpty.
	^annotation
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f5FormXObject [
	<gtExample>
	| document form |
	document := self f5Document.
	form := (document pages first resources xObjects
				detect: [:each | each key = 'Fm1']) value.
	self assert: form class equals: GtPdfiFormXObject.
	self assert: form object number equals: 6.
	self assert: form bbox
		equals: (GtPdfiRect
				left: 0
				top: 0
				right: 50
				bottom: 50).
	self assert: form matrix equals: GtPdfiMatrix identity.
	self assert: form usingPages asArray equals: document pages asArray.
	self assert: document images isEmpty.
	^form
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f6CompressedObjects [
	<gtExample>
	| document objectStream members |
	document := self f6Document.
	objectStream := document scan objectSegments
				detect: [:each | each object number = 5].
	members := #(2 3) collect: [:each | document table resolve: each].
	self assert: (members
				allSatisfy: [:each | document dump table includesNumber: each number]).
	self assert: (members
				allSatisfy: [:each | each range source == objectStream object value decoded]).
	self
		assert: (members collect: [:each | each range start -> each range stop])
		equals: 
			{9 -> 50.
			51 -> 139}.
	self assert: (members collect: [:each | each location index])
		equals: #(0 1).
	self assert: ((members first value at: 'Type') isName: 'Pages').
	self assert: (document table resolve: 5) value decoded
				~~ objectStream object value decoded.
	^members
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f6Document [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f6-object-streams'.
	self assertBasics: document objectCount: 7.
	self assert: (#(4 5 6)
				collect: [:each | (document table resolve: each) value decoded size])
		equals: #(25 140 42).
	self assert: document trailer dictionary keys asArray
		equals: #('Type' 'Size' 'W' 'Root' 'Filter' 'Length').
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f6DocumentWithoutBackend [
	<gtExample>
	| document |
	document := self withoutBackend: 'f6-object-streams'.
	self assert: ((document trailer at: 'Type') isName: 'XRef').
	self assert: document trailer range
		equals: (document table resolve: 6) range.
	self
		assert: (document pages collect: [:each | each object number]) asArray
		equals: #(3).
	self assert: document pages first object location streamNumber equals: 5.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f7aDocument [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f7-moved-a'.
	self assertBasics: document objectCount: 5.
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f7bDocument [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f7-moved-b'.
	self assertBasics: document objectCount: 5.
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f8aDocument [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f8-changed-a'.
	self assertBasics: document objectCount: 5.
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f8bDocument [
	<gtExample>
	| document |
	document := GtPdfiFixtures document: 'f8-changed-b'.
	self assertBasics: document objectCount: 5.
	self assertNoFindings: document.
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> f9Document [
	<gtExample>
	| document object |
	document := GtPdfiFixtures document: 'f9-predictor-and-filters'.
	self assertBasics: document objectCount: 7.
	self assert: document dump repaired not.
	object := document table resolve: 5.
	self assert: object value decoded isDecoded.
	self assert: object value decoded size equals: 0.
	self assert: (document scan table resolve: 5) value decoded isDecoded not.
	self assert: (document table resolve: 6) value decoded size equals: 42.
	self assert: (document findings collect: [:each | each class]) asArray
		equals: 
			{GtPdfiStreamDecodeFailedFinding.
			GtPdfiBackendMessageFinding.
			GtPdfiBackendMessageFinding}.
	self assert: document findings first subject
		equals: (document scan table resolve: 5).
	self
		assert: ((document findingsOfClass: GtPdfiBackendMessageFinding)
				collect: [:each | each description]) asArray
		equals: #('library error: zlib error: incorrect header check' 'warning: read error; treating as end of file').
	^document
]

{ #category : 'examples' }
GtPdfiDocumentExamples >> rejectedDumpIsSignalled [
	<gtExample>
	| source error |
	source := (GtPdfiInMemoryDumpSource
				fromDirectory: (GtPdfiFixtures dumpDirectory: 'f2-shapes-and-text'))
					withoutFile: 'objects.json'.
	error := 
			[GtPdfiDocument
				bytes: (GtPdfiFixtures sourceBytes: 'f2-shapes-and-text')
				name: 'f2 with a broken dump'
				backend: (GtPdfiDumpBackend source: source).
			GtPdfiNoData new]
					on: GtPdfiDumpFormatError
					do: [:signalled | signalled].
	self assert: error class equals: GtPdfiDumpFormatError.
	self assert: error path equals: 'objects.json'.
	^error
]

{ #category : 'support' }
GtPdfiDocumentExamples >> withoutBackend: aFixtureName [
	^GtPdfiDocument
		bytes: (GtPdfiFixtures sourceBytes: aFixtureName)
		name: aFixtureName
		backend: GtPdfiNoBackend new
]
