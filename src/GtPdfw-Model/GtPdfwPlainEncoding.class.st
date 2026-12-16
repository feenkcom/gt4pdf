"
I leave stream data as it is, without a filter.
"
Class {
	#name : 'GtPdfwPlainEncoding',
	#superclass : 'GtPdfwResolvedEncoding',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'encoding' }
GtPdfwPlainEncoding >> addFilterTo: aDictionary [
	
]

{ #category : 'accessing' }
GtPdfwPlainEncoding >> description [
	^'uncompressed'
]

{ #category : 'encoding' }
GtPdfwPlainEncoding >> encode: aByteArray [
	^aByteArray
]
