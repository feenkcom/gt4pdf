"
I am a surface paint of the recording canvas that keeps its image, so that a Skia image on a rectangle becomes a raster image.
"
Class {
	#name : 'GtPdfwSpartaSurfacePaint',
	#superclass : 'SpartaUnimplementedSurfacePaint',
	#instVars : [
		'surface'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'accessing' }
GtPdfwSpartaSurfacePaint >> source: aSurface [
	surface := aSurface
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaFillCircle: aCircle with: aFillPainter [
	aFillPainter fillCircle: aCircle withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaFillPath: aPath with: aFillPainter [
	aFillPainter fillPath: aPath withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaFillRectangle: aRectangle with: aFillPainter [
	aFillPainter fillRectangle: aRectangle withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaFillRoundedRectangle: aRectangle with: aFillPainter [
	aFillPainter fillRoundedRectangle: aRectangle withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaStrokeCircle: aCircle with: aStrokePainter [
	aStrokePainter strokeCircle: aCircle withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaStrokeLine: aLine with: aStrokePainter [
	aStrokePainter strokeLine: aLine withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaStrokePath: aPath with: aStrokePainter [
	aStrokePainter strokePath: aPath withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaStrokeRectangle: aRectangle with: aStrokePainter [
	aStrokePainter strokeRectangle: aRectangle withSurface: self
]

{ #category : 'dispatching' }
GtPdfwSpartaSurfacePaint >> spartaStrokeRoundedRectangle: aRectangle with: aStrokePainter [
	aStrokePainter strokeRoundedRectangle: aRectangle withSurface: self
]

{ #category : 'accessing' }
GtPdfwSpartaSurfacePaint >> surface [
	^surface
]
