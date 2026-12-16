"
I am the end of a filter chain: I answer the bytes I receive as a GtPdfiDecodedStream, or, after an image filter, as GtPdfiEncodedImageData.
"
Class {
	#name : 'GtPdfiNoFilter',
	#superclass : 'GtPdfiStreamFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiNoFilter >> decode: aByteArray name: aString [
	^GtPdfiDecodedStream bytes: aByteArray name: aString
]

{ #category : 'testing' }
GtPdfiNoFilter >> isEndOfChain [
	^true
]

{ #category : 'decoding' }
GtPdfiNoFilter >> keepEncodedImage: aByteArray codec: anImageFilter name: aString [
	^GtPdfiEncodedImageData bytes: aByteArray codec: anImageFilter name: aString
]

{ #category : 'printing' }
GtPdfiNoFilter >> printOn: aStream [
	aStream nextPutAll: 'no filter'
]
