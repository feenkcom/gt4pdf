"
I collect written bytes in memory and answer them as a ByteArray.
"
Class {
	#name : 'GtPdfwMemorySink',
	#superclass : 'GtPdfwByteSink',
	#instVars : [
		'stream'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwMemorySink class >> mode: aWriteMode [
	^self basicNew setMode: aWriteMode
]

{ #category : 'instance creation' }
GtPdfwMemorySink class >> new [
	^self mode: GtPdfwReadableMode new
]

{ #category : 'writing' }
GtPdfwMemorySink >> abandon [
	
]

{ #category : 'accessing' }
GtPdfwMemorySink >> contents [
	^stream contents
]

{ #category : 'writing' }
GtPdfwMemorySink >> finish [
	
]

{ #category : 'writing' }
GtPdfwMemorySink >> nextPut: aByte [
	stream nextPut: aByte
]

{ #category : 'writing' }
GtPdfwMemorySink >> nextPutAll: aByteArray [
	stream nextPutAll: aByteArray
]

{ #category : 'accessing' }
GtPdfwMemorySink >> position [
	^stream position
]

{ #category : 'printing' }
GtPdfwMemorySink >> printOn: aStream [
	aStream
		nextPutAll: 'memory sink, ';
		print: self position;
		nextPutAll: ' bytes'
]

{ #category : 'initialization' }
GtPdfwMemorySink >> setMode: aWriteMode [
	mode := aWriteMode.
	stream := WriteStream on: (ByteArray new: 256)
]
