"
I am the stream decoder used when the trailer has /Encrypt. I decode cross-reference streams (/Type /XRef), which are never encrypted, and answer a GtPdfiUndecodedStream for every other stream because the document is encrypted.
"
Class {
	#name : 'GtPdfiEncryptedStreamDecoder',
	#superclass : 'GtPdfiStreamDecoder',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiEncryptedStreamDecoder >> decode: aByteArray dictionary: aDictionary name: aString [
	"PDF 32000-1 §7.6.1: cross-reference streams are never encrypted"
	((aDictionary at: 'Type') isName: 'XRef')
		ifTrue: [^super decode: aByteArray dictionary: aDictionary name: aString].
	^GtPdfiUndecodedStream reason: 'the document is encrypted'
]
