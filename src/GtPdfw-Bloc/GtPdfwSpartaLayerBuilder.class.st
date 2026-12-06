"
I accept the layers of the recording canvas: opaque layers draw as they are, translucent ones are a fallback feature.
"
Class {
	#name : 'GtPdfwSpartaLayerBuilder',
	#superclass : 'SpartaLayerBuilder',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'layering' }
GtPdfwSpartaLayerBuilder >> pop [
	
]

{ #category : 'layering' }
GtPdfwSpartaLayerBuilder >> push [
	"WRITER.md §W11.8: a translucent layer makes the figure raster; an opaque one draws as it is"
	(alpha < 1 and: [(alpha closeTo: 1) not])
		ifTrue: [canvas fallBack: 'a translucent layer']
]
