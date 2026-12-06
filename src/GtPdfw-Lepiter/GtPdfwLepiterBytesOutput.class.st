"
I am a PDF written into memory.
"
Class {
	#name : 'GtPdfwLepiterBytesOutput',
	#superclass : 'GtPdfwLepiterOutput',
	#instVars : [
		'bytes'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterBytesOutput class >> bytes: aByteArray [
	^self new setBytes: aByteArray
]

{ #category : 'accessing' }
GtPdfwLepiterBytesOutput >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfwLepiterBytesOutput >> description [
	^bytes size printString , ' bytes in memory'
]

{ #category : 'initialization' }
GtPdfwLepiterBytesOutput >> setBytes: aByteArray [
	bytes := aByteArray
]

{ #category : 'accessing' }
GtPdfwLepiterBytesOutput >> size [
	^bytes size
]
