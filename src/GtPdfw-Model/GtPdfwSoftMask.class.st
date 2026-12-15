"
I am the alpha samples of a raster image, written as its /SMask image.
"
Class {
	#name : 'GtPdfwSoftMask',
	#superclass : 'Object',
	#instVars : [
		'samples'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwSoftMask class >> orNoneForSamples: aByteArray [
	"WRITER.md §W5.4: an image has a soft mask only when a pixel is not fully opaque"
	^(aByteArray allSatisfy: [:each | each = 255])
		ifTrue: [GtPdfwNoSoftMask new]
		ifFalse: [self samples: aByteArray]
]

{ #category : 'instance creation' }
GtPdfwSoftMask class >> samples: aByteArray [
	^self new setSamples: aByteArray
]

{ #category : 'writing' }
GtPdfwSoftMask >> addTo: aDictionary of: anImage on: aPage reservingWith: aFileWriter [
	"WRITER.md §W4.5 items 3–4: the soft mask is reserved after its image and written right after it"
	| reference |
	reference := aFileWriter reserve.
	aDictionary at: 'SMask' put: reference.
	aPage addPendingObject: (GtPdfwPendingObject
				value: (GtPdfwStream
						dictionary: (anImage imageDictionaryWithColorSpace: 'DeviceGray')
						data: samples
						encoding: GtPdfwFlateEncoding new)
				reference: reference
				kind: 'SoftMask')
]

{ #category : 'accessing' }
GtPdfwSoftMask >> alphaAt: anIndex [
	^samples at: anIndex
]

{ #category : 'printing' }
GtPdfwSoftMask >> printOn: aStream [
	aStream
		nextPutAll: 'soft mask of ';
		print: samples size;
		nextPutAll: ' alpha samples'
]

{ #category : 'accessing' }
GtPdfwSoftMask >> samples [
	^samples
]

{ #category : 'initialization' }
GtPdfwSoftMask >> setSamples: aByteArray [
	samples := aByteArray
]
