"
I resume a deferred page at finish, before its content commands; the execution makes me.
"
Class {
	#name : 'GtPdfwResumeDeferredPageCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'pageIndex'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwResumeDeferredPageCommand class >> pageIndex: anInteger [
	^self new setPageIndex: anInteger
]

{ #category : 'accessing' }
GtPdfwResumeDeferredPageCommand >> description [
	^'resume deferred page ' , pageIndex printString
]

{ #category : 'executing' }
GtPdfwResumeDeferredPageCommand >> executeOn: aTarget [
	aTarget executeResumeDeferredPage: self
]

{ #category : 'accessing' }
GtPdfwResumeDeferredPageCommand >> pageIndex [
	^pageIndex
]

{ #category : 'initialization' }
GtPdfwResumeDeferredPageCommand >> setPageIndex: anInteger [
	pageIndex := anInteger
]
