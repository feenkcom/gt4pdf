"
I am the /DCTDecode image filter. My data are a JPEG file, which the image view shows through ImageReadWriter; for bytes it cannot read, the view explains why instead.
"
Class {
	#name : 'GtPdfiDctFilter',
	#superclass : 'GtPdfiImageFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiDctFilter class >> filterName [
	^'DCTDecode'
]

{ #category : 'views' }
GtPdfiDctFilter >> imageElementOf: aByteArray [
	"DCTDecode data are a JPEG file, which the image can read. For other bytes ImageReadWriter signals UnrecognizedImageFormatError, which is no Error, so that Phlow would not catch it"
	| form |
	form := [ImageReadWriter formFromStream: aByteArray readStream]
				on: Error , UnrecognizedImageFormatError
				do: 
					[:error |
					^GtPdfiViewSupport
						explanationElementOf: 'GT cannot read these bytes as a JPEG: '
								, error messageText asString].
	^form asElement asScrollableElement
]

{ #category : 'views' }
GtPdfiDctFilter >> imageViewOf: aByteArray on: aView [
	^(aView explicit)
		title: 'Image';
		priority: 5;
		stencil: [self imageElementOf: aByteArray]
]
