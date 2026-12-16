"
I check the commands of a form once, when GtPdfwForm class>>bounds:commands: makes it (WRITER.md §W5.5): fills, strokes, text, images and balanced groups are allowed, every other command is rejected as ""inside a form"".
"
Class {
	#name : 'GtPdfwFormValidatingTarget',
	#superclass : 'GtPdfwAbstractValidatingTarget',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> endOfSource [
	groupDepth = 0
		ifFalse: 
			[self reject: GtPdfwNoCommand new
				because: 'the groups of a form are not balanced']
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeBeginPage: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeDeferredPages: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeDestination: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeEndPage: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeFill: aCommand [
	
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeForm: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeImage: aCommand [
	
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeInformation: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeLink: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeOutline: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executePageLabel: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeResumeDeferredPage: aCommand [
	self rejectInForm: aCommand
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeStroke: aCommand [
	
]

{ #category : 'executing' }
GtPdfwFormValidatingTarget >> executeText: aCommand [
	
]

{ #category : 'printing' }
GtPdfwFormValidatingTarget >> printOn: aStream [
	aStream
		nextPutAll: 'form validating target, group depth ';
		print: groupDepth
]

{ #category : 'validating' }
GtPdfwFormValidatingTarget >> rejectInForm: aCommand [
	"WRITER.md §W5.5: a form may contain fills, strokes, text, images and groups, not forms, links or destinations"
	self reject: aCommand because: 'inside a form'
]

{ #category : 'running' }
GtPdfwFormValidatingTarget >> run: aCollectionOfCommands [
	aCollectionOfCommands do: [:each | each executeOn: self].
	self endOfSource
]
