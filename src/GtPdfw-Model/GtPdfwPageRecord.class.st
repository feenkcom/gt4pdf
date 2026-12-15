"
I am the record of a page of an execution: its decoded content and one command record per command from its begin page to its end page.
"
Class {
	#name : 'GtPdfwPageRecord',
	#superclass : 'GtPdfwContentRecord',
	#instVars : [
		'pageIndex',
		'pageReference',
		'pageSize'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPageRecord class >> pageIndex: anInteger pageReference: aReference pageSize: aPageSize [
	^self new
		setPageIndex: anInteger
		pageReference: aReference
		pageSize: aPageSize
]

{ #category : 'current page' }
GtPdfwPageRecord >> pageExecutionClosingGroups: anInteger [
	"WRITER.md §W10.2: a begin page, the recorded content commands so far, one end group per open group, an end page"
	| commands |
	commands := OrderedCollection new.
	commands add: (GtPdfwBeginPageCommand pageSize: pageSize).
	commands addAll: (self commands select: [:each | each isContent]).
	anInteger timesRepeat: [commands add: GtPdfwEndGroupCommand new].
	commands add: GtPdfwEndPageCommand new.
	^GtPdfwExecution
		recordedRunOf: (GtPdfwListCommandSource commands: commands asArray)
]

{ #category : 'accessing' }
GtPdfwPageRecord >> pageIndex [
	^pageIndex
]

{ #category : 'accessing' }
GtPdfwPageRecord >> pageReference [
	^pageReference
]

{ #category : 'accessing' }
GtPdfwPageRecord >> pageSize [
	^pageSize
]

{ #category : 'previewing' }
GtPdfwPageRecord >> previewTarget [
	^GtPdfwPreviewTarget page: pageSize
]

{ #category : 'printing' }
GtPdfwPageRecord >> printOn: aStream [
	aStream
		nextPutAll: 'record of page ';
		print: pageIndex;
		nextPutAll: ', ';
		print: commandRecords size;
		nextPutAll: ' commands'
]

{ #category : 'initialization' }
GtPdfwPageRecord >> setPageIndex: anInteger pageReference: aReference pageSize: aPageSize [
	pageIndex := anInteger.
	pageReference := aReference.
	pageSize := aPageSize
]
