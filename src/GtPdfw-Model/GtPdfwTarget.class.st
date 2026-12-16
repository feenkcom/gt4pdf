"
I am the abstract target that commands execute on, with one execute method per command class. An execution records each command through me (recordExecutionOf:index:: content size, command bytes and operators, written objects, the form written) and asks for the current page, the group depth and the problems; GtPdfwValidatingTarget and GtPdfwPdfTarget answer that.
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

{ #category : 'accessing' }
GtPdfwTarget >> commandBytes [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwTarget >> commandFormRecord [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwTarget >> commandOperators [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwTarget >> contentSize [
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

{ #category : 'executing' }
GtPdfwTarget >> recordExecutionOf: aCommand index: anInteger [
	"WRITER.md §W6.7: run one command and answer its record: the bytes and operators it wrote, the objects written meanwhile and the form it wrote"
	| start objectCount |
	start := self contentSize.
	objectCount := self writtenObjectCount.
	self beginCommandIndex: anInteger.
	aCommand executeOn: self.
	^GtPdfwCommandRecord
		index: anInteger
		command: aCommand
		interval: (start + 1 to: start + self commandBytes size)
		operators: self commandOperators
		objects: (self writtenObjectsAfter: objectCount)
		formRecord: self commandFormRecord
]

{ #category : 'accessing' }
GtPdfwTarget >> writtenObjectCount [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwTarget >> writtenObjectsAfter: anInteger [
	self subclassResponsibility
]
