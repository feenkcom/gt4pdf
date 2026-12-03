"
I measure or estimate memory by walking the object graph from roots and counting each object once into a GtPdfiMemoryPart. I enter GtPdfi objects and a fixed list of Pharo collection and value classes, do not count nil, booleans, immediates, classes and symbols, and stop at pages, page dumps, renderings, rasters and the dump so that each is counted in its own part. An estimate samples at most 8 pages.
"
Class {
	#name : 'GtPdfiMemoryWalk',
	#superclass : 'Object',
	#instVars : [
		'visited',
		'descendable'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMemoryWalk class >> descendableClasses [
	"INSTRUCTIONS §7.9: the walk enters GtPdfi objects and the Pharo collections they hold, and only counts any other object"
	| classes |
	classes := IdentitySet new.
	(PackageOrganizer default packages
		select: [:each | each name beginsWith: 'GtPdfi'])
			do: [:each | classes addAll: each definedClasses].
	classes addAll: 
			{Array.
			OrderedCollection.
			SortedCollection.
			Dictionary.
			IdentityDictionary.
			Set.
			IdentitySet.
			Bag.
			Association.
			Point.
			Rectangle.
			Interval}.
	^classes
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> addPage: aPage to: somePageParts stops: someBoundaries [
	self
		walk: {aPage}
		stops: someBoundaries
		into: somePageParts first.
	self
		walk: (aPage pageDump events select: [:each | each glyphs notEmpty])
		stops: someBoundaries
		into: (somePageParts at: 2).
	self
		walk: {aPage pageDump}
		stops: someBoundaries
		into: (somePageParts at: 3).
	self
		walk: {aPage rendering} , aPage rendering sourceRenderings asArray
		stops: someBoundaries
		into: (somePageParts at: 4)
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> boundariesOf: aDocument [
	"INSTRUCTIONS §7.9: pages, page dumps, renderings (with their source renderings), rasters and the dump each start their own part"
	| boundaries |
	boundaries := IdentitySet new.
	boundaries add: aDocument dump.
	aDocument pages do: 
			[:each |
			boundaries
				add: each;
				add: each pageDump;
				add: each rendering;
				addAll: each rendering sourceRenderings;
				add: each raster].
	^boundaries
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> diffPartOf: aDocumentDiff [
	"INSTRUCTIONS §7.9: the diff's own objects, after both Document parts and without anything of the documents' pages"
	| stops |
	stops := IdentitySet new.
	
	{aDocumentDiff documentA.
	aDocumentDiff documentB} do: 
				[:document |
				| boundaries |
				boundaries := self boundariesOf: document.
				self skip: {document} stops: boundaries.
				stops
					add: document;
					addAll: boundaries.
				document pages do: 
						[:page |
						stops
							addAll: page contentSources;
							addAll: page operations]].
	^self
		part: 'Diff'
		source: 'diff'
		roots: {aDocumentDiff}
		stops: stops
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> documentPartsOf: aDocument stops: someBoundaries [
	| document rasters backend |
	document := self
				part: 'Document'
				source: 'object model'
				roots: {aDocument}
				stops: someBoundaries.
	rasters := self
				part: 'Rasters'
				source: 'PNG rasters'
				roots: (aDocument pages collect: [:each | each raster])
				stops: someBoundaries.
	backend := self
				part: 'Backend objects'
				source: 'other mutool data'
				roots: {aDocument dump}
				stops: someBoundaries.
	^Array with: document with: rasters with: backend
]

{ #category : 'reports' }
GtPdfiMemoryWalk >> estimateDiff: aDocumentDiff [
	| estimateA estimateB |
	estimateA := aDocumentDiff documentA memoryEstimate.
	estimateB := aDocumentDiff documentB memoryEstimate.
	^GtPdfiMemoryEstimate
		subject: aDocumentDiff
		parts: {self diffPartOf: aDocumentDiff}
				, (estimateA parts collect: [:each | each prefixed: 'A: '])
					, (estimateB parts collect: [:each | each prefixed: 'B: '])
		sampledPageCount: estimateA sampledPageCount + estimateB sampledPageCount
		pageCount: estimateA pageCount + estimateB pageCount
]

{ #category : 'reports' }
GtPdfiMemoryWalk >> estimateDocument: aDocument [
	| boundaries parts pageParts sample totals sampled |
	boundaries := self boundariesOf: aDocument.
	parts := self documentPartsOf: aDocument stops: boundaries.
	pageParts := self newPageParts.
	sample := self samplePagesOf: aDocument.
	sample do: [:each | self addPage: each to: pageParts stops: boundaries].
	totals := self weightsOfPages: aDocument pages.
	sampled := self weightsOfPages: sample.
	^GtPdfiMemoryEstimate
		subject: aDocument
		parts: parts
				, ((1 to: pageParts size) collect: 
							[:index |
							(pageParts at: index)
								scaledBy: (self factorOf: (totals at: index) over: (sampled at: index))])
		sampledPageCount: sample size
		pageCount: aDocument pages size
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> factorOf: aTotalWeight over: aSampledWeight [
	^aSampledWeight = 0 ifTrue: [0] ifFalse: [aTotalWeight / aSampledWeight]
]

{ #category : 'initialization' }
GtPdfiMemoryWalk >> initialize [
	super initialize.
	visited := IdentitySet new: 10000.
	descendable := self class descendableClasses
]

{ #category : 'walking' }
GtPdfiMemoryWalk >> isCounted: anObject [
	"INSTRUCTIONS §7.9: immediates, nil, true, false, classes and symbols are shared by the image"
	^(anObject isNil or: 
			[anObject == true or: 
					[anObject == false or: 
							[anObject class isImmediateClass
								or: [anObject isBehavior or: [anObject isSymbol]]]]])
		not
]

{ #category : 'reports' }
GtPdfiMemoryWalk >> measureDiff: aDocumentDiff [
	^GtPdfiMemoryMeasurement subject: aDocumentDiff
		parts: {self diffPartOf: aDocumentDiff}
				, (aDocumentDiff documentA memoryMeasurement parts
						collect: [:each | each prefixed: 'A: '])
					, (aDocumentDiff documentB memoryMeasurement parts
							collect: [:each | each prefixed: 'B: '])
]

{ #category : 'reports' }
GtPdfiMemoryWalk >> measureDocument: aDocument [
	| boundaries parts pageParts |
	boundaries := self boundariesOf: aDocument.
	parts := self documentPartsOf: aDocument stops: boundaries.
	pageParts := self newPageParts.
	aDocument pages
		do: [:each | self addPage: each to: pageParts stops: boundaries].
	^GtPdfiMemoryMeasurement subject: aDocument parts: parts , pageParts
]

{ #category : 'reports' }
GtPdfiMemoryWalk >> measurePage: aPage [
	"INSTRUCTIONS §7.9: what the page adds to its document"
	| document boundaries rasters pageParts |
	document := aPage document.
	boundaries := self boundariesOf: document.
	self skip: 
			{document.
			document dump}
		stops: boundaries.
	rasters := self
				part: 'Rasters'
				source: 'PNG rasters'
				roots: {aPage raster}
				stops: boundaries.
	pageParts := self newPageParts.
	self addPage: aPage to: pageParts stops: boundaries.
	^GtPdfiMemoryMeasurement subject: aPage parts: {rasters} , pageParts
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> newPageParts [
	^Array
		with: (GtPdfiMemoryPart name: 'Page contents' source: 'object model')
		with: (GtPdfiMemoryPart name: 'Glyphs' source: 'mutool glyphs')
		with: (GtPdfiMemoryPart name: 'Other backend events'
				source: 'other mutool data')
		with: (GtPdfiMemoryPart name: 'Attribution' source: 'other mutool data')
]

{ #category : 'walking' }
GtPdfiMemoryWalk >> part: aName source: aSourceName roots: someRoots stops: someStops [
	| part |
	part := GtPdfiMemoryPart name: aName source: aSourceName.
	self walk: someRoots stops: someStops into: part.
	^part
]

{ #category : 'walking' }
GtPdfiMemoryWalk >> push: anObject on: aStack [
	1 to: anObject class instSize
		do: [:index | aStack addLast: (anObject instVarAt: index)].
	anObject class isPointers
		ifTrue: 
			[1 to: anObject basicSize
				do: [:index | aStack addLast: (anObject basicAt: index)]]
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> samplePagesOf: aDocument [
	"INSTRUCTIONS §7.9: every page up to 8, otherwise 8 pages spread evenly, the first and the last included"
	| pages |
	pages := aDocument pages asArray.
	^pages size <= 8
		ifTrue: [pages]
		ifFalse: 
			[(0 to: 7)
				collect: [:index | pages at: 1 + (index * (pages size - 1) / 7) rounded]]
]

{ #category : 'walking' }
GtPdfiMemoryWalk >> skip: someRoots stops: someStops [
	self
		walk: someRoots
		stops: someStops
		into: (GtPdfiMemoryPart name: 'not counted' source: 'not counted')
]

{ #category : 'walking' }
GtPdfiMemoryWalk >> visit: anObject roots: someRoots stops: someStops into: aMemoryPart on: aStack [
	(self isCounted: anObject) ifFalse: [^self].
	(visited includes: anObject) ifTrue: [^self].
	((someStops includes: anObject) and: [(someRoots includes: anObject) not])
		ifTrue: [^self].
	visited add: anObject.
	aMemoryPart add: anObject.
	(descendable includes: anObject class)
		ifTrue: [self push: anObject on: aStack]
]

{ #category : 'walking' }
GtPdfiMemoryWalk >> walk: someRoots stops: someStops into: aMemoryPart [
	| roots stack |
	roots := someRoots asIdentitySet.
	stack := OrderedCollection withAll: someRoots.
	[stack isEmpty] whileFalse: 
			[self
				visit: stack removeLast
				roots: roots
				stops: someStops
				into: aMemoryPart
				on: stack]
]

{ #category : 'parts' }
GtPdfiMemoryWalk >> weightsOfPages: somePages [
	^somePages inject: #(0 0 0 0)
		into: [:sums :each | sums with: each memoryWeights collect: [:sum :weight | sum + weight]]
]
