"
I pass JPEG data through unchanged, with /Filter /DCTDecode.
"
Class {
	#name : 'GtPdfwDctEncoding',
	#superclass : 'GtPdfwResolvedEncoding',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'encoding' }
GtPdfwDctEncoding >> addFilterTo: aDictionary [
	aDictionary at: 'Filter' put: (GtPdfwName named: 'DCTDecode')
]

{ #category : 'accessing' }
GtPdfwDctEncoding >> description [
	^'DCTDecode (JPEG data passed through)'
]

{ #category : 'encoding' }
GtPdfwDctEncoding >> encode: aByteArray [
	^aByteArray
]
