"
I am the problem of a vector figure drawn as a raster image instead; I keep the first feature the recording canvas could not record.
"
Class {
	#name : 'GtPdfwFigureRasterFallback',
	#superclass : 'GtPdfwProblem',
	#instVars : [
		'feature'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwFigureRasterFallback class >> ofElementFeature: aString [
	^(self subject: 'an element' originSummary: GtPdfwNoOrigin new summary)
		setFeature: aString
]

{ #category : 'accessing' }
GtPdfwFigureRasterFallback >> feature [
	"The first feature the recording canvas could not draw as vector"
	^feature
]

{ #category : 'testing' }
GtPdfwFigureRasterFallback >> identifyingKey [
	"WRITER.md §W12: the subject is the snippet uid and the feature, so another feature of the same snippet is another problem"
	^super identifyingKey , {feature}
]

{ #category : 'initialization' }
GtPdfwFigureRasterFallback >> setFeature: aString [
	feature := aString
]

{ #category : 'accessing' }
GtPdfwFigureRasterFallback >> statement [
	^'The figure of ' , subject , ' is drawn as a raster image because of '
		, feature
]
