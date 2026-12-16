"
I am the abstract target that writes commands into a content stream through a document writer: fills, strokes, text, images, forms and groups, tracking the graphics state so that state operators are written only when they change. Each command is checked first (check:). GtPdfwPdfTarget writes pages and the document and checks with its validator; GtPdfwFormTarget writes the content of a form, whose commands were checked when it was made.
"
Class {
	#name : 'GtPdfwContentTarget',
	#superclass : 'GtPdfwTarget',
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

{ #category : 'writing' }
GtPdfwContentTarget >> appendContent: aByteArray [
	self contentStream appendContent: aByteArray.
	commandBytes nextPutAll: aByteArray
]

{ #category : 'executing' }
GtPdfwContentTarget >> beginCommandIndex: anInteger [
	commandIndex := anInteger.
	commandBytes := WriteStream on: (ByteArray new: 64).
	commandOperators := OrderedCollection new.
	commandFormRecord := GtPdfwNoFormRecord new
]

{ #category : 'validating' }
GtPdfwContentTarget >> check: aCommand [
	"Before a command is written: the PDF target asks its validator, a form target's commands were checked when the form was made"
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwContentTarget >> codeCommandIndex [
	"WRITER.md §W7.4: a font code keeps the index of the first command that used it"
	^commandIndex
]

{ #category : 'accessing' }
GtPdfwContentTarget >> commandBytes [
	^commandBytes contents
]

{ #category : 'accessing' }
GtPdfwContentTarget >> commandFormRecord [
	^commandFormRecord
]

{ #category : 'accessing' }
GtPdfwContentTarget >> commandOperators [
	^commandOperators asArray
]

{ #category : 'state' }
GtPdfwContentTarget >> componentsOf: aColor [
	^
	{aColor red.
	aColor green.
	aColor blue}
]

{ #category : 'accessing' }
GtPdfwContentTarget >> contentSize [
	^self contentStream contentSize
]

{ #category : 'accessing' }
GtPdfwContentTarget >> contentStream [
	"The content stream being written: a page or the content of a form"
	self subclassResponsibility
]

{ #category : 'views' }
GtPdfwContentTarget >> contentTextOfLastCommandIn: aContentRecord [
	^aContentRecord highlightedTextOfLastCommand
]

{ #category : 'accessing' }
GtPdfwContentTarget >> documentWriter [
	^documentWriter
]

{ #category : 'writing' }
GtPdfwContentTarget >> drawXObject: aName placing: aBlock [
	"WRITER.md §W5.3, §W6.4: in PDF the fill alpha also applies to images and forms, so it goes back to 1 first"
	self useFillAlpha: 1.
	self writeOperator: 'q' operands: #().
	aBlock value.
	self writeOperator: 'Do' operands: {GtPdfwName named: aName}.
	self writeOperator: 'Q' operands: #()
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeBeginGroup: aCommand [
	self check: aCommand.
	self writeCommentOf: aCommand.
	self noteNestingOf: aCommand.
	self writeOperator: 'q' operands: #().
	tracker push.
	aCommand transform isIdentity
		ifFalse: [self writeOperator: 'cm' operands: aCommand transform operands].
	aCommand clip writeOn: self
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeBeginPage: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeDeferredPages: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeDestination: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeEndGroup: aCommand [
	self check: aCommand.
	self writeCommentOf: aCommand.
	self writeOperator: 'Q' operands: #().
	tracker pop
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeEndPage: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeFill: aCommand [
	self check: aCommand.
	self writeCommentOf: aCommand.
	self useFillAlpha: aCommand color alpha.
	self useFillColor: aCommand color.
	self writePath: aCommand path.
	self writeOperator: aCommand rule fillOperator operands: #()
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeForm: aCommand [
	"WRITER.md §W5.5, §W6.4: the form's commands run when its first form command runs; cm unless the transform is the identity"
	| name |
	self check: aCommand.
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
GtPdfwContentTarget >> executeImage: aCommand [
	"WRITER.md §W6.4: the image is reserved on first use before the fill alpha goes back to 1; it is always placed by its matrix"
	| name |
	self check: aCommand.
	self writeCommentOf: aCommand.
	self noteNestingOf: aCommand.
	name := self contentStream resourceNames
				nameOfImage: (documentWriter referenceOfImage: aCommand image).
	self drawXObject: name
		placing: [self writeOperator: 'cm' operands: aCommand placement operands]
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeInformation: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeLink: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeOutline: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executePageLabel: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeResumeDeferredPage: aCommand [
	self check: aCommand
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeStroke: aCommand [
	self check: aCommand.
	self writeCommentOf: aCommand.
	self useStrokeAlpha: aCommand color alpha.
	self useStrokeColor: aCommand color.
	self useStrokeStyle: aCommand style.
	self writePath: aCommand path.
	self writeOperator: 'S' operands: #()
]

{ #category : 'executing' }
GtPdfwContentTarget >> executeText: aCommand [
	"WRITER.md §W6.4: an empty glyph run writes nothing but its comment line and does not use its font"
	self check: aCommand.
	self writeCommentOf: aCommand.
	aCommand glyphRun isEmpty ifFalse: [self writeText: aCommand]
]

{ #category : 'views' }
GtPdfwContentTarget >> gtGraphicsStateFor: aView [
	<gtView>
	^(aView forward)
		title: 'Graphics state';
		question: 'Which graphics state is in effect, as the writer tracks it?';
		priority: 30;
		object: [tracker];
		view: #gtStateFor:
]

{ #category : 'views' }
GtPdfwContentTarget >> gtObjectsWrittenFor: aView [
	<gtView>
	^(aView forward)
		title: 'Objects written';
		question: 'Which PDF objects have been written so far?';
		priority: 40;
		object: [documentWriter fileWriter];
		view: #gtObjectsFor:
]

{ #category : 'views' }
GtPdfwContentTarget >> gtProblemsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Problems';
		question: 'What could the writer of this target not write exactly as asked, and where did it come from?';
		priority: 50;
		object: [documentWriter];
		view: #gtProblemsFor:
]

{ #category : 'writing' }
GtPdfwContentTarget >> hexStringOfCodes: aCollection [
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
GtPdfwContentTarget >> noteNestingOf: aCommand [
	"WRITER.md §W5.11: the conformance limits how deep graphics states nest, forms included"
	documentWriter noteNestingDepth: tracker depth + aCommand innerNesting
		origin: aCommand origin
]

{ #category : 'accessing' }
GtPdfwContentTarget >> problems [
	^documentWriter problems
]

{ #category : 'writing' }
GtPdfwContentTarget >> run: aForm into: aFormContent [
	commandFormRecord := (GtPdfwFormTarget
				on: documentWriter
				content: aFormContent
				formCommandIndex: commandIndex) run: aForm
]

{ #category : 'initialization' }
GtPdfwContentTarget >> setDocumentWriter: aDocumentWriter tracker: aGraphicsStateTracker [
	documentWriter := aDocumentWriter.
	tracker := aGraphicsStateTracker.
	self beginCommandIndex: 0
]

{ #category : 'writing' }
GtPdfwContentTarget >> showArrayOf: aGlyphRun codes: anArray [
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
GtPdfwContentTarget >> tracker [
	^tracker
]

{ #category : 'state' }
GtPdfwContentTarget >> useFillAlpha: aNumber [
	"WRITER.md §W5.3: alpha goes through graphics states, written only when it changes"
	tracker state fillAlpha = aNumber ifTrue: [^self].
	self writeExtGState: (GtPdfwExtGState fillAlpha: aNumber).
	tracker state fillAlpha: aNumber
]

{ #category : 'state' }
GtPdfwContentTarget >> useFillColor: aColor [
	| components |
	components := self componentsOf: aColor.
	tracker state fillColor = components ifTrue: [^self].
	self writeOperator: 'rg'
		operands: (components collect: [:each | GtPdfwReal value: each]).
	tracker state fillColor: components
]

{ #category : 'state' }
GtPdfwContentTarget >> useFont: aName size: aNumber [
	| font |
	font := GtPdfwTextFont name: aName pointSize: aNumber.
	tracker state font = font ifTrue: [^self].
	self writeOperator: 'Tf'
		operands: 
			{GtPdfwName named: aName.
			GtPdfwReal value: aNumber}.
	tracker state font: font
]

{ #category : 'state' }
GtPdfwContentTarget >> useStrokeAlpha: aNumber [
	tracker state strokeAlpha = aNumber ifTrue: [^self].
	self writeExtGState: (GtPdfwExtGState strokeAlpha: aNumber).
	tracker state strokeAlpha: aNumber
]

{ #category : 'state' }
GtPdfwContentTarget >> useStrokeColor: aColor [
	| components |
	components := self componentsOf: aColor.
	tracker state strokeColor = components ifTrue: [^self].
	self writeOperator: 'RG'
		operands: (components collect: [:each | GtPdfwReal value: each]).
	tracker state strokeColor: components
]

{ #category : 'state' }
GtPdfwContentTarget >> useStrokeStyle: aStrokeStyle [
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
GtPdfwContentTarget >> writeCommentOf: aCommand [
	self
		appendContent: (documentWriter fileWriter mode commentLineFor: aCommand
				index: commandIndex)
]

{ #category : 'writing' }
GtPdfwContentTarget >> writeExtGState: anExtGState [
	| name |
	name := self contentStream resourceNames
				nameOfExtGState: (documentWriter referenceOfExtGState: anExtGState).
	self writeOperator: 'gs' operands: {GtPdfwName named: name}
]

{ #category : 'writing' }
GtPdfwContentTarget >> writeOperator: aString operands: anArray [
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
GtPdfwContentTarget >> writePath: aPath [
	aPath segments
		do: [:each | self writeOperator: each operator operands: each operands]
]

{ #category : 'writing' }
GtPdfwContentTarget >> writeShow: aGlyphRun codes: anArray [
	"WRITER.md §W6.4: Tj, or TJ when an entry has a non-zero adjustment"
	aGlyphRun hasAdjustments
		ifTrue: 
			[self writeOperator: 'TJ'
				operands: {self showArrayOf: aGlyphRun codes: anArray}]
		ifFalse: [self writeOperator: 'Tj' operands: {self hexStringOfCodes: anArray}]
]

{ #category : 'writing' }
GtPdfwContentTarget >> writeText: aCommand [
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
GtPdfwContentTarget >> writtenObjectCount [
	^documentWriter fileWriter writtenEntryCount
]

{ #category : 'accessing' }
GtPdfwContentTarget >> writtenObjectsAfter: anInteger [
	^documentWriter fileWriter writtenEntriesAfter: anInteger
]
