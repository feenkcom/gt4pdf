"
I am the absent backend. I answer a GtPdfiNoDump for every file, so a document is built from its scan only.
"
Class {
	#name : 'GtPdfiNoBackend',
	#superclass : 'GtPdfiBackend',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoBackend >> description [
	^'no backend (scan only)'
]

{ #category : 'dumping' }
GtPdfiNoBackend >> dumpOf: aGtPdfiFile [
	^GtPdfiNoDump new
]
