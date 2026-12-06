"
I answer forms as they are, so that the recording canvas draws them as raster images.
"
Class {
	#name : 'GtPdfwSpartaBitmapBuilder',
	#superclass : 'SpartaBitmapBuilder',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'bitmaps' }
GtPdfwSpartaBitmapBuilder >> fromForm: aForm [
	"A Form is a paint already: it is recorded as a raster image"
	^aForm
]

{ #category : 'bitmaps' }
GtPdfwSpartaBitmapBuilder >> fromOpenGLTexture: aTexture [
	canvas fallBack: 'an OpenGL texture'.
	^Form extent: 1 @ 1 depth: 32
]
