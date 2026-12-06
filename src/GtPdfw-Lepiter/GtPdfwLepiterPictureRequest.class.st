"
I request the figure of a picture file.
"
Class {
	#name : 'GtPdfwLepiterPictureRequest',
	#superclass : 'GtPdfwLepiterFigureRequest',
	#instVars : [
		'file',
		'caption'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterPictureRequest class >> build: aLepiterBuild file: aFileReference caption: aString [
	^(self new)
		setBuild: aLepiterBuild snippet: aLepiterBuild snippet;
		setFile: aFileReference caption: aString;
		yourself
]

{ #category : 'building' }
GtPdfwLepiterPictureRequest >> captionedFigures [
	"WRITER.md §W11.7: PNG and JPEG files become images of their pixel size × 0.75 points"
	| image |
	file exists
		ifFalse: [^{(GtPdfwFigurePlaceholder reason: 'file not found') -> caption}].
	image := self imageIfUnsupported: 
					[^
					{(GtPdfwFigurePlaceholder reason: 'unsupported image format'
						problems: 
							{GtPdfwUnsupportedImageFormat subject: file basename
								originSummary: build currentSummary})
							-> caption}].
	^
	{(GtPdfwFigure
		picture: image
		naturalSize: image naturalSize
		problems: #()) -> caption}
]

{ #category : 'caching' }
GtPdfwLepiterPictureRequest >> code [
	^file fullName
]

{ #category : 'caching' }
GtPdfwLepiterPictureRequest >> figureCacheIn: aLepiterExport [
	"Pictures are read from their files every time"
	^GtPdfwNoFigureCache new
]

{ #category : 'building' }
GtPdfwLepiterPictureRequest >> imageIfUnsupported: aBlock [
	"The file extension names the format"
	| extension |
	extension := file extension asLowercase.
	extension = 'png'
		ifTrue: [^GtPdfwRasterImage pngBytes: file binaryContents].
	(#('jpg' 'jpeg') includes: extension)
		ifTrue: [^GtPdfwJpegImage bytes: file binaryContents].
	^aBlock value
]

{ #category : 'accessing' }
GtPdfwLepiterPictureRequest >> kindName [
	^'picture'
]

{ #category : 'initialization' }
GtPdfwLepiterPictureRequest >> setFile: aFileReference caption: aString [
	file := aFileReference.
	caption := aString
]

{ #category : 'caching' }
GtPdfwLepiterPictureRequest >> settings [
	^caption
]
