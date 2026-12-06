"
I am the abstract content of deferred pages: an immutable value asked for the commands of each page at finish, when the destinations and labels of the later pages are known.
"
Class {
	#name : 'GtPdfwDeferredContent',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwDeferredContent >> commandsForPage: anInteger context: aDeferredContext [
	"WRITER.md §W5.10: the content commands of deferred page anInteger, asked at finish"
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwDeferredContent >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwDeferredContent >> printOn: aStream [
	aStream nextPutAll: self description
]
