"
I am the resolved Flate encoding of a write mode: I compress a stream with the mode's deflater and add /Filter /FlateDecode to its dictionary. GtPdfwWriteMode>>flateEncoding answers me for a GtPdfwFlateRequest.
"
Class {
	#name : 'GtPdfwDeflaterEncoding',
	#superclass : 'GtPdfwResolvedEncoding',
	#instVars : [
		'deflater'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDeflaterEncoding class >> deflater: aDeflater [
	^self new setDeflater: aDeflater
]

{ #category : 'encoding' }
GtPdfwDeflaterEncoding >> addFilterTo: aDictionary [
	aDictionary at: 'Filter' put: (GtPdfwName named: 'FlateDecode')
]

{ #category : 'accessing' }
GtPdfwDeflaterEncoding >> description [
	^'FlateDecode'
]

{ #category : 'encoding' }
GtPdfwDeflaterEncoding >> encode: aByteArray [
	^deflater deflate: aByteArray
]

{ #category : 'initialization' }
GtPdfwDeflaterEncoding >> setDeflater: aDeflater [
	deflater := aDeflater
]
