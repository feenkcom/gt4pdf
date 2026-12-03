"
I am the content source of a form XObject invoked by a Do operation. I use the form's /Resources or, when it has none, those of my invoker, start from the invoker's state at the Do with the form /Matrix applied to the CTM, and am one form level deeper than my invoker.
"
Class {
	#name : 'GtPdfiFormContents',
	#superclass : 'GtPdfiContentSource',
	#instVars : [
		'form',
		'invoker',
		'invokingOperation'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFormContents class >> form: aFormXObject invoker: aContentSource operation: anOperation state: aGraphicsState [
	^self new
		setForm: aFormXObject
		invoker: aContentSource
		operation: anOperation
		state: aGraphicsState
]

{ #category : 'accessing' }
GtPdfiFormContents >> form [
	^form
]

{ #category : 'accessing' }
GtPdfiFormContents >> invoker [
	^invoker
]

{ #category : 'accessing' }
GtPdfiFormContents >> invokingOperation [
	^invokingOperation
]

{ #category : 'attribution' }
GtPdfiFormContents >> rendering [
	^invoker rendering
]

{ #category : 'initialization' }
GtPdfiFormContents >> setForm: aFormXObject invoker: aContentSource operation: anOperation state: aGraphicsState [
	"INSTRUCTIONS §7.1: a form uses its own /Resources, or the invoker's if absent"
	form := aFormXObject.
	invoker := aContentSource.
	invokingOperation := anOperation.
	self
		setDocument: aContentSource document
		resources: (aFormXObject resourcesOr: aContentSource resources)
		bytes: aFormXObject decodedBytes
		depth: aContentSource depth + 1.
	self buildFrom: aGraphicsState
]

{ #category : 'accessing' }
GtPdfiFormContents >> summaryItems [
	^
	{'Form' -> form.
	'Invoked by' -> invokingOperation.
	'Invoker' -> invoker}
]

{ #category : 'accessing' }
GtPdfiFormContents >> title [
	^'form ' , form object number printString , ' contents (Do /'
		, invokingOperation nameOperand , ' at operation '
		, invokingOperation index printString , ' of '
		, invoker title , ')'
]
