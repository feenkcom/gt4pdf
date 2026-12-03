"
I am the absent PDF version of a file without a %PDF- header, of a dump whose version is null or unreadable, and of a GtPdfiNoDump. I only print myself.
"
Class {
	#name : 'GtPdfiNoVersion',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoVersion >> printOn: aStream [
	aStream nextPutAll: 'no version'
]
