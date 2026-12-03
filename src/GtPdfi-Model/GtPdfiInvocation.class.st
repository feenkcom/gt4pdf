"
I record one run of mutool by GtPdfiMutoolRunner: its arguments, exit status and stderr lines. I succeed when the exit status is 0; I convert to the JSON dictionary stored in the run record of a dump, from which GtPdfiDumpReader reads me back.
"
Class {
	#name : 'GtPdfiInvocation',
	#superclass : 'Object',
	#instVars : [
		'arguments',
		'exitStatus',
		'stderr'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInvocation class >> arguments: aCollection exitStatus: anInteger stderr: anotherCollection [
	^self new
		setArguments: aCollection
		exitStatus: anInteger
		stderr: anotherCollection
]

{ #category : 'accessing' }
GtPdfiInvocation >> arguments [
	^arguments
]

{ #category : 'converting' }
GtPdfiInvocation >> asJsonDictionary [
	^(Dictionary new)
		at: 'arguments' put: arguments;
		at: 'exitStatus' put: exitStatus;
		at: 'stderr' put: stderr;
		yourself
]

{ #category : 'accessing' }
GtPdfiInvocation >> exitStatus [
	^exitStatus
]

{ #category : 'printing' }
GtPdfiInvocation >> printOn: aStream [
	aStream
		nextPutAll: (' ' join: arguments);
		nextPutAll: ' -> ';
		print: exitStatus
]

{ #category : 'initialization' }
GtPdfiInvocation >> setArguments: aCollection exitStatus: anInteger stderr: anotherCollection [
	arguments := aCollection asArray.
	exitStatus := anInteger.
	stderr := anotherCollection asArray
]

{ #category : 'accessing' }
GtPdfiInvocation >> stderr [
	^stderr
]

{ #category : 'testing' }
GtPdfiInvocation >> succeeded [
	^exitStatus = 0
]

{ #category : 'accessing' }
GtPdfiInvocation >> what [
	^arguments at: 6 ifAbsent: ['']
]
