"
I am the request for Flate compression of a stream (/FlateDecode); font files, CMaps and image samples always use me. I cannot encode: when a stream is written, the write mode resolves me into a GtPdfwDeflaterEncoding with its deflater, so every Flate stream of a document is compressed the same way.
"
Class {
	#name : 'GtPdfwFlateRequest',
	#superclass : 'GtPdfwStreamEncoding',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwFlateRequest >> description [
	^'Flate requested: compressed by the deflater of the write mode'
]

{ #category : 'encoding' }
GtPdfwFlateRequest >> resolvedFor: aByteArray mode: aWriteMode [
	"Every Flate stream of a document is compressed by the write mode's deflater (GtPdfwDeflaterEncoding)"
	^aWriteMode flateEncoding
]
