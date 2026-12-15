"
I export no figures: an export puts the placeholder Figure not exported for every figure and does not run labelled example annotations. A figure asked of me directly is a failed figure with the reason figures are not exported.
"
Class {
	#name : 'GtPdfwNoFigures',
	#superclass : 'GtPdfwFigurePolicy',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'drawing' }
GtPdfwNoFigures >> figureOfElement: anElement bounds: aBlBounds pointsPerPixel: aNumber identity: aByteArray [
	^GtPdfwFailedFigure reason: 'figures are not exported'
]

{ #category : 'testing' }
GtPdfwNoFigures >> ifExporting: anExportingBlock ifNot: aNotExportingBlock [
	^aNotExportingBlock value
]

{ #category : 'accessing' }
GtPdfwNoFigures >> scale [
	^0
]
