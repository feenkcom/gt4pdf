"
I am an abstract image filter (/DCTDecode, /CCITTFaxDecode, /JPXDecode, /JBIG2Decode). A reader needs no image samples to read a document, so I do not decode: the data reaching me stay encoded as GtPdfiEncodedImageData, and I provide its image view.
"
Class {
	#name : 'GtPdfiImageFilter',
	#superclass : 'GtPdfiNamedFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiImageFilter >> decode: aByteArray name: aString [
	"A reader needs no image samples to read the document: the data of an image filter stay encoded"
	^next keepEncodedImage: aByteArray codec: self name: aString
]

{ #category : 'testing' }
GtPdfiImageFilter >> endsInImageFilter [
	"A filter after an image filter is not supported (keepEncodedImage:codec:name:)"
	^next isEndOfChain
]

{ #category : 'views' }
GtPdfiImageFilter >> imageViewOf: aByteArray on: aView [
	^GtPdfiViewSupport
		explanation: 'GT has no decoder for ' , self printString
				, ': the image data stay encoded, and only the backend renders them.'
		on: aView
		title: 'Image'
		priority: 5
]
