"
I am the abstract conformance of a write mode: what a document adds at finish to claim a standard, and which mode options the standard allows (WRITER.md §W5.11).
"
Class {
	#name : 'GtPdfwConformance',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwConformance >> addEntriesTo: aCatalog information: anInformation fileWriter: aFileWriter [
	self subclassResponsibility
]

{ #category : 'checking' }
GtPdfwConformance >> allowsNestingDepth: anInteger [
	self subclassResponsibility
]

{ #category : 'checking' }
GtPdfwConformance >> checkMode: aWriteMode [
	self subclassResponsibility
]
