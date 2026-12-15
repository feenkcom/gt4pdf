"
I am a raster image: RGB samples, rows top to bottom, written compressed, with a soft mask of the alpha samples when a pixel is not fully opaque.
"
Class {
	#name : 'GtPdfwRasterImage',
	#superclass : 'GtPdfwImage',
	#instVars : [
		'samples',
		'softMask'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwRasterImage class >> form: aForm [
	"WRITER.md §W5.4: a 32-bit, non-premultiplied ARGB form; its identity is taken over its bits"
	| form |
	form := aForm asFormOfDepth: 32.
	^self fromForm: form
		identity: (self
				identityOfKind: 'Raster'
				width: form width
				height: form height
				source: form bits asByteArray)
]

{ #category : 'private' }
GtPdfwRasterImage class >> fromForm: aForm identity: anIdentity [
	| count rgb alpha |
	count := aForm width * aForm height.
	rgb := ByteArray new: count * 3.
	alpha := ByteArray new: count.
	1 to: count
		do: 
			[:index |
			| pixel |
			pixel := aForm bits at: index.
			alpha at: index put: ((pixel bitShift: -24) bitAnd: 255).
			rgb
				at: index * 3 - 2 put: ((pixel bitShift: -16) bitAnd: 255);
				at: index * 3 - 1 put: ((pixel bitShift: -8) bitAnd: 255);
				at: index * 3 put: (pixel bitAnd: 255)].
	^self new
		setWidth: aForm width
		height: aForm height
		identity: anIdentity
		samples: rgb
		softMask: (GtPdfwSoftMask orNoneForSamples: alpha)
]

{ #category : 'instance creation' }
GtPdfwRasterImage class >> pngBytes: aByteArray [
	| form |
	form := (PNGReadWriter formFromStream: aByteArray readStream)
				asFormOfDepth: 32.
	^self fromForm: form
		identity: (self
				identityOfKind: 'Raster'
				width: form width
				height: form height
				source: aByteArray)
]

{ #category : 'instance creation' }
GtPdfwRasterImage class >> rgb: aByteArray width: aWidth height: aHeight [
	^self
		rgb: aByteArray
		width: aWidth
		height: aHeight
		identity: (self
				identityOfKind: 'Raster'
				width: aWidth
				height: aHeight
				source: aByteArray)
]

{ #category : 'instance creation' }
GtPdfwRasterImage class >> rgb: aByteArray width: aWidth height: aHeight identity: anIdentity [
	"WRITER.md §W5.4: 3 bytes per pixel, rows top to bottom, opaque"
	aByteArray size = (aWidth * aHeight * 3)
		ifFalse: 
			[GtPdfwWriterError
				signal: 'RGB samples of ' , aWidth printString , 'x' , aHeight printString
						, ' pixels need ' , (aWidth * aHeight * 3) printString
						, ' bytes, not ' , aByteArray size printString].
	^self new
		setWidth: aWidth
		height: aHeight
		identity: anIdentity
		samples: aByteArray asByteArray copy
		softMask: GtPdfwNoSoftMask new
]

{ #category : 'writing' }
GtPdfwRasterImage >> addPendingObjectsAs: aReference on: aPage reservingWith: aFileWriter [
	"WRITER.md §W5.4: the RGB samples, then the soft mask of the alpha samples when a pixel is not fully opaque"
	| dictionary |
	dictionary := self imageDictionaryWithColorSpace: 'DeviceRGB'.
	aPage addPendingObject: (GtPdfwPendingObject
				value: (GtPdfwStream
						dictionary: dictionary
						data: samples
						encoding: GtPdfwFlateEncoding new)
				reference: aReference
				kind: 'Image').
	softMask
		addTo: dictionary
		of: self
		on: aPage
		reservingWith: aFileWriter
]

{ #category : 'converting' }
GtPdfwRasterImage >> asForm [
	| form |
	form := Form extent: width @ height depth: 32.
	1 to: width * height
		do: 
			[:index |
			form bits at: index
				put: ((softMask alphaAt: index) bitShift: 24)
						+ ((samples at: index * 3 - 2) bitShift: 16)
							+ ((samples at: index * 3 - 1) bitShift: 8) + (samples at: index * 3)].
	^form
]

{ #category : 'caching' }
GtPdfwRasterImage >> cacheEntryOfFigure: aFigure [
	^aFigure rasterCacheEntry
]

{ #category : 'accessing' }
GtPdfwRasterImage >> componentCount [
	^3
]

{ #category : 'accessing' }
GtPdfwRasterImage >> filterName [
	^'FlateDecode'
]

{ #category : 'accessing' }
GtPdfwRasterImage >> kindName [
	^'Raster'
]

{ #category : 'accessing' }
GtPdfwRasterImage >> samples [
	^samples
]

{ #category : 'initialization' }
GtPdfwRasterImage >> setWidth: aWidth height: aHeight identity: anIdentity samples: aByteArray softMask: aSoftMask [
	self setWidth: aWidth height: aHeight identity: anIdentity.
	samples := aByteArray.
	softMask := aSoftMask
]

{ #category : 'accessing' }
GtPdfwRasterImage >> softMask [
	^softMask
]

{ #category : 'accessing' }
GtPdfwRasterImage >> sourceSize [
	^samples size
]

{ #category : 'views' }
GtPdfwRasterImage >> summaryItems [
	^super summaryItems , {'Soft mask' -> softMask}
]
