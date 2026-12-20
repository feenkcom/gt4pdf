"
I am a PDF document opened for inspection. I scan the file bytes myself (GtPdfiScan), get a dump from a backend, and combine both into the effective object table and trailer, from which I build the fonts, XObjects and pages. I collect the findings of the scan, the dump, the fonts and the pages, and my views present them.
"
Class {
	#name : 'GtPdfiDocument',
	#superclass : 'Object',
	#instVars : [
		'file',
		'scan',
		'dump',
		'table',
		'trailer',
		'pages',
		'fonts',
		'xObjects',
		'findings'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDocument class >> bytes: aByteArray name: aString backend: aBackend [
	^self new setFile: (GtPdfiFile bytes: aByteArray name: aString)
		backend: aBackend
]

{ #category : 'instance creation' }
GtPdfiDocument class >> file: aFileReference backend: aBackend [
	^self
		bytes: aFileReference asFileReference binaryContents
		name: aFileReference asFileReference basename
		backend: aBackend
]

{ #category : 'building' }
GtPdfiDocument >> addFinding: aFinding [
	^findings add: aFinding
]

{ #category : 'accessing' }
GtPdfiDocument >> annotations [
	^pages flatCollect: [:each | each annotations]
]

{ #category : 'structure' }
GtPdfiDocument >> annotationsFromAnnotsOf: aPage [
	"INSTRUCTIONS §5.5: every /Annots entry, a reference or a dictionary written directly in the array, in order"
	| found |
	found := OrderedCollection new.
	(aPage object value resolvedAt: 'Annots') items withIndexDo: 
			[:each :index |
			each
				addAnnotationAt: index - 1
				on: aPage
				to: found].
	^found asArray
]

{ #category : 'structure' }
GtPdfiDocument >> annotationsWithAppearance: anObject [
	^self annotations select: [:each | each appearance object == anObject]
]

{ #category : 'structure' }
GtPdfiDocument >> appearanceIn: anAnnotationDictionary [
	"§4.1: /AP /N if it is a stream; if it is a dictionary, the stream selected by /AS"
	| normal selected |
	normal := (anAnnotationDictionary resolvedAt: 'AP') at: 'N'.
	normal referencedObject isStream
		ifTrue: [^GtPdfiFormXObject document: self object: normal referencedObject].
	selected := normal resolved
				at: ((anAnnotationDictionary resolvedAt: 'AS') nameOr: '').
	^selected referencedObject isStream
		ifTrue: [GtPdfiFormXObject document: self object: selected referencedObject]
		ifFalse: [GtPdfiNoAppearance new]
]

{ #category : 'accessing' }
GtPdfiDocument >> backendDescription [
	^dump backendDescription
]

{ #category : 'accessing' }
GtPdfiDocument >> backendPdfVersion [
	^dump pdfVersion
]

{ #category : 'accessing' }
GtPdfiDocument >> backendRepaired [
	^dump repaired
]

{ #category : 'page tree' }
GtPdfiDocument >> collectPagesFrom: anObject into: aCollection visited: aSet [
	(anObject isMissing or: [aSet includes: anObject number]) ifTrue: [^self].
	aSet add: anObject number.
	(anObject value includesKey: 'Kids')
		ifTrue: 
			[(anObject value resolvedAt: 'Kids') items do: 
					[:each |
					self
						collectPagesFrom: each referencedObject
						into: aCollection
						visited: aSet]]
		ifFalse: [aCollection add: anObject]
]

{ #category : 'structure' }
GtPdfiDocument >> descendantFont: anObject among: aCollection [
	^(aCollection flatCollect: [:each | each descendantFonts])
		detect: [:each | each object == anObject]
		ifNone: 
			[GtPdfiCIDFont
				document: self
				object: anObject
				parent: (GtPdfiMissingFont name: 'no Type0 parent')]
]

{ #category : 'accessing' }
GtPdfiDocument >> dump [
	^dump
]

{ #category : 'accessing' }
GtPdfiDocument >> file [
	^file
]

{ #category : 'accessing' }
GtPdfiDocument >> findings [
	^findings
]

{ #category : 'querying' }
GtPdfiDocument >> findingsOfClass: aClass [
	^findings select: [:each | each class = aClass]
]

{ #category : 'querying' }
GtPdfiDocument >> findingsWithSeverity: aSeverity [
	^findings select: [:each | each severity = aSeverity]
]

{ #category : 'structure' }
GtPdfiDocument >> fontNamed: aName in: aValue [
	^fonts detect: [:each | each object == aValue referencedObject]
		ifNone: [GtPdfiMissingFont name: aName]
]

{ #category : 'accessing' }
GtPdfiDocument >> fonts [
	^fonts
]

{ #category : 'structure' }
GtPdfiDocument >> fontsOfTable [
	| fontObjects mainFonts |
	fontObjects := table objects
				select: [:each | (each value at: 'Type') isName: 'Font'].
	mainFonts := (fontObjects
				reject: [:each | GtPdfiFont isCIDFontObject: each])
					collect: [:each | GtPdfiFont document: self object: each].
	^fontObjects collect: 
			[:each |
			(GtPdfiFont isCIDFontObject: each)
				ifTrue: [self descendantFont: each among: mainFonts]
				ifFalse: [mainFonts detect: [:font | font object == each]]]
]

{ #category : 'views' }
GtPdfiDocument >> gtAnatomyFor: aView [
	<gtView>
	^(aView forward)
		title: 'Anatomy';
		question: 'Which segments make up this PDF file, in file order, and to which revision does each belong?';
		priority: 10;
		object: [scan];
		view: #gtSegmentsFor:
]

{ #category : 'views' }
GtPdfiDocument >> gtFindingsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		findings: [findings]
		on: aView
		priority: 80)
		question: 'Which problems were found in this PDF, and how severe is each?';
		yourself
]

{ #category : 'views' }
GtPdfiDocument >> gtFontsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Fonts';
		question: 'Which fonts does this PDF define, are they embedded, and on which pages are they used?';
		priority: 60;
		items: [fonts];
		column: 'Object'
			text: [:each | each object number printString]
			width: 60;
		column: 'Subtype'
			text: [:each | each subtype]
			width: 100;
		column: 'Base font'
			text: [:each | each baseFont]
			width: 200;
		column: 'Encoding'
			text: [:each | each encoding]
			width: 140;
		column: 'Embedded'
			text: [:each | each isEmbedded printString]
			width: 70;
		column: 'Type0 parent'
			text: [:each | each parentDescription]
			width: 160;
		column: 'Pages' text: [:each | self pageNumbersString: each usingPages]
]

{ #category : 'views' }
GtPdfiDocument >> gtImagesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Images';
		question: 'Which images does this PDF contain, with which size, colour space and filter, and on which pages?';
		priority: 70;
		items: [self images];
		column: 'Object'
			text: [:each | each object number printString]
			width: 60;
		column: 'Size'
			text: [:each | each width printString , 'x' , each height printString]
			width: 90;
		column: 'Bits'
			text: [:each | each bitsPerComponent printString]
			width: 50;
		column: 'Colour space'
			text: [:each | each colorSpace]
			width: 160;
		column: 'Filter'
			text: [:each | each filter]
			width: 160;
		column: 'Pages' text: [:each | self pageNumbersString: each usingPages]
]

{ #category : 'views' }
GtPdfiDocument >> gtMemoryFor: aView [
	<gtView>
	^(aView forward)
		title: 'Memory';
		question: 'How much memory does this document take in the image, and which parts take it?';
		priority: 90;
		object: [self memoryEstimate];
		view: #gtPartsFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'Estimate'
			tooltip: 'Inspect the memory estimate'
			action: [:aButton | aButton phlow spawnObject: self memoryEstimate];
		actionButtonIcon: BrGlamorousVectorIcons play
			label: 'Precise'
			tooltip: 'Measure every object, in the background, and inspect the measurement'
			action: 
				[:aButton |
				GtPdfiViewSupport spawn: [self memoryMeasurement] inBackgroundFrom: aButton]
]

{ #category : 'views' }
GtPdfiDocument >> gtObjectTreeFor: aView [
	<gtView>
	^(aView columnedTree)
		title: 'Object tree';
		question: 'What does the object graph of this PDF look like, followed from its trailer?';
		priority: 40;
		items: [trailer dictionary treeChildren];
		children: [:each | each value objectTreeChildren];
		column: 'Key'
			text: [:each | each key]
			width: 200;
		column: 'Kind'
			text: [:each | each value kindName]
			width: 90;
		column: 'Value' text: [:each | each value shortDescription];
		send: [:each | each value spawnTarget]
]

{ #category : 'views' }
GtPdfiDocument >> gtObjectsFor: aView [
	<gtView>
	| referrerCounts |
	referrerCounts := table referrerCounts.
	^((GtPdfiViewSupport
		objects: [table objects]
		on: aView
		title: 'Objects'
		priority: 30)
			column: 'Referrers'
			text: [:each | (referrerCounts at: each number ifAbsent: [0]) printString]
			width: 70)
		question: 'Which objects does this PDF contain, and how many objects refer to each?';
		yourself
]

{ #category : 'views' }
GtPdfiDocument >> gtPagesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Pages';
		question: 'Which pages does this PDF have, with which media box and how many annotations?';
		priority: 50;
		items: [pages];
		column: 'Page'
			text: [:each | each number printString]
			width: 50;
		column: 'Raster' stencil: [:each | each raster thumbnailElement];
		column: 'Object'
			text: [:each | each object number printString]
			width: 60;
		column: 'Media box'
			text: [:each | each mediaBox printString]
			width: 140;
		column: 'Annotations'
			text: [:each | each annotations size printString]
			width: 90;
		column: 'Page dump' text: [:each | each pageDump printString];
		exportAsDataWithPictures
]

{ #category : 'views' }
GtPdfiDocument >> gtRevisionsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Revisions';
		question: 'Which revisions (incremental updates) does this PDF file have?';
		priority: 20;
		object: [scan];
		view: #gtRevisionsFor:
]

{ #category : 'views' }
GtPdfiDocument >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Name' -> self name.
			'Size' -> file size.
			'Header version' -> scan version.
			'Backend' -> self backendDescription.
			'Backend PDF version' -> self backendPdfVersion.
			'Repaired by the backend' -> self backendRepaired.
			'Pages' -> pages size.
			'Objects' -> table size.
			'Revisions' -> scan revisions size.
			'Linearized' -> scan isLinearized.
			'Errors' -> (self findingsWithSeverity: GtPdfiError new) size.
			'Warnings' -> (self findingsWithSeverity: GtPdfiWarning new) size.
			'Info' -> (self findingsWithSeverity: GtPdfiInfo new) size}]
		on: aView
		title: 'Summary'
		priority: 5)
		question: 'What are the key facts of this PDF: size, version, backend, page, object and revision counts, and findings by severity?';
		yourself
]

{ #category : 'accessing' }
GtPdfiDocument >> images [
	^xObjects select: [:each | each isImage]
]

{ #category : 'page tree' }
GtPdfiDocument >> inherited: aKey from: anObject [
	^((self nodeSupplying: aKey from: anObject) value at: aKey) resolved
]

{ #category : 'memory' }
GtPdfiDocument >> memoryEstimate [
	^GtPdfiMemoryWalk new estimateDocument: self
]

{ #category : 'memory' }
GtPdfiDocument >> memoryMeasurement [
	^GtPdfiMemoryWalk new measureDocument: self
]

{ #category : 'accessing' }
GtPdfiDocument >> name [
	^file name
]

{ #category : 'page tree' }
GtPdfiDocument >> nodeSupplying: aKey from: anObject [
	"PDF 32000-1 §7.7.3.4: inheritable attributes come from the page or its nearest ancestor"
	| node visited |
	node := anObject.
	visited := Set new.
	[node isMissing or: [visited includes: node number]] whileFalse: 
			[(node value includesKey: aKey) ifTrue: [^node].
			visited add: node number.
			node := (node value at: 'Parent') referencedObject].
	^GtPdfiMissingObject number: 0
]

{ #category : 'accessing' }
GtPdfiDocument >> objects [
	^table objects
]

{ #category : 'views' }
GtPdfiDocument >> pageNumbersString: aCollection [
	^', ' join: (aCollection collect: [:each | each number printString])
]

{ #category : 'page tree' }
GtPdfiDocument >> pageTreeObjects [
	"§5.5: without a backend layer the pages are found by walking /Root /Pages /Kids depth-first"
	| found |
	found := OrderedCollection new.
	self
		collectPagesFrom: ((trailer at: 'Root') referencedObject value at: 'Pages')
				referencedObject
		into: found
		visited: Set new.
	^found asArray
]

{ #category : 'accessing' }
GtPdfiDocument >> pages [
	^pages
]

{ #category : 'structure' }
GtPdfiDocument >> pagesUsing: anObject [
	"§10: a page uses what is reachable from its /Resources, directly or through the /Resources of its form XObjects"
	^pages
		select: [:each | each resources reachableObjects includes: anObject]
]

{ #category : 'printing' }
GtPdfiDocument >> printOn: aStream [
	aStream
		nextPutAll: 'PDF ';
		nextPutAll: self name;
		nextPutAll: ' (';
		print: file size;
		nextPutAll: ' bytes, ';
		print: pages size;
		nextPutAll: ' pages)'
]

{ #category : 'accessing' }
GtPdfiDocument >> revisions [
	^scan revisions
]

{ #category : 'accessing' }
GtPdfiDocument >> scan [
	^scan
]

{ #category : 'initialization' }
GtPdfiDocument >> setFile: aFile backend: aBackend [
	file := aFile.
	scan := GtPdfiScanner scan: aFile.
	dump := aBackend dumpOf: aFile.
	findings := OrderedCollection withAll: scan findings.
	table := dump effectiveTableFor: self.
	trailer := dump effectiveTrailerFor: self.
	fonts := self fontsOfTable.
	xObjects := self xObjectsOfTable.
	pages := dump pagesFor: self.
	dump addFindingsTo: self.
	fonts do: [:each | each addFindingsTo: self].
	pages do: [:each | each addFindingsTo: self].
	GtPdfiCurrentDocumentRecorder value recordDocument: self backend: aBackend
]

{ #category : 'accessing' }
GtPdfiDocument >> table [
	^table
]

{ #category : 'accessing' }
GtPdfiDocument >> textAgreement [
	^GtPdfiTextAgreement document: self
]

{ #category : 'accessing' }
GtPdfiDocument >> trailer [
	^trailer
]

{ #category : 'structure' }
GtPdfiDocument >> xObjectNamed: aName in: aValue [
	^xObjects detect: [:each | each object == aValue referencedObject]
		ifNone: [GtPdfiMissingXObject name: aName]
]

{ #category : 'accessing' }
GtPdfiDocument >> xObjects [
	^xObjects
]

{ #category : 'structure' }
GtPdfiDocument >> xObjectsOfTable [
	^(table objects select: 
			[:each |
			each isStream and: 
					[((each value at: 'Subtype') isName: 'Image')
						or: [(each value at: 'Subtype') isName: 'Form']]])
		collect: [:each | GtPdfiXObject document: self object: each]
]
