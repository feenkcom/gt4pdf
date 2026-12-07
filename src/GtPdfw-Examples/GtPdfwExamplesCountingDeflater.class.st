"
I am a deflater of the examples: I note the size of every input I compress and compress it like the default deflater, to show which streams a write mode deflates.
"
Class {
	#name : 'GtPdfwExamplesCountingDeflater',
	#superclass : 'GtPdfwDeflater',
	#instVars : [
		'inputSizes'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'encoding' }
GtPdfwExamplesCountingDeflater >> deflate: aByteArray [
	inputSizes add: aByteArray size.
	^GtPdfwSmalltalkDeflater new deflate: aByteArray
]

{ #category : 'initialization' }
GtPdfwExamplesCountingDeflater >> initialize [
	super initialize.
	inputSizes := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwExamplesCountingDeflater >> inputSizes [
	^inputSizes asArray
]
