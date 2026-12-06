"
I record the text runs of the recording canvas as text commands at their baseline; strings, stroked text and non-colour paints are fallback features.
"
Class {
	#name : 'GtPdfwSpartaTextPainter',
	#superclass : 'SpartaTextPainter',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'private' }
GtPdfwSpartaTextPainter >> effectiveDrawOptions [
	"Sparta leaves the text painter's draw options nil until they are set"
	^drawOptions ifNil: [canvas defaultDrawOptions]
]

{ #category : 'private' }
GtPdfwSpartaTextPainter >> fallBack: aString [
	canvas fallBack: aString
]

{ #category : 'accessing' }
GtPdfwSpartaTextPainter >> fill [
	
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillString: aString withColor: aFillColor strokeColor: aStrokeColor [
	self fallBack: 'text drawn from a string, not a text run'
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillString: aString withColor: aFillColor strokePaint: aStrokePaint [
	self fallBack: 'text drawn from a string, not a text run'
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillString: aString withPaint: aFillPaint strokeColor: aStrokeColor [
	self fallBack: 'text drawn from a string, not a text run'
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillString: aString withPaint: aFillPaint strokePaint: aStrokePaint [
	self fallBack: 'text drawn from a string, not a text run'
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillTextRun: aTextRun withColor: aFillColor strokeColor: aStrokeColor [
	"WRITER.md §W11.8: a text run becomes a text command at the painter's baseline"
	aStrokeColor alpha > 0 ifTrue: [self fallBack: 'stroked text'].
	canvas
		textRun: aTextRun
		at: baseline
		color: (canvas colorOf: aFillColor options: self effectiveDrawOptions)
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillTextRun: aTextRun withColor: aFillColor strokePaint: aStrokePaint [
	self fallBack: 'text stroked with a paint that is not a colour'
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillTextRun: aTextRun withPaint: aFillPaint strokeColor: aStrokeColor [
	self fallBack: 'text filled with a paint that is not a colour'
]

{ #category : 'drawing' }
GtPdfwSpartaTextPainter >> fillTextRun: aTextRun withPaint: aFillPaint strokePaint: aStrokePaint [
	self fallBack: 'text filled with a paint that is not a colour'
]

{ #category : 'measuring' }
GtPdfwSpartaTextPainter >> metricsProvider [
	self fallBack: 'text measured by the canvas'.
	^GtPdfwWriterError signal: 'The recording canvas does not measure text'
]

{ #category : 'accessing' }
GtPdfwSpartaTextPainter >> stroke [
	self fallBack: 'stroked text'
]

{ #category : 'measuring' }
GtPdfwSpartaTextPainter >> textRun [
	"Bloc measures its text with its own measurer; the recording canvas does not shape strings"
	self fallBack: 'text measured by the canvas'.
	^GtPdfwWriterError signal: 'The recording canvas does not measure text'
]
