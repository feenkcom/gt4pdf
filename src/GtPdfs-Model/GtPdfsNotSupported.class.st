"
I am a feature the code does not handle.
"
Class {
	#name : 'GtPdfsNotSupported',
	#superclass : 'GtPdfsSupportStatus',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsNotSupported class >> label [
	^'not supported'
]

{ #category : 'accessing' }
GtPdfsNotSupported >> color [
	^Color gray darker
]
