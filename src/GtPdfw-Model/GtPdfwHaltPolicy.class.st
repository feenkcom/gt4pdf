"
I decide whether an execution halts before its next command (WRITER.md §W10.5); my subclasses are the halt policies.
"
Class {
	#name : 'GtPdfwHaltPolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwHaltPolicy >> description [
	self subclassResponsibility
]

{ #category : 'testing' }
GtPdfwHaltPolicy >> haltsBefore: anExecution [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwHaltPolicy >> printOn: aStream [
	aStream nextPutAll: self description
]
