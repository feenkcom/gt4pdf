"
I am the absent record of the backend runs of a dump, for a dump without run file or a document without dump. I have no invocations, failed pages or stderr lines.
"
Class {
	#name : 'GtPdfiNoRunRecord',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoRunRecord >> distinctStderrLines [
	^#()
]

{ #category : 'accessing' }
GtPdfiNoRunRecord >> failedPages [
	^#()
]

{ #category : 'accessing' }
GtPdfiNoRunRecord >> invocations [
	^#()
]

{ #category : 'printing' }
GtPdfiNoRunRecord >> printOn: aStream [
	aStream nextPutAll: 'no run record'
]
