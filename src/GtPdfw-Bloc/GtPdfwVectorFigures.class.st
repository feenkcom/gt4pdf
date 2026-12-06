"
I draw a settled element on a recording Sparta canvas and keep its drawing as a form of commands; when the element uses something the canvas cannot record, I draw it as a raster figure with the problem that names it.
"
Class {
	#name : 'GtPdfwVectorFigures',
	#superclass : 'GtPdfwFigurePolicy',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'drawing' }
GtPdfwVectorFigures >> figureOfElement: anElement bounds: aBlBounds pointsPerPixel: aNumber identity: aByteArray [
	"WRITER.md §W11.8: the element recorded as a form; the first unsupported feature makes it a raster figure"
	| canvas naturalSize |
	canvas := self recordingOf: anElement bounds: aBlBounds.
	naturalSize := self naturalSizeOf: aBlBounds pointsPerPixel: aNumber.
	^canvas ifFallBack: 
			[:aFeature |
			(GtPdfwRasterFigures new
				figureOfElement: anElement
				bounds: aBlBounds
				pointsPerPixel: aNumber
				identity: aByteArray)
					withProblems: {GtPdfwFigureRasterFallback ofElementFeature: aFeature}]
		ifVector: 
			[GtPdfwFigure
				picture: (self
						formOf: canvas commands
						origin: aBlBounds origin
						size: naturalSize
						pointsPerPixel: aNumber)
				naturalSize: naturalSize
				problems: #()]
]

{ #category : 'drawing' }
GtPdfwVectorFigures >> formOf: aCollectionOfCommands origin: aPoint size: aSize pointsPerPixel: aNumber [
	"WRITER.md §W11.8: drawn in logical pixels, y down; the first group moves the bounds' origin to 0, flips and scales to points"
	^GtPdfwForm bounds: (0 @ 0 extent: aSize)
		commands: 
			{GtPdfwBeginGroupCommand
				transform: (GtPdfwMatrix translation: aPoint negated) * (GtPdfwMatrix
								a: aNumber
								b: 0
								c: 0
								d: aNumber negated
								e: 0
								f: aSize y)
				clip: GtPdfwNoClip new}
					, aCollectionOfCommands , {GtPdfwEndGroupCommand new}
]

{ #category : 'testing' }
GtPdfwVectorFigures >> ifExporting: anExportingBlock ifNot: aNotExportingBlock [
	^anExportingBlock value
]

{ #category : 'drawing' }
GtPdfwVectorFigures >> recordingOf: anElement bounds: aBlBounds [
	"An error while recording is a feature the canvas cannot record"
	| canvas |
	canvas := GtPdfwSpartaCanvas extent: aBlBounds extent.
	[anElement fullDrawOnSpartaCanvas: canvas] on: Error
		do: [:anError | canvas fallBack: 'an error while recording: ' , anError description].
	^canvas
]

{ #category : 'accessing' }
GtPdfwVectorFigures >> scale [
	"Vector figures are recorded in logical pixels"
	^1
]
