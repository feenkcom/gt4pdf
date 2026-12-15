"
I turn one annotation of a text snippet into runs, and into blocks that follow its block.
"
Class {
	#name : 'GtPdfwLepiterAnnotationVisitor',
	#superclass : 'Object',
	#traits : 'TLeAnnotationParseNodeVisitor',
	#classTraits : 'TLeAnnotationParseNodeVisitor classTrait',
	#instVars : [
		'textVisitor',
		'documenterNode'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterAnnotationVisitor class >> textVisitor: aTextVisitor documenterNode: aDocumenterAnnotationNode [
	^self new setTextVisitor: aTextVisitor
		documenterNode: aDocumenterAnnotationNode
]

{ #category : 'building' }
GtPdfwLepiterAnnotationVisitor >> addRun: anInlineRun [
	textVisitor addRun: anInlineRun
]

{ #category : 'building' }
GtPdfwLepiterAnnotationVisitor >> addUnresolvedCodeReference: aName label: aLabel [
	"WRITER.md §W11.4: the same run, without appendix link"
	self addRun: (self codeRun: aLabel).
	self build addProblem: (GtPdfwUnresolvedCodeReference subject: aName
				originSummary: self build currentSummary)
]

{ #category : 'building' }
GtPdfwLepiterAnnotationVisitor >> addUnsupported [
	"WRITER.md §W11.4: any other annotation is an inline code run of its source"
	self addRun: (self codeRun: self source).
	self build addProblem: (GtPdfwUnsupportedAnnotation subject: self source
				originSummary: self build currentSummary)
]

{ #category : 'accessing' }
GtPdfwLepiterAnnotationVisitor >> build [
	^textVisitor build
]

{ #category : 'building' }
GtPdfwLepiterAnnotationVisitor >> codeRun: aString [
	^GtPdfwTextRun string: aString
		style: (textVisitor style inlineCodeOf: textVisitor base)
]

{ #category : 'accessing' }
GtPdfwLepiterAnnotationVisitor >> location [
	"An annotation preview is identified by its source and position (§W11.7)"
	^self source , '@' , documenterNode startPosition printString
]

{ #category : 'building' }
GtPdfwLepiterAnnotationVisitor >> methodNameOf: aMethodNameNode [
	"Class>>selector, as written"
	^aMethodNameNode className asString
		, (aMethodNameNode classToken isNil ifTrue: [''] ifFalse: [' class'])
			, '>>' , aMethodNameNode methodName asString
]

{ #category : 'building' }
GtPdfwLepiterAnnotationVisitor >> rawLabelOf: anAnnotationNode default: aString [
	^anAnnotationNode hasLabel
		ifTrue: [anAnnotationNode label]
		ifFalse: [aString]
]

{ #category : 'initialization' }
GtPdfwLepiterAnnotationVisitor >> setTextVisitor: aTextVisitor documenterNode: aDocumenterAnnotationNode [
	textVisitor := aTextVisitor.
	documenterNode := aDocumenterAnnotationNode
]

{ #category : 'accessing' }
GtPdfwLepiterAnnotationVisitor >> source [
	^documenterNode source
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitAnnotation: anAnnotationNode [
	self addUnsupported
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitChangesAnnotation: anAnnotationNode [
	self addUnsupported
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitClassAnnotation: anAnnotationNode [
	| theClass label |
	theClass := anAnnotationNode imageObject.
	theClass isNil
		ifTrue: 
			[^self
				addUnresolvedCodeReference: anAnnotationNode referencedClassName asString
				label: (self rawLabelOf: anAnnotationNode
						default: anAnnotationNode referencedClassName asString)].
	label := anAnnotationNode hasLabel
				ifTrue: [anAnnotationNode labelNode labelFor: theClass]
				ifFalse: [theClass name].
	self addRun: (self build appendix
				linkRun: (self codeRun: label)
				to: (GtPdfwLepiterClassReference referencedClass: theClass)
				in: self build).
	anAnnotationNode expanded
		ifTrue: 
			[textVisitor addAfterLine: 
					{GtPdfwCodeBlock
						lines: (self build highlighter snippetLines: theClass definitionString)}]
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitExampleAnnotation: anAnnotationNode [
	"WRITER.md §W11.4: a label shows the example's value; previewExpanded adds a figure after the block"
	self withMethodOf: anAnnotationNode
		do: 
			[:method :name |
			anAnnotationNode hasLabel
				ifTrue: 
					[self
						addRun: (GtPdfwTextRun string: (self build
										labelOfExample: method
										name: name
										label: anAnnotationNode labelNode)
								style: textVisitor base)].
			anAnnotationNode previewExpanded
				ifTrue: 
					[textVisitor
						addAfterLine: (self build figureBlocksOf: (GtPdfwLepiterPreviewRequest
										build: self build
										method: method
										name: name
										settingsOf: anAnnotationNode
										location: self location
										kindName: 'annotation preview'))].
			(anAnnotationNode hasLabel or: [anAnnotationNode previewExpanded])
				ifFalse: 
					[self addRun: (self build appendix
								linkRun: (self codeRun: name)
								to: (GtPdfwLepiterMethodReference method: method name: name)
								in: self build)]]
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitFileReferenceAnnotation: anAnnotationNode [
	self addUnsupported
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitMethodAnnotation: anAnnotationNode [
	self withMethodOf: anAnnotationNode
		do: 
			[:method :name |
			self addRun: (self build appendix
						linkRun: (self codeRun: (anAnnotationNode hasLabel
										ifTrue: [anAnnotationNode labelNode labelFor: method]
										ifFalse: [name]))
						to: (GtPdfwLepiterMethodReference method: method name: name)
						in: self build).
			anAnnotationNode expanded
				ifTrue: 
					[textVisitor addAfterLine: 
							{GtPdfwCodeBlock lines: (self build highlighter methodLines: method)}]]
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitObjectReferenceAnnotation: anAnnotationNode [
	self addUnsupported
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitPackageAnnotation: anAnnotationNode [
	| thePackage name |
	thePackage := anAnnotationNode imageObject.
	name := anAnnotationNode packageAndTagName asString.
	thePackage isNil
		ifTrue: 
			[^self addUnresolvedCodeReference: name
				label: (self rawLabelOf: anAnnotationNode default: name)].
	self
		addRun: (self codeRun: (anAnnotationNode hasLabel
						ifTrue: [anAnnotationNode labelNode labelFor: thePackage]
						ifFalse: [name]))
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitPageAnnotation: anAnnotationNode [
	"WRITER.md §W11.5: by pageName, in the database of db= when given"
	anAnnotationNode pageName isNil ifTrue: [^self addUnsupported].
	self addRun: (self build linkResolver
				runForTitle: anAnnotationNode pageName asString
				databaseId: (anAnnotationNode dbUuidString ifNil: [''])
				label: (self rawLabelOf: anAnnotationNode
						default: anAnnotationNode pageName asString)
				style: textVisitor base
				in: self build)
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitPictureAnnotation: anAnnotationNode [
	self addUnsupported
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitPragmaAnnotation: anAnnotationNode [
	anAnnotationNode pragmaName isNil ifTrue: [^self addUnsupported].
	self addRun: (self codeRun: anAnnotationNode pragmaName asString)
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitSmaCCError: anErrorNode [
	self addUnsupported
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitSmaCCParseNode: aNode [
	self addUnsupported
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitSymbolAnnotation: anAnnotationNode [
	anAnnotationNode symbolName isNil ifTrue: [^self addUnsupported].
	self addRun: (self codeRun: anAnnotationNode symbolName asString)
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitTodoAnnotation: anAnnotationNode [
	self addRun: (GtPdfwTextRun
				string: (self rawLabelOf: anAnnotationNode default: self source)
				style: (textVisitor style italicOf: textVisitor base))
]

{ #category : 'visiting' }
GtPdfwLepiterAnnotationVisitor >> visitWordAnnotation: anAnnotationNode [
	self addUnsupported
]

{ #category : 'building' }
GtPdfwLepiterAnnotationVisitor >> withMethodOf: anAnnotationNode do: aBlock [
	"aBlock gets the method and its name; a class or method that does not exist gives the missing-code run"
	| nameNode behavior name |
	nameNode := anAnnotationNode nameNode.
	nameNode isNil ifTrue: [^self addUnsupported].
	name := self methodNameOf: nameNode.
	behavior := nameNode behavior.
	(behavior isNil or: [(behavior canUnderstand: nameNode methodName) not])
		ifTrue: 
			[^self addUnresolvedCodeReference: name
				label: (self rawLabelOf: anAnnotationNode default: name)].
	aBlock value: (behavior lookupSelector: nameNode methodName) value: name
]
