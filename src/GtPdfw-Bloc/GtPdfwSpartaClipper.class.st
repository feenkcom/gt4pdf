"
I turn the clip pushes of the recording canvas into groups with a clip path.
"
Class {
	#name : 'GtPdfwSpartaClipper',
	#superclass : 'SpartaClipper',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'testing' }
GtPdfwSpartaClipper >> containsGlobal: aRectangle [
	^true
]

{ #category : 'testing' }
GtPdfwSpartaClipper >> containsLocal: aRectangle [
	^true
]

{ #category : 'testing' }
GtPdfwSpartaClipper >> globalBounds [
	^canvas bounds
]

{ #category : 'testing' }
GtPdfwSpartaClipper >> localBounds [
	"The recording canvas keeps everything: Bloc culls nothing against its clip"
	^canvas bounds
]

{ #category : 'clipping' }
GtPdfwSpartaClipper >> pop [
	canvas pop
]

{ #category : 'clipping' }
GtPdfwSpartaClipper >> pushCircle: aSpartaCircle [
	canvas pushClip: (canvas circlePath: aSpartaCircle)
		rule: GtPdfwNonZeroRule new
]

{ #category : 'clipping' }
GtPdfwSpartaClipper >> pushEllipse: aSpartaEllipse [
	canvas
		pushClip: (canvas ellipsePath: (aSpartaEllipse left @ aSpartaEllipse top
						corner: aSpartaEllipse right @ aSpartaEllipse bottom))
		rule: GtPdfwNonZeroRule new
]

{ #category : 'clipping' }
GtPdfwSpartaClipper >> pushPath: aSpartaPath [
	canvas pushClip: aSpartaPath path rule: aSpartaPath rule
]

{ #category : 'clipping' }
GtPdfwSpartaClipper >> pushRectangle: aRectangle [
	canvas pushClip: (canvas rectanglePath: aRectangle)
		rule: GtPdfwNonZeroRule new
]

{ #category : 'clipping' }
GtPdfwSpartaClipper >> pushRoundedRectangle: aSpartaRoundedRectangle [
	canvas pushClip: (canvas roundedRectanglePath: aSpartaRoundedRectangle)
		rule: GtPdfwNonZeroRule new
]
