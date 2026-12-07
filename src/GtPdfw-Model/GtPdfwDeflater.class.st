"
I am the abstract compressor of Flate streams: I answer the zlib bytes of data. A write mode holds one and compresses every Flate stream of a document with it.
"
Class {
	#name : 'GtPdfwDeflater',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'encoding' }
GtPdfwDeflater >> deflate: aByteArray [
	"Answer the zlib bytes of aByteArray"
	self subclassResponsibility
]
