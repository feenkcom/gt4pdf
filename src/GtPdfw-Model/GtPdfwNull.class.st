"
I am the PDF null object.
"
Class {
	#name : 'GtPdfwNull',
	#superclass : 'GtPdfwValue',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwNull class >> value [
	^self new
]

{ #category : 'writing' }
GtPdfwNull >> writeOn: aByteSink [
	aByteSink nextPutAscii: 'null'
]
