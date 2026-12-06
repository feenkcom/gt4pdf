"
I am the abstract source of the commands an execution runs, taken one at a time.
"
Class {
	#name : 'GtPdfwCommandSource',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'testing' }
GtPdfwCommandSource >> atEnd [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwCommandSource >> description [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwCommandSource >> next [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwCommandSource >> pendingCommands [
	^#()
]

{ #category : 'printing' }
GtPdfwCommandSource >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'accessing' }
GtPdfwCommandSource >> problems [
	"Problems found while the commands are made (WRITER.md §W12); most sources have none"
	^#()
]
