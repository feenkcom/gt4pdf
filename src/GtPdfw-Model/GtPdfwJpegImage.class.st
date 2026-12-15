"
I am a JPEG image whose bytes are passed through with /DCTDecode; my size and colour space come from the first SOF0-SOF2 marker.
"
Class {
	#name : 'GtPdfwJpegImage',
	#superclass : 'GtPdfwImage',
	#instVars : [
		'bytes',
		'componentCount'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwJpegImage class >> bytes: aByteArray [
	"WRITER.md §W5.4: JPEG data is passed through as it is"
	| frame |
	frame := self frameOf: aByteArray asByteArray.
	^self new
		setWidth: frame first
		height: frame second
		identity: (self
				identityOfKind: 'Jpeg'
				width: frame first
				height: frame second
				source: aByteArray asByteArray)
		bytes: aByteArray asByteArray copy
		componentCount: frame third
]

{ #category : 'private' }
GtPdfwJpegImage class >> frameAt: anOffset in: aByteArray [
	"JPEG SOFn segment: length, precision, height, width, component count"
	| components |
	anOffset + 9 <= aByteArray size
		ifFalse: 
			[GtPdfwUnsupportedImageError
				signal: 'Not a JPEG: the frame header is cut off'].
	components := aByteArray at: anOffset + 9.
	(#(1 3) includes: components)
		ifFalse: 
			[GtPdfwUnsupportedImageError
				signal: 'A JPEG with ' , components printString
						, ' components is not supported (only 1 or 3)'].
	^
	{aByteArray unsignedShortAt: anOffset + 7 bigEndian: true.
	aByteArray unsignedShortAt: anOffset + 5 bigEndian: true.
	components}
]

{ #category : 'private' }
GtPdfwJpegImage class >> frameOf: aByteArray [
	"WRITER.md §W5.4: width, height and component count from the first SOF0–SOF2 marker; fill bytes (16rFF) before a marker and markers without a length are skipped, and the scan comes after the frame header"
	| offset |
	(aByteArray size >= 2
		and: [(aByteArray at: 1) = 16rFF and: [(aByteArray at: 2) = 16rD8]])
			ifFalse: 
				[GtPdfwUnsupportedImageError signal: 'Not a JPEG: no start-of-image marker'].
	offset := 3.
	[offset + 3 <= aByteArray size] whileTrue: 
			[| marker |
			(aByteArray at: offset) = 16rFF
				ifFalse: 
					[GtPdfwUnsupportedImageError
						signal: 'Not a JPEG: no marker at byte ' , (offset - 1) printString].
			marker := aByteArray at: offset + 1.
			(marker between: 16rC0 and: 16rC2)
				ifTrue: [^self frameAt: offset in: aByteArray].
			marker = 16rDA
				ifTrue: 
					[^GtPdfwUnsupportedImageError
						signal: 'Not a supported JPEG: no SOF0–SOF2 marker before the scan'].
			offset := marker = 16rFF
						ifTrue: [offset + 1]
						ifFalse: 
							[(marker = 16rD8
								or: [marker = 16r01 or: [marker between: 16rD0 and: 16rD7]])
									ifTrue: [offset + 2]
									ifFalse: 
										[offset + 2 + (aByteArray unsignedShortAt: offset + 2 bigEndian: true)]]].
	^GtPdfwUnsupportedImageError
		signal: 'Not a supported JPEG: no SOF0–SOF2 marker'
]

{ #category : 'writing' }
GtPdfwJpegImage >> addPendingObjectsAs: aReference on: aPage reservingWith: aFileWriter [
	aPage addPendingObject: (GtPdfwPendingObject
				value: (GtPdfwStream
						dictionary: (self imageDictionaryWithColorSpace: self colorSpaceName)
						data: bytes
						encoding: GtPdfwDctEncoding new)
				reference: aReference
				kind: 'Image')
]

{ #category : 'converting' }
GtPdfwJpegImage >> asForm [
	"A JPEG the image cannot decode is shown as a gray box of its size"
	^[ImageReadWriter formFromStream: bytes readStream] on: Error
		do: 
			[:anError |
			(Form extent: width @ height depth: 32)
				fillColor: Color gray;
				yourself]
]

{ #category : 'accessing' }
GtPdfwJpegImage >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfwJpegImage >> colorSpaceName [
	"WRITER.md §W5.4: 1 component is /DeviceGray, 3 are /DeviceRGB"
	^componentCount = 1 ifTrue: ['DeviceGray'] ifFalse: ['DeviceRGB']
]

{ #category : 'accessing' }
GtPdfwJpegImage >> componentCount [
	^componentCount
]

{ #category : 'accessing' }
GtPdfwJpegImage >> filterName [
	^'DCTDecode'
]

{ #category : 'accessing' }
GtPdfwJpegImage >> kindName [
	^'Jpeg'
]

{ #category : 'initialization' }
GtPdfwJpegImage >> setWidth: aWidth height: aHeight identity: anIdentity bytes: aByteArray componentCount: anInteger [
	self setWidth: aWidth height: aHeight identity: anIdentity.
	bytes := aByteArray.
	componentCount := anInteger
]

{ #category : 'accessing' }
GtPdfwJpegImage >> sourceSize [
	^bytes size
]
