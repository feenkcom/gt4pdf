"
I record the mutool invocations of one extraction: the executable, each invocation with its arguments, exit status and stderr lines, and the pages that failed. I am written as run.json and read back with the dump; my distinct stderr lines become findings, except the messages about objects the dump lists as missing.
"
Class {
	#name : 'GtPdfiRunRecord',
	#superclass : 'Object',
	#instVars : [
		'executable',
		'invocations',
		'failedPages'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRunRecord class >> executable: aString invocations: aCollection failedPages: anotherCollection [
	^self new
		setExecutable: aString
		invocations: aCollection
		failedPages: anotherCollection
]

{ #category : 'converting' }
GtPdfiRunRecord >> asJsonDictionary [
	^(Dictionary new)
		at: 'schema' put: 'gtpdfi-run';
		at: 'version' put: 1;
		at: 'executable' put: executable;
		at: 'invocations'
			put: (invocations collect: [:each | each asJsonDictionary]);
		at: 'failedPages' put: failedPages;
		yourself
]

{ #category : 'accessing' }
GtPdfiRunRecord >> distinctStderrLines [
	| lines |
	lines := OrderedCollection new.
	invocations do: 
			[:each |
			each stderr
				do: [:line | (lines includes: line) ifFalse: [lines add: line]]].
	^lines asArray
]

{ #category : 'accessing' }
GtPdfiRunRecord >> executable [
	^executable
]

{ #category : 'accessing' }
GtPdfiRunRecord >> failedPages [
	^failedPages
]

{ #category : 'views' }
GtPdfiRunRecord >> gtInvocationsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Invocations';
		question: 'Which mutool runs were made, how did each of them exit and what did they print on stderr?';
		priority: 10;
		items: [invocations];
		column: 'What'
			text: [:each | each what]
			width: 80;
		column: 'Exit status'
			text: [:each | each exitStatus printString]
			width: 80;
		column: 'Stderr' text: [:each | ' / ' join: each stderr]
]

{ #category : 'accessing' }
GtPdfiRunRecord >> invocations [
	^invocations
]

{ #category : 'printing' }
GtPdfiRunRecord >> printOn: aStream [
	aStream
		nextPutAll: 'run record (';
		print: invocations size;
		nextPutAll: ' invocations, failed pages ';
		print: failedPages;
		nextPut: $)
]

{ #category : 'initialization' }
GtPdfiRunRecord >> setExecutable: aString invocations: aCollection failedPages: anotherCollection [
	executable := aString.
	invocations := aCollection asArray.
	failedPages := anotherCollection asArray
]
