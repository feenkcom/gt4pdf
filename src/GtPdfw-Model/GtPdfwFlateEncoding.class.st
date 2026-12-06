"
I compress stream data with ZLibWriteStream (/FlateDecode); font files, CMaps and image samples always use me.
"
Class {
	#name : 'GtPdfwFlateEncoding',
	#superclass : 'GtPdfwStreamEncoding',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'encoding' }
GtPdfwFlateEncoding >> addFilterTo: aDictionary [
	aDictionary at: 'Filter' put: (GtPdfwName named: 'FlateDecode')
]

{ #category : 'accessing' }
GtPdfwFlateEncoding >> description [
	^'FlateDecode'
]

{ #category : 'encoding' }
GtPdfwFlateEncoding >> encode: aByteArray [
	| zlib |
	zlib := ZLibWriteStream on: (ByteArray new: aByteArray size // 2 + 64).
	zlib nextPutAll: aByteArray.
	zlib close.
	^zlib encodedStream contents
]
