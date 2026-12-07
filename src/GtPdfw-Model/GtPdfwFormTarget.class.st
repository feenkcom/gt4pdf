"
I run the commands of a form into its content, starting from an unknown graphics state, reject the commands a form may not contain, and build the form record.
"
Class {
	#name : 'GtPdfwFormTarget',
	#superclass : 'GtPdfwPdfTarget',
	#instVars : [
		'formContent',
		'formCommandIndex',
		'formRecord'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFormTarget class >> on: aDocumentWriter content: aFormContent formCommandIndex: anInteger [
	^self new
		setDocumentWriter: aDocumentWriter
		content: aFormContent
		formCommandIndex: anInteger
]

{ #category : 'accessing' }
GtPdfwFormTarget >> codeCommandIndex [
	"Codes first used inside a form keep the index of the form command of the execution"
	^formCommandIndex
]

{ #category : 'accessing' }
GtPdfwFormTarget >> contentStream [
	^formContent
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeBeginPage: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeDeferredPages: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeDestination: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeEndPage: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeForm: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeInformation: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeLink: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeOutline: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executePageLabel: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormTarget >> executeResumeDeferredPage: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'private' }
GtPdfwFormTarget >> noteNestingOf: aCommand [
	"A form's nesting counts where the form is drawn (GtPdfwFormCommand>>innerNesting)"
	
]

{ #category : 'printing' }
GtPdfwFormTarget >> printOn: aStream [
	aStream
		nextPutAll: 'form target of ';
		print: formContent
]

{ #category : 'validating' }
GtPdfwFormTarget >> rejectInForm: aCommand [
	"WRITER.md §W5.5: a form may contain fills, strokes, text, images and groups, not forms, links or destinations"
	self reject: aCommand because: 'inside a form'
]

{ #category : 'running' }
GtPdfwFormTarget >> run: aForm [
	"WRITER.md §W5.5: the comment lines of a form carry the 1-based index within the form"
	formRecord := GtPdfwFormRecord form: aForm reference: formContent reference.
	aForm commands
		doWithIndex: [:each :index | self runCommand: each index: index].
	groupDepth = 0
		ifFalse: 
			[self reject: GtPdfwNoCommand new
				because: 'the groups of a form are not balanced'].
	^formRecord
]

{ #category : 'running' }
GtPdfwFormTarget >> runCommand: aCommand index: anInteger [
	| start |
	start := formContent contentSize.
	self beginCommandIndex: anInteger.
	aCommand executeOn: self.
	formRecord add: (GtPdfwCommandRecord
				index: anInteger
				command: aCommand
				interval: (start + 1 to: start + self commandBytes size)
				operators: self commandOperators
				objects: #())
		bytes: self commandBytes
]

{ #category : 'initialization' }
GtPdfwFormTarget >> setDocumentWriter: aDocumentWriter content: aFormContent formCommandIndex: anInteger [
	"WRITER.md §W6.4: a form starts from an unknown state"
	self setDocumentWriter: aDocumentWriter.
	formContent := aFormContent.
	formCommandIndex := anInteger.
	tracker := GtPdfwGraphicsStateTracker unknown.
	self enterContentOfForm
]
