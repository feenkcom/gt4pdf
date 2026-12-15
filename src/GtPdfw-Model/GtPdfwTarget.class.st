"
I am the abstract target that commands execute on, with one execute method per command class. An execution also asks its target what the last command did (content size, command bytes and operators, written objects, the current page, the group depth, the problems); GtPdfwValidatingTarget answers that, and every other target refines it.
"
Class {
	#name : 'GtPdfwTarget',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'executing' }
GtPdfwTarget >> beginCommandIndex: anInteger [
	self subclassResponsibility
]

{ #category : 'views' }
GtPdfwTarget >> contentTextOfLastCommandIn: aContentRecord [
	^'This target writes no PDF content; the Page preview shows what the commands draw.'
		asRopedText
]

{ #category : 'executing' }
GtPdfwTarget >> deferredContext [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> endOfSource [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeBeginGroup: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeBeginPage: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeDeferredPages: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeDestination: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeEndGroup: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeEndPage: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeFill: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeForm: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeImage: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeInformation: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeLink: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeOutline: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executePageLabel: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeResumeDeferredPage: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeStroke: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> executeText: aCommand [
	self subclassResponsibility
]

{ #category : 'executing' }
GtPdfwTarget >> finish [
	self subclassResponsibility
]
