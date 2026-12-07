"
I compress stream data with a deflater (/FlateDecode); when a stream is written I resolve to the write mode's deflater. Font files, CMaps and image samples always use me.
"
Class {
	#name : 'GtPdfwFlateEncoding',
	#superclass : 'GtPdfwStreamEncoding',
	#instVars : [
		'deflater'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFlateEncoding class >> deflater: aDeflater [
	^self new setDeflater: aDeflater
]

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
	^deflater deflate: aByteArray
]

{ #category : 'initialization' }
GtPdfwFlateEncoding >> initialize [
	super initialize.
	deflater := GtPdfwSmalltalkDeflater new
]

{ #category : 'encoding' }
GtPdfwFlateEncoding >> resolvedFor: aByteArray mode: aWriteMode [
	"Every Flate stream of a document is compressed by the write mode's deflater"
	^aWriteMode flateEncoding
]

{ #category : 'initialization' }
GtPdfwFlateEncoding >> setDeflater: aDeflater [
	deflater := aDeflater
]
