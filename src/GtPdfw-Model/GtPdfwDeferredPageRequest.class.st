"
I am a deferred page waiting for the end of the source: I answer the commands that write it.
"
Class {
	#name : 'GtPdfwDeferredPageRequest',
	#superclass : 'Object',
	#instVars : [
		'command',
		'number',
		'pageIndex'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDeferredPageRequest class >> command: aDeferredPagesCommand number: aNumber pageIndex: anIndex [
	"aNumber is the page's place within aDeferredPagesCommand, anIndex its place in the document"
	^self new
		setCommand: aDeferredPagesCommand
		number: aNumber
		pageIndex: anIndex
]

{ #category : 'accessing' }
GtPdfwDeferredPageRequest >> commandsIn: aDeferredContext [
	"WRITER.md §W5.10: resume the page, its content commands, and an end page"
	^{GtPdfwResumeDeferredPageCommand pageIndex: pageIndex}
		, (command content commandsForPage: number context: aDeferredContext)
				asArray
			, {GtPdfwEndPageCommand new}
]

{ #category : 'printing' }
GtPdfwDeferredPageRequest >> printOn: aStream [
	aStream
		nextPutAll: 'deferred page ';
		print: number;
		nextPutAll: ' of ';
		nextPutAll: command description;
		nextPutAll: ', page ';
		print: pageIndex
]

{ #category : 'initialization' }
GtPdfwDeferredPageRequest >> setCommand: aDeferredPagesCommand number: aNumber pageIndex: anIndex [
	command := aDeferredPagesCommand.
	number := aNumber.
	pageIndex := anIndex
]
