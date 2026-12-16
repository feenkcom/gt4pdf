"
I am the abstract target that checks commands and writes nothing: I count the open groups, reject an end group without an open group, and reject a command with a GtPdfwCommandError. GtPdfwValidatingTarget checks the commands of a document, GtPdfwFormValidatingTarget those of a form.
"
Class {
	#name : 'GtPdfwAbstractValidatingTarget',
	#superclass : 'GtPdfwTarget',
	#instVars : [
		'groupDepth'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'executing' }
GtPdfwAbstractValidatingTarget >> beginCommandIndex: anInteger [
	
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> commandBytes [
	^ByteArray new
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> commandFormRecord [
	^GtPdfwNoFormRecord new
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> commandOperators [
	^#()
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> contentSize [
	^0
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> deferredContext [
	"WRITER.md §W5.10: a validating target knows no destinations or labels"
	^GtPdfwNoDeferredContext new
]

{ #category : 'executing' }
GtPdfwAbstractValidatingTarget >> executeBeginGroup: aCommand [
	groupDepth := groupDepth + 1
]

{ #category : 'executing' }
GtPdfwAbstractValidatingTarget >> executeEndGroup: aCommand [
	groupDepth = 0 ifTrue: [self reject: aCommand because: 'no group is open'].
	groupDepth := groupDepth - 1
]

{ #category : 'executing' }
GtPdfwAbstractValidatingTarget >> finish [
	
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> groupDepth [
	^groupDepth
]

{ #category : 'initialization' }
GtPdfwAbstractValidatingTarget >> initialize [
	super initialize.
	groupDepth := 0
]

{ #category : 'validating' }
GtPdfwAbstractValidatingTarget >> reject: aCommand because: aString [
	GtPdfwCommandError signalFor: aCommand reason: aString
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> writtenObjectCount [
	^0
]

{ #category : 'accessing' }
GtPdfwAbstractValidatingTarget >> writtenObjectsAfter: anInteger [
	^#()
]
