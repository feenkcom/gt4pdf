"
I run one mutool extraction of a file in a fresh temporary directory. I first run the whole extraction; when it fails I run the document part and then each page on its own, recording the pages that fail. I then write run.json, read the dump and delete the directory, answering a GtPdfiNoDump when the document part fails or the dump is rejected.
"
Class {
	#name : 'GtPdfiMutoolRunner',
	#superclass : 'Object',
	#instVars : [
		'backend',
		'file',
		'directory',
		'invocations',
		'failedPages'
	],
	#category : 'GtPdfi-Mutool',
	#package : 'GtPdfi-Mutool'
}

{ #category : 'instance creation' }
GtPdfiMutoolRunner class >> backend: aMutoolBackend file: aGtPdfiFile [
	^self new setBackend: aMutoolBackend file: aGtPdfiFile
]

{ #category : 'accessing' }
GtPdfiMutoolRunner >> directory [
	^directory
]

{ #category : 'running' }
GtPdfiMutoolRunner >> execute: anArray [
	^backend run: anArray
]

{ #category : 'running' }
GtPdfiMutoolRunner >> extract [
	"§4.4: run all; after a crash run document, then every page on its own"
	(self invoke: 'all') succeeded ifTrue: [^self].
	(self invoke: 'document') succeeded ifFalse: [^self].
	1 to: self manifestPageCount
		do: 
			[:each |
			(self invoke: 'page:' , each printString) succeeded
				ifFalse: [self recordFailedPage: each]]
]

{ #category : 'running' }
GtPdfiMutoolRunner >> failureDescription [
	^'; '
		join: (invocations collect: 
					[:each |
					each what , ' exited with ' , each exitStatus printString
						, (each stderr ifEmpty: ['']
								ifNotEmpty: [:lines | ': ' , (' / ' join: lines)])])
]

{ #category : 'running' }
GtPdfiMutoolRunner >> hasDocument [
	^invocations first succeeded
		or: [invocations size > 1 and: [invocations second succeeded]]
]

{ #category : 'accessing' }
GtPdfiMutoolRunner >> invocations [
	^invocations
]

{ #category : 'running' }
GtPdfiMutoolRunner >> invoke: aWhat [
	| arguments output invocation |
	arguments := Array new: 7.
	arguments
		at: 1 put: 'run';
		at: 2 put: (directory / 'extractor.js') fullName;
		at: 3 put: (directory / 'input.pdf') fullName;
		at: 4 put: directory fullName;
		at: 5 put: backend rasterScale printString;
		at: 6 put: aWhat;
		at: 7 put: backend version.
	output := self execute: arguments.
	invocation := GtPdfiInvocation
				arguments: arguments
				exitStatus: (backend exitStatusOf: output)
				stderr: (backend linesOf: output stderr).
	invocations add: invocation.
	^invocation
]

{ #category : 'running' }
GtPdfiMutoolRunner >> manifestPageCount [
	^
	[((STONJSON fromString: (directory / 'manifest.json') contents)
		at: 'document') at: 'pageCount']
			on: Error
			do: [:error | 0]
]

{ #category : 'running' }
GtPdfiMutoolRunner >> prepare [
	"§4.3.11: mujs cannot create directories"
	(directory / 'streams') ensureCreateDirectory.
	(directory / 'pages') ensureCreateDirectory.
	directory / 'input.pdf'
		binaryWriteStreamDo: [:stream | stream nextPutAll: file bytes].
	directory / 'extractor.js' writeStreamDo: 
			[:stream |
			stream nextPutAll: backend extractorScript withUnixLineEndings]
]

{ #category : 'running' }
GtPdfiMutoolRunner >> read [
	self hasDocument
		ifFalse: 
			[^GtPdfiNoDump failure: 'mutool failed to extract the document: '
						, self failureDescription].
	^[GtPdfiDumpReader read: (GtPdfiDirectoryDumpSource on: directory)]
		on: GtPdfiDumpFormatError
		do: 
			[:error |
			GtPdfiNoDump failure: 'the mutool dump was rejected: ' , error description]
]

{ #category : 'running' }
GtPdfiMutoolRunner >> recordFailedPage: aNumber [
	| baseName |
	failedPages add: aNumber.
	baseName := 'pages/' , (aNumber printPaddedWith: $0 to: 4).
	#('.json' '.png')
		do: [:each | (directory resolveString: baseName , each) ensureDelete]
]

{ #category : 'running' }
GtPdfiMutoolRunner >> run [
	^
	[self prepare.
	self extract.
	self writeRunRecord.
	self read]
			ensure: [directory ensureDeleteAll]
]

{ #category : 'running' }
GtPdfiMutoolRunner >> runRecord [
	^GtPdfiRunRecord
		executable: backend executable fullName
		invocations: invocations
		failedPages: failedPages
]

{ #category : 'initialization' }
GtPdfiMutoolRunner >> setBackend: aMutoolBackend file: aGtPdfiFile [
	backend := aMutoolBackend.
	file := aGtPdfiFile.
	directory := FileLocator temp asFileReference / 'gtpdfi'
				/ UUID new asString.
	invocations := OrderedCollection new.
	failedPages := OrderedCollection new
]

{ #category : 'running' }
GtPdfiMutoolRunner >> writeRunRecord [
	directory / 'run.json' writeStreamDo: 
			[:stream |
			stream nextPutAll: (STONJSON toString: self runRecord asJsonDictionary)]
]
