"
I export no figures: every figure is the placeholder Figure not exported, and labelled example annotations are not run.
"
Class {
	#name : 'GtPdfwNoFigures',
	#superclass : 'GtPdfwFigurePolicy',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'drawing' }
GtPdfwNoFigures >> figureOfElement: anElement bounds: aBlBounds pointsPerPixel: aNumber identity: aByteArray [
	^GtPdfwFigurePlaceholder reason: 'figures are not exported'
]

{ #category : 'testing' }
GtPdfwNoFigures >> ifExporting: anExportingBlock ifNot: aNotExportingBlock [
	^aNotExportingBlock value
]

{ #category : 'accessing' }
GtPdfwNoFigures >> scale [
	^0
]
