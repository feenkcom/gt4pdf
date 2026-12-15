"
I stand for the soft mask of a raster image whose pixels are all opaque: nothing is written.
"
Class {
	#name : 'GtPdfwNoSoftMask',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwNoSoftMask >> addTo: aDictionary of: anImage on: aPage reservingWith: aFileWriter [
	
]

{ #category : 'accessing' }
GtPdfwNoSoftMask >> alphaAt: anIndex [
	^255
]

{ #category : 'printing' }
GtPdfwNoSoftMask >> printOn: aStream [
	aStream nextPutAll: 'no soft mask: every pixel is opaque'
]
