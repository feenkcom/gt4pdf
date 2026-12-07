"
I write one document through a file writer: I own the page being written, keep the page references and write the page tree and the catalog when the document is finished. On the way I keep the fonts, images, forms, graphics states, destinations, outline, page labels, information, deferred pages and problems of the document (WRITER.md §W10.6).
"
Class {
	#name : 'GtPdfwDocumentWriter',
	#superclass : 'Object',
	#instVars : [
		'fileWriter',
		'catalogReference',
		'pageTreeReference',
		'pageReferences',
		'currentPage',
		'graphicsStates',
		'destinations',
		'linkedDestinations',
		'problems',
		'fontResources',
		'images',
		'forms',
		'xObjectEntries',
		'outline',
		'labels',
		'pendingLabel',
		'information',
		'deferredPages'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDocumentWriter class >> on: aFileWriter [
	^self new setFileWriter: aFileWriter
]

{ #category : 'pages' }
GtPdfwDocumentWriter >> addDeferredPages: anInteger size: aPageSize [
	"WRITER.md §W4.5 item 5: per page, the page object, its resource dictionary, its content stream and its annotation array are reserved in this order, and the page object is written"
	currentPage ensureNoOpenPage.
	anInteger timesRepeat: 
			[| page |
			page := GtPdfwDeferredPage
						size: aPageSize
						index: pageReferences size + 1
						reference: fileWriter reserve
						resourcesReference: fileWriter reserve
						contentReference: fileWriter reserve
						annotationsReference: fileWriter reserve.
			pageReferences add: page reference.
			self applyPendingLabel.
			fileWriter
				write: (page deferredPageDictionaryWithParent: pageTreeReference)
				as: page reference
				kind: 'Page'.
			deferredPages add: page]
]

{ #category : 'labels' }
GtPdfwDocumentWriter >> addLabel: aPageLabel startingAt: aPageIndex [
	labels add: (GtPdfwPageLabelStart pageIndex: aPageIndex label: aPageLabel)
]

{ #category : 'links' }
GtPdfwDocumentWriter >> addLink: aLinkAnnotation origin: anOriginSummary [
	currentPage addLink: aLinkAnnotation.
	aLinkAnnotation target registerWith: self origin: anOriginSummary
]

{ #category : 'problems' }
GtPdfwDocumentWriter >> addMissingGlyphsOf: aGlyphRun origin: anOrigin [
	"WRITER.md §W7.3: every character without a glyph is a problem, repeats counted; the origin is summarized only when there is one"
	| missing summary |
	missing := aGlyphRun missingCharacters.
	missing ifEmpty: [^self].
	summary := anOrigin summary.
	missing do: 
			[:each |
			self addProblem: (GtPdfwMissingGlyph
						face: aGlyphRun face
						character: each
						originSummary: summary)]
]

{ #category : 'navigation' }
GtPdfwDocumentWriter >> addOutlineItemTitled: aString level: anInteger destination: aName [
	outline
		add: (GtPdfwOutlineItem title: aString level: anInteger destination: aName)
]

{ #category : 'problems' }
GtPdfwDocumentWriter >> addProblem: aProblem [
	problems add: aProblem
]

{ #category : 'labels' }
GtPdfwDocumentWriter >> applyPendingLabel [
	pendingLabel startAt: pageReferences size in: self.
	pendingLabel := GtPdfwNoPageLabel new
]

{ #category : 'pages' }
GtPdfwDocumentWriter >> beginPage: aPageSize [
	| reference |
	currentPage ensureNoOpenPage.
	reference := fileWriter reserve.
	pageReferences add: reference.
	currentPage := GtPdfwPage
				size: aPageSize
				index: pageReferences size
				reference: reference
				contentReference: fileWriter reserve.
	self applyPendingLabel.
	^currentPage
]

{ #category : 'writing' }
GtPdfwDocumentWriter >> catalog [
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'Catalog');
		at: 'Pages' put: pageTreeReference;
		yourself
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> currentPage [
	^currentPage
]

{ #category : 'links' }
GtPdfwDocumentWriter >> defineDestination: aName top: aNumber origin: anOriginSummary [
	"WRITER.md §W5.6: names are unique; a second definition is a problem and keeps the first"
	(destinations includesKey: aName)
		ifTrue: 
			[^self addProblem: (GtPdfwDuplicateDestination subject: aName
						originSummary: anOriginSummary)].
	destinations at: aName
		put: (GtPdfwDestination
				name: aName
				pageReference: currentPage reference
				top: aNumber)
]

{ #category : 'links' }
GtPdfwDocumentWriter >> destinationPageIndexOf: aName [
	^destinations
		at: aName
		ifPresent: [:each | pageReferences indexOf: each pageReference]
		ifAbsent: [0]
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> destinations [
	^self sortedDestinations
]

{ #category : 'pages' }
GtPdfwDocumentWriter >> endPage [
	currentPage writeWith: self.
	currentPage := GtPdfwNoPage new
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> fileWriter [
	^fileWriter
]

{ #category : 'writing' }
GtPdfwDocumentWriter >> finish [
	"WRITER.md §W4.5 item 6: the fonts in first-use order, the page tree, the outline, the name tree, the information, the conformance objects and the catalog"
	| catalog infoReference |
	currentPage ensureNoOpenPage.
	pageReferences isEmpty
		ifTrue: [GtPdfwWriterError signal: 'A document needs at least one page'].
	deferredPages isEmpty
		ifFalse: 
			[GtPdfwWriterError signal: deferredPages size printString
						, ' deferred pages were never resumed'].
	self recordUndefinedDestinations.
	fontResources do: [:each | each writeOn: fileWriter].
	fileWriter
		write: self pageTree
		as: pageTreeReference
		kind: 'Pages'.
	catalog := self catalog.
	self writePageLabelsInto: catalog.
	self writeOutlineInto: catalog.
	self writeNameTreeInto: catalog.
	infoReference := information writeOn: fileWriter.
	fileWriter mode conformance
		addEntriesTo: catalog
		information: information
		fileWriter: fileWriter.
	fileWriter write: catalog as: catalogReference kind: 'Catalog'.
	fileWriter finishWithRoot: catalogReference info: infoReference
]

{ #category : 'resources' }
GtPdfwDocumentWriter >> fontResourceOf: aFace [
	"WRITER.md §W4.5 item 3: a font's five objects are reserved on its first use in the document, in the order Type0, CIDFont, descriptor, font file, ToUnicode"
	^fontResources detect: [:each | each face == aFace]
		ifNone: 
			[| resource |
			resource := GtPdfwFontResource
						face: aFace
						name: 'F' , (fontResources size + 1) printString
						references: ((1 to: 5) collect: [:each | fileWriter reserve]).
			fontResources add: resource.
			resource]
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> fontResources [
	^fontResources asArray
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtDestinationsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Destinations';
		question: 'Which named destinations does this document define, on which page and at which top?';
		priority: 30;
		items: [self sortedDestinations];
		column: 'Name' text: [:each | GtPdfwDescriptionText quoted: each name];
		column: 'Page'
			text: [:each | pageReferences indexOf: each pageReference]
			width: 50;
		column: 'Page object'
			text: [:each | each pageReference pdfSummaryString]
			width: 80;
		column: 'Top'
			text: [:each | GtPdfwDescriptionText real: each top]
			width: 80
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtFontsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Fonts';
		question: 'Which font resources does this document use, with how many codes and which objects?';
		priority: 20;
		items: [fontResources asArray];
		column: 'Name'
			text: [:each | each name]
			width: 50;
		column: 'Face'
			text: [:each | each face postScriptName]
			width: 200;
		column: 'Codes'
			text: [:each | each codeCount]
			width: 60;
		column: 'Objects'
			text: 
				[:each |
				' '
					join: (each references collect: [:reference | reference number printString])]
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtImagesAndFormsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Images and forms';
		question: 'Which images and forms has this document used, as which objects?';
		priority: 25;
		items: [xObjectEntries asArray];
		column: 'Kind'
			text: [:each | each kind]
			width: 60;
		column: 'Object'
			text: [:each | each reference pdfSummaryString]
			width: 80;
		column: 'Description' text: [:each | each description]
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtOutlineFor: aView [
	<gtView>
	^(aView forward)
		title: 'Outline';
		question: 'Which outline items, at which levels, lead to which destinations?';
		priority: 35;
		object: [outline];
		view: #gtOutlineFor:
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtPagesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Pages';
		question: 'Which pages has this document, with their page objects?';
		priority: 10;
		items: [pageReferences asArray];
		column: 'Index'
			text: [:each | pageReferences indexOf: each]
			width: 60;
		column: 'Page object' text: [:each | each pdfDisplayString]
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtProblemsFor: aView [
	<gtView>
	^GtPdfwProblem
		listOf: [self problems]
		question: 'What could this writer not write exactly as asked, and where did it come from?'
		on: aView
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtRetainedStateFor: aView [
	<gtView>
	^(aView forward)
		title: 'Retained state';
		question: 'What does this document writer keep in memory, and how much of each?';
		priority: 50;
		object: [self retainedState];
		view: #gtCountsFor:
]

{ #category : 'views' }
GtPdfwDocumentWriter >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'How far has this document been written: mode, pages, objects, bytes, finished?';
		priority: 5;
		items: 
				[
				{'Mode' -> fileWriter mode.
				'Pages' -> pageReferences size.
				'Current page' -> currentPage.
				'Objects reserved' -> fileWriter entryCount.
				'Objects written' -> fileWriter writtenEntries size.
				'Bytes written' -> fileWriter sink position.
				'Finished' -> self isFinished}];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> information [
	^information
]

{ #category : 'navigation' }
GtPdfwDocumentWriter >> information: aDocumentInformation [
	"WRITER.md §W6.2: the last information command wins"
	information := aDocumentInformation
]

{ #category : 'testing' }
GtPdfwDocumentWriter >> isFinished [
	^fileWriter isFinished
]

{ #category : 'labels' }
GtPdfwDocumentWriter >> labelTextOfPageIndex: anInteger [
	"WRITER.md §W5: the page's label as shown; the page number where no label applies"
	^(labels reverse detect: [:each | each pageIndex <= anInteger]
		ifNone: [^anInteger printString]) textOfPageIndex: anInteger
]

{ #category : 'labels' }
GtPdfwDocumentWriter >> labels [
	^labels asArray
]

{ #category : 'writing' }
GtPdfwDocumentWriter >> nameTree [
	| names |
	names := GtPdfwArray new.
	self sortedDestinations do: [:each | each addTo: names].
	^(GtPdfwDictionary new)
		at: 'Names' put: names;
		yourself
]

{ #category : 'links' }
GtPdfwDocumentWriter >> noteLinkToDestination: aName origin: anOriginSummary [
	linkedDestinations at: aName ifAbsentPut: [anOriginSummary]
]

{ #category : 'adding' }
GtPdfwDocumentWriter >> noteNestingDepth: anInteger origin: anOrigin [
	(fileWriter mode conformance allowsNestingDepth: anInteger)
		ifFalse: 
			[self addProblem: (GtPdfwNestingTooDeep subject: anInteger
						originSummary: anOrigin summary)]
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> outline [
	^outline
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> pageCount [
	^pageReferences size
]

{ #category : 'labels' }
GtPdfwDocumentWriter >> pageLabel: aPageLabel [
	"WRITER.md §W5.8: a label starts at the next page; a second label for the same page replaces the first"
	currentPage ensureNoOpenPage.
	pendingLabel := aPageLabel
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> pageReferences [
	^pageReferences asArray
]

{ #category : 'writing' }
GtPdfwDocumentWriter >> pageTree [
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'Pages');
		at: 'Kids' put: (GtPdfwArray withAll: pageReferences);
		at: 'Count' put: (GtPdfwInteger value: pageReferences size);
		yourself
]

{ #category : 'printing' }
GtPdfwDocumentWriter >> printOn: aStream [
	aStream
		nextPutAll: 'document writer, ';
		print: pageReferences size;
		nextPutAll: ' pages'
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> problems [
	^problems asArray
]

{ #category : 'links' }
GtPdfwDocumentWriter >> recordUndefinedDestinations [
	"WRITER.md §W5.6, §W1 (no silent loss): links, then outline items; an outline item keeps no origin (§W10.6), so its problem has none"
	linkedDestinations keysAndValuesDo: 
			[:name :summary |
			(destinations includesKey: name)
				ifFalse: 
					[self
						addProblem: (GtPdfwUndefinedDestination subject: name originSummary: summary)]].
	outline itemsInPreOrder do: 
			[:each |
			(destinations includesKey: each destinationName)
				ifFalse: 
					[self addProblem: (GtPdfwUndefinedDestination subject: each destinationName
								originSummary: GtPdfwNoOrigin new summary)]]
]

{ #category : 'resources' }
GtPdfwDocumentWriter >> referenceOfForm: aForm ifNew: aBlock [
	"WRITER.md §W4.5 item 3, §W5.5: a form is identified by identity, reserved on its first use, and its commands run then (aBlock receives its content); it is written when that page ends"
	^forms at: aForm
		ifAbsent: 
			[| reference content |
			reference := fileWriter reserve.
			content := GtPdfwFormContent form: aForm reference: reference.
			currentPage addPendingObject: content.
			forms at: aForm put: reference.
			xObjectEntries add: (GtPdfwXObjectEntry
						kind: 'Form'
						reference: reference
						description: aForm description).
			aBlock value: content.
			reference]
]

{ #category : 'resources' }
GtPdfwDocumentWriter >> referenceOfGraphicsState: aGraphicsState [
	"WRITER.md §W4.5 item 3, §W5.3: reserved on first use in the document, written when the page of that use ends"
	^graphicsStates at: aGraphicsState registryKey
		ifAbsent: 
			[| reference |
			reference := fileWriter reserve.
			currentPage addPendingObject: (GtPdfwPendingObject
						value: aGraphicsState dictionary
						reference: reference
						kind: 'ExtGState').
			graphicsStates at: aGraphicsState registryKey put: reference]
]

{ #category : 'resources' }
GtPdfwDocumentWriter >> referenceOfImage: anImage [
	"WRITER.md §W4.5 item 3, §W5.4: reserved on first use in the document (then its soft mask), written when the page of that use ends; the same picture is one object"
	^images at: anImage identity
		ifAbsent: 
			[| reference |
			reference := fileWriter reserve.
			anImage addPendingObjectsAs: reference to: currentPage with: fileWriter.
			xObjectEntries add: (GtPdfwXObjectEntry
						kind: 'Image'
						reference: reference
						description: anImage description).
			images at: anImage identity put: reference]
]

{ #category : 'pages' }
GtPdfwDocumentWriter >> resumeDeferredPage [
	"WRITER.md §W5.10: at finish the deferred pages are written in order"
	currentPage ensureNoOpenPage.
	deferredPages isEmpty
		ifTrue: 
			[GtPdfwWriterError signal: 'No deferred page is waiting to be resumed'].
	currentPage := deferredPages removeFirst.
	^currentPage
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> retainedState [
	"WRITER.md §W10.6: what stays in memory while a document is written"
	^GtPdfwRetainedState counts: 
			{'objects (offset, MD5, kind)' -> fileWriter entryCount.
			'page references' -> pageReferences size.
			'font resources' -> fontResources size.
			'font codes'
				-> (fontResources inject: 0 into: [:sum :each | sum + each codeCount]).
			'graphics-state references' -> graphicsStates size.
			'image identities' -> images size.
			'images and forms (kind, reference)' -> xObjectEntries size.
			'destinations' -> destinations size.
			'destination names linked' -> linkedDestinations size.
			'outline items' -> outline itemCount.
			'page labels' -> labels size.
			'deferred pages waiting' -> deferredPages size.
			'problems' -> problems size.
			'open page: content bytes' -> currentPage contentSize.
			'open page: resource names' -> currentPage resourceNames count.
			'open page: link annotations' -> currentPage links size}
]

{ #category : 'initialization' }
GtPdfwDocumentWriter >> setFileWriter: aFileWriter [
	"WRITER.md §W4.5 item 1: the catalog is object 1, the page-tree root object 2"
	fileWriter := aFileWriter.
	catalogReference := fileWriter reserve.
	pageTreeReference := fileWriter reserve.
	pageReferences := OrderedCollection new.
	currentPage := GtPdfwNoPage new.
	graphicsStates := Dictionary new.
	destinations := Dictionary new.
	linkedDestinations := OrderedDictionary new.
	problems := GtPdfwProblemList new.
	fontResources := OrderedCollection new.
	images := Dictionary new.
	forms := WeakIdentityKeyDictionary new.
	xObjectEntries := OrderedCollection new.
	outline := GtPdfwOutline new.
	labels := OrderedCollection new.
	pendingLabel := GtPdfwNoPageLabel new.
	information := GtPdfwNoInfo new.
	deferredPages := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> sortedDestinations [
	^(destinations values
		asSortedCollection: [:first :second | first precedesOrEquals: second])
			asArray
]

{ #category : 'pages' }
GtPdfwDocumentWriter >> writeContentAndAnnotationsOf: aPage [
	"WRITER.md §W4.5 item 4: annotations reserved, then the content stream, the objects first used on the page and the annotations"
	| annotationReferences |
	annotationReferences := aPage links collect: [:each | fileWriter reserve].
	fileWriter
		write: aPage contentStream
		as: aPage contentReference
		kind: 'Content'.
	aPage pendingObjects do: [:each | each writeOn: fileWriter].
	aPage links with: annotationReferences
		do: 
			[:link :reference |
			fileWriter
				write: link dictionary
				as: reference
				kind: 'Annotation'].
	^annotationReferences
]

{ #category : 'pages' }
GtPdfwDocumentWriter >> writeDeferredPage: aPage [
	"WRITER.md §W4.5 item 6, §W5.10: then its annotation array ([] without links) and its resource dictionary"
	| annotationReferences |
	annotationReferences := self writeContentAndAnnotationsOf: aPage.
	fileWriter
		write: (GtPdfwArray withAll: annotationReferences)
		as: aPage annotationsReference
		kind: 'AnnotationArray'.
	fileWriter
		write: aPage resourceNames dictionary
		as: aPage resourcesReference
		kind: 'Resources'
]

{ #category : 'writing' }
GtPdfwDocumentWriter >> writeNameTreeInto: aCatalog [
	"WRITER.md §W4.5 item 6: the name tree is reserved and written at finish"
	| reference |
	destinations isEmpty ifTrue: [^self].
	reference := fileWriter reserve.
	fileWriter
		write: self nameTree
		as: reference
		kind: 'Names'.
	aCatalog at: 'Names'
		put: ((GtPdfwDictionary new)
				at: 'Dests' put: reference;
				yourself)
]

{ #category : 'writing' }
GtPdfwDocumentWriter >> writeOutlineInto: aCatalog [
	outline isEmpty ifTrue: [^self].
	aCatalog
		at: 'Outlines' put: (outline writeOn: fileWriter);
		at: 'PageMode' put: (GtPdfwName named: 'UseOutlines')
]

{ #category : 'pages' }
GtPdfwDocumentWriter >> writePage: aPage [
	"WRITER.md §W4.5 item 4: then the page object"
	| annotationReferences |
	annotationReferences := self writeContentAndAnnotationsOf: aPage.
	fileWriter
		write: (aPage pageDictionaryWithParent: pageTreeReference
				annotations: annotationReferences)
		as: aPage reference
		kind: 'Page'
]

{ #category : 'writing' }
GtPdfwDocumentWriter >> writePageLabelsInto: aCatalog [
	"WRITER.md §W5.8: when the first label starts after page index 0, the array starts with 0 << /S /D >>"
	| nums |
	labels isEmpty ifTrue: [^self].
	nums := GtPdfwArray new.
	labels first pageIndex > 1
		ifTrue: 
			[(GtPdfwPageLabelStart pageIndex: 1 label: GtPdfwDecimalLabel new)
				addTo: nums].
	labels do: [:each | each addTo: nums].
	aCatalog at: 'PageLabels'
		put: ((GtPdfwDictionary new)
				at: 'Nums' put: nums;
				yourself)
]

{ #category : 'accessing' }
GtPdfwDocumentWriter >> xObjectEntries [
	^xObjectEntries asArray
]
