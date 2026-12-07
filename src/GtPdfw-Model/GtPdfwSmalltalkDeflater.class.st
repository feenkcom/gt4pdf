"
I compress with ZLibWriteStream at its default level (WRITER.md §W4.4). I am the default deflater of every write mode.
"
Class {
	#name : 'GtPdfwSmalltalkDeflater',
	#superclass : 'GtPdfwDeflater',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'encoding' }
GtPdfwSmalltalkDeflater >> deflate: aByteArray [
	"WRITER.md §W4.4: the bytes ZLibWriteStream writes for the whole data at its default level"
	| zlib |
	zlib := ZLibWriteStream on: (ByteArray new: aByteArray size // 2 + 64).
	zlib nextPutAll: aByteArray.
	zlib close.
	^zlib encodedStream contents
]

{ #category : 'printing' }
GtPdfwSmalltalkDeflater >> printOn: aStream [
	aStream nextPutAll: 'ZLibWriteStream'
]
