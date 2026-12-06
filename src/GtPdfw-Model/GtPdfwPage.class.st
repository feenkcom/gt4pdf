"
I am the page being written: its size, index, the references of its page object and content stream, and its content bytes so far.
"
Class {
	#name : 'GtPdfwPage',
	#superclass : 'Object',
	#instVars : [
		'size',
		'index',
		'reference',
		'contentReference',
		'content',
		'resourceNames',
		'pendingObjects',
		'links'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPage class >> size: aPageSize index: anInteger reference: aReference contentReference: aContentReference [
	^self new
		setSize: aPageSize
		index: anInteger
		reference: aReference
		contentReference: aContentReference
]

{ #category : 'writing' }
GtPdfwPage >> addLink: aLinkAnnotation [
	links add: aLinkAnnotation
]

{ #category : 'writing' }
GtPdfwPage >> addPendingObject: aPendingObject [
	pendingObjects add: aPendingObject
]

{ #category : 'writing' }
GtPdfwPage >> appendContent: aByteArray [
	content nextPutAll: aByteArray
]

{ #category : 'accessing' }
GtPdfwPage >> contentBytes [
	^content contents
]

{ #category : 'accessing' }
GtPdfwPage >> contentReference [
	^contentReference
]

{ #category : 'accessing' }
GtPdfwPage >> contentSize [
	^content position
]

{ #category : 'writing' }
GtPdfwPage >> contentStream [
	^GtPdfwStream
		dictionary: GtPdfwDictionary new
		data: content contents
		encoding: GtPdfwContentEncoding new
]

{ #category : 'checking' }
GtPdfwPage >> ensureNoOpenPage [
	GtPdfwWriterError signal: 'Page ' , index printString , ' is still open'
]

{ #category : 'accessing' }
GtPdfwPage >> index [
	^index
]

{ #category : 'accessing' }
GtPdfwPage >> links [
	^links asArray
]

{ #category : 'writing' }
GtPdfwPage >> pageDictionaryWithParent: aReference annotations: anArray [
	| dictionary |
	dictionary := (GtPdfwDictionary new)
				at: 'Type' put: (GtPdfwName named: 'Page');
				at: 'Parent' put: aReference;
				at: 'MediaBox' put: size mediaBox;
				at: 'Resources' put: resourceNames dictionary;
				at: 'Contents' put: contentReference;
				yourself.
	anArray isEmpty
		ifFalse: [dictionary at: 'Annots' put: (GtPdfwArray withAll: anArray)].
	^dictionary
]

{ #category : 'accessing' }
GtPdfwPage >> pageSize [
	^size
]

{ #category : 'accessing' }
GtPdfwPage >> pendingObjects [
	^pendingObjects asArray
]

{ #category : 'printing' }
GtPdfwPage >> printOn: aStream [
	aStream
		nextPutAll: 'page ';
		print: index;
		nextPutAll: ' (';
		print: size;
		nextPutAll: ')'
]

{ #category : 'accessing' }
GtPdfwPage >> reference [
	^reference
]

{ #category : 'accessing' }
GtPdfwPage >> resourceNames [
	^resourceNames
]

{ #category : 'initialization' }
GtPdfwPage >> setSize: aPageSize index: anInteger reference: aReference contentReference: aContentReference [
	size := aPageSize.
	index := anInteger.
	reference := aReference.
	contentReference := aContentReference.
	content := WriteStream on: (ByteArray new: 1024).
	resourceNames := GtPdfwResourceNames new.
	pendingObjects := OrderedCollection new.
	links := OrderedCollection new
]

{ #category : 'writing' }
GtPdfwPage >> writeWith: aDocumentWriter [
	aDocumentWriter writePage: self
]
