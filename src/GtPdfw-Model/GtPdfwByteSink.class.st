"
I am the abstract destination of written bytes. I count my position and know the write mode in which values are written onto me.
"
Class {
	#name : 'GtPdfwByteSink',
	#superclass : 'Object',
	#instVars : [
		'mode'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwByteSink >> abandon [
	"The document will not be finished: release what the sink holds"
	self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwByteSink >> abandonIfCurtailed: aBlock [
	"WRITER.md §W4.3: writing stopped before its end (an error, an abandoned debugger) leaves no unfinished file"
	^aBlock ifCurtailed: [self abandon]
]

{ #category : 'accessing' }
GtPdfwByteSink >> contents [
	^self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwByteSink >> finish [
	self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwByteSink >> lf [
	self nextPut: 10
]

{ #category : 'accessing' }
GtPdfwByteSink >> mode [
	^mode
]

{ #category : 'writing' }
GtPdfwByteSink >> nextPut: aByte [
	self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwByteSink >> nextPutAll: aByteArray [
	self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwByteSink >> nextPutAscii: aString [
	self nextPutAll: aString asByteArray
]

{ #category : 'writing' }
GtPdfwByteSink >> nextPutHex: aByte [
	self nextPutAscii: (GtPdfwValue hexOf: aByte digits: 2)
]

{ #category : 'accessing' }
GtPdfwByteSink >> position [
	self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwByteSink >> space [
	self nextPut: 32
]
