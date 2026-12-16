"
I write the commands of a form into its content, starting from an unknown graphics state, and build the form record. I check nothing: a form's commands were checked when the form was made.
"
Class {
	#name : 'GtPdfwFormTarget',
	#superclass : 'GtPdfwContentTarget',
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

{ #category : 'validating' }
GtPdfwFormTarget >> check: aCommand [
	"WRITER.md §W5.5: checked once, when the form was made (GtPdfwForm class>>bounds:commands:)"
	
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

{ #category : 'accessing' }
GtPdfwFormTarget >> deferredContext [
	"A form has no deferred pages"
	^GtPdfwNoDeferredContext new
]

{ #category : 'executing' }
GtPdfwFormTarget >> endOfSource [
	
]

{ #category : 'executing' }
GtPdfwFormTarget >> finish [
	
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

{ #category : 'running' }
GtPdfwFormTarget >> run: aForm [
	"WRITER.md §W5.5: the comment lines of a form carry the 1-based index within the form"
	formRecord := GtPdfwFormRecord form: aForm reference: formContent reference.
	aForm commands doWithIndex: 
			[:each :index |
			formRecord add: (self recordExecutionOf: each index: index)
				bytes: self commandBytes].
	^formRecord
]

{ #category : 'initialization' }
GtPdfwFormTarget >> setDocumentWriter: aDocumentWriter content: aFormContent formCommandIndex: anInteger [
	"WRITER.md §W6.4: a form starts from an unknown state"
	self setDocumentWriter: aDocumentWriter
		tracker: GtPdfwGraphicsStateTracker unknown.
	formContent := aFormContent.
	formCommandIndex := anInteger
]

{ #category : 'accessing' }
GtPdfwFormTarget >> writtenObjectCount [
	^0
]

{ #category : 'accessing' }
GtPdfwFormTarget >> writtenObjectsAfter: anInteger [
	"The objects written while a form runs are listed with the form command of the page"
	^#()
]
