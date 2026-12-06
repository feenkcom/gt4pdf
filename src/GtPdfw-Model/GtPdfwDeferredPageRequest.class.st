"
I am a deferred page waiting for the end of the source: I answer the commands that write it.
"
Class {
	#name : 'GtPdfwDeferredPageRequest',
	#superclass : 'Object',
	#instVars : [
		'command',
		'pageIndex'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDeferredPageRequest class >> command: aDeferredPagesCommand pageIndex: anInteger [
	^self new setCommand: aDeferredPagesCommand pageIndex: anInteger
]

{ #category : 'accessing' }
GtPdfwDeferredPageRequest >> commandsIn: aDeferredContext [
	"WRITER.md §W5.10: resume the page, its content commands, and an end page"
	^{GtPdfwResumeDeferredPageCommand pageIndex: pageIndex}
		, (command content commandsForPage: pageIndex context: aDeferredContext)
				asArray
			, {GtPdfwEndPageCommand new}
]

{ #category : 'printing' }
GtPdfwDeferredPageRequest >> printOn: aStream [
	aStream
		nextPutAll: 'deferred page ';
		print: pageIndex;
		nextPutAll: ' of ';
		nextPutAll: command description
]

{ #category : 'initialization' }
GtPdfwDeferredPageRequest >> setCommand: aDeferredPagesCommand pageIndex: anInteger [
	command := aDeferredPagesCommand.
	pageIndex := anInteger
]
