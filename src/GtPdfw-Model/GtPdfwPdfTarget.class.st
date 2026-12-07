"
I turn commands into content-stream operators and PDF objects through a document writer, tracking the graphics state so that state operators are written only when they change.
"
Class {
	#name : 'GtPdfwPdfTarget',
	#superclass : 'GtPdfwValidatingTarget',
	#instVars : [
		'documentWriter',
		'tracker',
		'commandIndex',
		'commandBytes',
		'commandOperators',
		'commandFormRecord'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPdfTarget class >> on: aDocumentWriter [
	^self new setDocumentWriter: aDocumentWriter
]

{ #category : 'writing' }
GtPdfwPdfTarget >> appendContent: aByteArray [
	self contentStream appendContent: aByteArray.
	commandBytes nextPutAll: aByteArray
]

{ #category : 'executing' }
GtPdfwPdfTarget >> beginCommandIndex: anInteger [
	commandIndex := anInteger.
	commandBytes := WriteStream on: (ByteArray new: 64).
	commandOperators := OrderedCollection new.
	commandFormRecord := GtPdfwNoFormRecord new
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> bytes [
	^documentWriter fileWriter sink contents
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> codeCommandIndex [
	"WRITER.md §W7.4: a font code keeps the index of the first command that used it"
	^commandIndex
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> commandBytes [
	^commandBytes contents
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> commandFormRecord [
	^commandFormRecord
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> commandOperators [
	^commandOperators asArray
]

{ #category : 'state' }
GtPdfwPdfTarget >> componentsOf: aColor [
	^
	{aColor red.
	aColor green.
	aColor blue}
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> contentSize [
	^self contentStream contentSize
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> contentStream [
	"The content stream being written: the current page here, the form's content in a form target"
	^documentWriter currentPage
]

{ #category : 'views' }
GtPdfwPdfTarget >> contentTextOfLastCommandIn: aContentRecord [
	^aContentRecord highlightedTextOfLastCommand
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> currentPageReference [
	^documentWriter currentPage reference
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> deferredContext [
	^GtPdfwDocumentDeferredContext on: documentWriter
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> documentWriter [
	^documentWriter
]

{ #category : 'writing' }
GtPdfwPdfTarget >> drawXObject: aName placing: aBlock [
	"WRITER.md §W5.3, §W6.4: in PDF the fill alpha also applies to images and forms, so it goes back to 1 first"
	self useFillAlpha: 1.
	self writeOperator: 'q' operands: #().
	aBlock value.
	self writeOperator: 'Do' operands: {GtPdfwName named: aName}.
	self writeOperator: 'Q' operands: #()
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeBeginGroup: aCommand [
	super executeBeginGroup: aCommand.
	self writeCommentOf: aCommand.
	self noteNestingOf: aCommand.
	self writeOperator: 'q' operands: #().
	tracker push.
	aCommand transform isIdentity
		ifFalse: [self writeOperator: 'cm' operands: aCommand transform operands].
	aCommand clip writeOn: self
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeBeginPage: aCommand [
	super executeBeginPage: aCommand.
	documentWriter beginPage: aCommand pageSize.
	tracker := GtPdfwGraphicsStateTracker initial
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeDeferredPages: aCommand [
	super executeDeferredPages: aCommand.
	documentWriter addDeferredPages: aCommand count size: aCommand pageSize
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeDestination: aCommand [
	super executeDestination: aCommand.
	self writeCommentOf: aCommand.
	documentWriter
		defineDestination: aCommand name
		top: aCommand top
		origin: aCommand origin summary
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeEndGroup: aCommand [
	super executeEndGroup: aCommand.
	self writeCommentOf: aCommand.
	self writeOperator: 'Q' operands: #().
	tracker pop
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeEndPage: aCommand [
	super executeEndPage: aCommand.
	documentWriter endPage
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeFill: aCommand [
	super executeFill: aCommand.
	self writeCommentOf: aCommand.
	self useFillAlpha: aCommand color alpha.
	self useFillColor: aCommand color.
	self writePath: aCommand path.
	self writeOperator: aCommand rule fillOperator operands: #()
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeForm: aCommand [
	"WRITER.md §W5.5, §W6.4: the form's commands run when its first form command runs; cm unless the transform is the identity"
	| name |
	super executeForm: aCommand.
	self writeCommentOf: aCommand.
	self noteNestingOf: aCommand.
	name := self contentStream resourceNames
				nameOfForm: (documentWriter referenceOfForm: aCommand form
						ifNew: [:aFormContent | self run: aCommand form into: aFormContent]).
	self drawXObject: name
		placing: 
			[aCommand transform isIdentity
				ifFalse: [self writeOperator: 'cm' operands: aCommand transform operands]]
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeImage: aCommand [
	"WRITER.md §W6.4: the image is reserved on first use before the fill alpha goes back to 1; it is always placed by its matrix"
	| name |
	super executeImage: aCommand.
	self writeCommentOf: aCommand.
	self noteNestingOf: aCommand.
	name := self contentStream resourceNames
				nameOfImage: (documentWriter referenceOfImage: aCommand image).
	self drawXObject: name
		placing: [self writeOperator: 'cm' operands: aCommand placement operands]
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeInformation: aCommand [
	super executeInformation: aCommand.
	documentWriter information: aCommand information
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeLink: aCommand [
	super executeLink: aCommand.
	self writeCommentOf: aCommand.
	documentWriter
		addLink: (GtPdfwLinkAnnotation rectangle: aCommand rectangle
				target: aCommand target)
		origin: aCommand origin summary
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeOutline: aCommand [
	super executeOutline: aCommand.
	documentWriter
		addOutlineItemTitled: aCommand title
		level: aCommand level
		destination: aCommand destinationName
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executePageLabel: aCommand [
	super executePageLabel: aCommand.
	documentWriter pageLabel: aCommand label
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeResumeDeferredPage: aCommand [
	super executeResumeDeferredPage: aCommand.
	documentWriter resumeDeferredPage.
	tracker := GtPdfwGraphicsStateTracker initial
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeStroke: aCommand [
	super executeStroke: aCommand.
	self writeCommentOf: aCommand.
	self useStrokeAlpha: aCommand color alpha.
	self useStrokeColor: aCommand color.
	self useStrokeStyle: aCommand style.
	self writePath: aCommand path.
	self writeOperator: 'S' operands: #()
]

{ #category : 'executing' }
GtPdfwPdfTarget >> executeText: aCommand [
	"WRITER.md §W6.4: an empty glyph run writes nothing but its comment line and does not use its font"
	super executeText: aCommand.
	self writeCommentOf: aCommand.
	aCommand glyphRun isEmpty ifFalse: [self writeText: aCommand]
]

{ #category : 'executing' }
GtPdfwPdfTarget >> finish [
	documentWriter finish
]

{ #category : 'views' }
GtPdfwPdfTarget >> gtGraphicsStateFor: aView [
	<gtView>
	^(aView forward)
		title: 'Graphics state';
		question: 'Which graphics state is in effect, as the writer tracks it?';
		priority: 30;
		object: [tracker];
		view: #gtStateFor:
]

{ #category : 'views' }
GtPdfwPdfTarget >> gtObjectsWrittenFor: aView [
	<gtView>
	^(aView forward)
		title: 'Objects written';
		question: 'Which PDF objects have been written so far?';
		priority: 40;
		object: [documentWriter fileWriter];
		view: #gtObjectsFor:
]

{ #category : 'views' }
GtPdfwPdfTarget >> gtProblemsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Problems';
		question: 'What could the writer of this target not write exactly as asked, and where did it come from?';
		priority: 50;
		object: [documentWriter];
		view: #gtProblemsFor:
]

{ #category : 'writing' }
GtPdfwPdfTarget >> hexStringOfCodes: aCollection [
	"WRITER.md §W7.4: each code as 2 bytes, big-endian, in one hex string"
	^GtPdfwHexString
		bytes: (ByteArray streamContents: 
					[:aStream |
					aCollection do: 
							[:each |
							aStream
								nextPut: each // 256;
								nextPut: each \\ 256]])
]

{ #category : 'private' }
GtPdfwPdfTarget >> noteNestingOf: aCommand [
	"WRITER.md §W5.11: the conformance limits how deep graphics states nest, forms included"
	documentWriter noteNestingDepth: tracker depth + aCommand innerNesting
		origin: aCommand origin
]

{ #category : 'printing' }
GtPdfwPdfTarget >> printOn: aStream [
	aStream
		nextPutAll: 'PDF target, ';
		print: documentWriter
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> problems [
	^documentWriter problems
]

{ #category : 'writing' }
GtPdfwPdfTarget >> run: aForm into: aFormContent [
	commandFormRecord := (GtPdfwFormTarget
				on: documentWriter
				content: aFormContent
				formCommandIndex: commandIndex) run: aForm
]

{ #category : 'initialization' }
GtPdfwPdfTarget >> setDocumentWriter: aDocumentWriter [
	documentWriter := aDocumentWriter.
	tracker := GtPdfwGraphicsStateTracker initial.
	self beginCommandIndex: 0
]

{ #category : 'writing' }
GtPdfwPdfTarget >> showArrayOf: aGlyphRun codes: anArray [
	"PDF 32000-1 §9.4.3: a number in a TJ array moves the next glyph left by thousandths of the text size"
	| items pending |
	items := OrderedCollection new.
	pending := OrderedCollection new.
	aGlyphRun entries with: anArray
		do: 
			[:entry :code |
			pending add: code.
			entry hasAdjustment
				ifTrue: 
					[items add: (self hexStringOfCodes: pending).
					items add: (GtPdfwReal value: entry adjustment).
					pending := OrderedCollection new]].
	pending isEmpty ifFalse: [items add: (self hexStringOfCodes: pending)].
	^GtPdfwArray withAll: items
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> tracker [
	^tracker
]

{ #category : 'state' }
GtPdfwPdfTarget >> useFillAlpha: aNumber [
	"WRITER.md §W5.3: alpha goes through graphics states, written only when it changes"
	tracker state fillAlpha = aNumber ifTrue: [^self].
	self writeGraphicsState: (GtPdfwGraphicsState fillAlpha: aNumber).
	tracker state fillAlpha: aNumber
]

{ #category : 'state' }
GtPdfwPdfTarget >> useFillColor: aColor [
	| components |
	components := self componentsOf: aColor.
	tracker state fillColor = components ifTrue: [^self].
	self writeOperator: 'rg'
		operands: (components collect: [:each | GtPdfwReal value: each]).
	tracker state fillColor: components
]

{ #category : 'state' }
GtPdfwPdfTarget >> useFont: aName size: aNumber [
	| font |
	font :=
			{aName.
			aNumber}.
	tracker state font = font ifTrue: [^self].
	self writeOperator: 'Tf'
		operands: 
			{GtPdfwName named: aName.
			GtPdfwReal value: aNumber}.
	tracker state font: font
]

{ #category : 'state' }
GtPdfwPdfTarget >> useStrokeAlpha: aNumber [
	tracker state strokeAlpha = aNumber ifTrue: [^self].
	self writeGraphicsState: (GtPdfwGraphicsState strokeAlpha: aNumber).
	tracker state strokeAlpha: aNumber
]

{ #category : 'state' }
GtPdfwPdfTarget >> useStrokeColor: aColor [
	| components |
	components := self componentsOf: aColor.
	tracker state strokeColor = components ifTrue: [^self].
	self writeOperator: 'RG'
		operands: (components collect: [:each | GtPdfwReal value: each]).
	tracker state strokeColor: components
]

{ #category : 'state' }
GtPdfwPdfTarget >> useStrokeStyle: aStrokeStyle [
	| state |
	state := tracker state.
	state lineWidth = aStrokeStyle width
		ifFalse: 
			[self writeOperator: 'w' operands: {GtPdfwReal value: aStrokeStyle width}.
			state lineWidth: aStrokeStyle width].
	state lineCap = aStrokeStyle cap
		ifFalse: 
			[self writeOperator: 'J'
				operands: {GtPdfwInteger value: aStrokeStyle cap operand}.
			state lineCap: aStrokeStyle cap].
	state lineJoin = aStrokeStyle join
		ifFalse: 
			[self writeOperator: 'j'
				operands: {GtPdfwInteger value: aStrokeStyle join operand}.
			state lineJoin: aStrokeStyle join].
	state dash = aStrokeStyle dash
		ifFalse: 
			[self writeOperator: 'd' operands: aStrokeStyle dash operands.
			state dash: aStrokeStyle dash]
]

{ #category : 'writing' }
GtPdfwPdfTarget >> writeCommentOf: aCommand [
	self
		appendContent: (documentWriter fileWriter mode commentLineFor: aCommand
				index: commandIndex)
]

{ #category : 'writing' }
GtPdfwPdfTarget >> writeGraphicsState: aGraphicsState [
	| name |
	name := self contentStream resourceNames
				nameOfGraphicsState: (documentWriter
						referenceOfGraphicsState: aGraphicsState).
	self writeOperator: 'gs' operands: {GtPdfwName named: name}
]

{ #category : 'writing' }
GtPdfwPdfTarget >> writeOperator: aString operands: anArray [
	"WRITER.md §W6.4: every operator on its own line, operands separated by one space"
	| sink |
	sink := GtPdfwMemorySink mode: documentWriter fileWriter mode.
	anArray do: 
			[:each |
			each writeOn: sink.
			sink space].
	sink
		nextPutAscii: aString;
		lf.
	self appendContent: sink contents.
	commandOperators add: aString
]

{ #category : 'writing' }
GtPdfwPdfTarget >> writePath: aPath [
	aPath segments
		do: [:each | self writeOperator: each operator operands: each operands]
]

{ #category : 'writing' }
GtPdfwPdfTarget >> writeShow: aGlyphRun codes: anArray [
	"WRITER.md §W6.4: Tj, or TJ when an entry has a non-zero adjustment"
	aGlyphRun hasAdjustments
		ifTrue: 
			[self writeOperator: 'TJ'
				operands: {self showArrayOf: aGlyphRun codes: anArray}]
		ifFalse: [self writeOperator: 'Tj' operands: {self hexStringOfCodes: anArray}]
]

{ #category : 'writing' }
GtPdfwPdfTarget >> writeText: aCommand [
	"WRITER.md §W4.5 item 3, §W6.4: the font is reserved on first use, before the graphics state of the fill alpha"
	| run resource codes |
	run := aCommand glyphRun.
	resource := documentWriter fontResourceOf: run face.
	self contentStream resourceNames nameOfFont: resource.
	codes := resource codesOf: run commandIndex: self codeCommandIndex.
	documentWriter addMissingGlyphsOf: run origin: aCommand origin.
	self useFillAlpha: aCommand color alpha.
	self useFillColor: aCommand color.
	self writeOperator: 'BT' operands: #().
	self useFont: resource name size: run fontSize.
	self writeOperator: 'Tm'
		operands: (
			{1.
			0.
			0.
			1.
			aCommand position x.
			aCommand position y}
					collect: [:each | GtPdfwReal value: each]).
	self writeShow: run codes: codes.
	self writeOperator: 'ET' operands: #()
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> writtenObjectCount [
	^documentWriter fileWriter writtenEntryCount
]

{ #category : 'accessing' }
GtPdfwPdfTarget >> writtenObjectsAfter: anInteger [
	^documentWriter fileWriter writtenEntriesAfter: anInteger
]
