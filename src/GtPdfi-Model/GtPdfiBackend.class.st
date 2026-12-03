"
I am the abstract backend that produces the dump of a GtPdfiFile, the layer GtPdfiDocument builds next to its own scan. GtPdfiMutoolBackend runs mutool, GtPdfiDumpBackend reads an existing dump and GtPdfiNoBackend produces no dump; each subclass provides #dumpOf: and #description.
"
Class {
	#name : 'GtPdfiBackend',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiBackend >> description [
	^self subclassResponsibility
]

{ #category : 'dumping' }
GtPdfiBackend >> dumpOf: aGtPdfiFile [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiBackend >> printOn: aStream [
	aStream nextPutAll: self description
]
