"
I add pages whose content is known only at finish; their page objects are written at once.
"
Class {
	#name : 'GtPdfwDeferredPagesCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'count',
		'pageSize',
		'content'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDeferredPagesCommand class >> count: anInteger size: aPageSize content: aDeferredContent [
	^self new setCount: anInteger pageSize: aPageSize content: aDeferredContent
]

{ #category : 'accessing' }
GtPdfwDeferredPagesCommand >> content [
	^content
]

{ #category : 'accessing' }
GtPdfwDeferredPagesCommand >> count [
	^count
]

{ #category : 'accessing' }
GtPdfwDeferredPagesCommand >> description [
	^'deferred pages ' , count printString
]

{ #category : 'executing' }
GtPdfwDeferredPagesCommand >> executeOn: aTarget [
	aTarget executeDeferredPages: self
]

{ #category : 'accessing' }
GtPdfwDeferredPagesCommand >> pageSize [
	^pageSize
]

{ #category : 'initialization' }
GtPdfwDeferredPagesCommand >> setCount: anInteger pageSize: aPageSize content: aDeferredContent [
	count := anInteger.
	pageSize := aPageSize.
	content := aDeferredContent
]

{ #category : 'executing' }
GtPdfwDeferredPagesCommand >> stepIn: anExecution [
	anExecution executeNotingDeferredPages: self
]
