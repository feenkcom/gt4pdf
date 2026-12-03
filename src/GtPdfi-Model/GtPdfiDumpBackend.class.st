"
I am a backend that reads an existing dump from a dump source with GtPdfiDumpReader instead of running a tool; the file I am given is not used. The examples load their fixtures through me.
"
Class {
	#name : 'GtPdfiDumpBackend',
	#superclass : 'GtPdfiBackend',
	#instVars : [
		'source'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDumpBackend class >> source: aDumpSource [
	^self new setSource: aDumpSource
]

{ #category : 'accessing' }
GtPdfiDumpBackend >> description [
	^'existing dump: ' , source printString
]

{ #category : 'dumping' }
GtPdfiDumpBackend >> dumpOf: aGtPdfiFile [
	^GtPdfiDumpReader read: source
]

{ #category : 'initialization' }
GtPdfiDumpBackend >> setSource: aDumpSource [
	source := aDumpSource
]

{ #category : 'accessing' }
GtPdfiDumpBackend >> source [
	^source
]
