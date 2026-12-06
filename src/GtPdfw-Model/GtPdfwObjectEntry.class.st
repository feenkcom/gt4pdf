"
I am the abstract entry of the file writer for one object number.
"
Class {
	#name : 'GtPdfwObjectEntry',
	#superclass : 'Object',
	#instVars : [
		'number'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwObjectEntry class >> number: anInteger [
	^self new setNumber: anInteger
]

{ #category : 'checking' }
GtPdfwObjectEntry >> ensureNotWritten [
	self subclassResponsibility
]

{ #category : 'checking' }
GtPdfwObjectEntry >> ensureWritten [
	self subclassResponsibility
]

{ #category : 'testing' }
GtPdfwObjectEntry >> isWritten [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwObjectEntry >> kindText [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwObjectEntry >> md5Text [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwObjectEntry >> number [
	^number
]

{ #category : 'printing' }
GtPdfwObjectEntry >> offsetText [
	self subclassResponsibility
]

{ #category : 'initialization' }
GtPdfwObjectEntry >> setNumber: anInteger [
	number := anInteger
]

{ #category : 'printing' }
GtPdfwObjectEntry >> sizeTextIn: aFileWriter [
	self subclassResponsibility
]
