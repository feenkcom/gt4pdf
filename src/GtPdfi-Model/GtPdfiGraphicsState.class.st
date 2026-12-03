"
I am a snapshot of the PDF graphics and text state during content interpretation: CTM, line and dash parameters, colour spaces and colours, font, text and line matrices, text spacing parameters, plus the clip depth, pending clips and whether the text position is approximate. initial answers the PDF initial values; forForm: answers the state a form starts with.
"
Class {
	#name : 'GtPdfiGraphicsState',
	#superclass : 'Object',
	#instVars : [
		'ctm',
		'lineWidth',
		'lineCap',
		'lineJoin',
		'miterLimit',
		'dashArray',
		'dashPhase',
		'renderingIntent',
		'flatness',
		'strokeColorSpace',
		'strokeColor',
		'fillColorSpace',
		'fillColor',
		'fontName',
		'font',
		'fontSize',
		'textMatrix',
		'lineMatrix',
		'characterSpacing',
		'wordSpacing',
		'horizontalScaling',
		'leading',
		'rise',
		'renderMode',
		'clipDepth',
		'hasPendingClip',
		'hasTextClip',
		'isApproximate'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiGraphicsState class >> ctm: aMatrix [
	^(self initial)
		ctm: aMatrix;
		yourself
]

{ #category : 'instance creation' }
GtPdfiGraphicsState class >> initial [
	^self new setInitial
]

{ #category : 'text' }
GtPdfiGraphicsState >> advanceText: aNumber [
	textMatrix := (GtPdfiMatrix translation: aNumber @ 0)
				multipliedBy: textMatrix
]

{ #category : 'clipping' }
GtPdfiGraphicsState >> applyPendingClip [
	hasPendingClip
		ifTrue: 
			[clipDepth := clipDepth + 1.
			hasPendingClip := false]
]

{ #category : 'clipping' }
GtPdfiGraphicsState >> applyTextClip [
	hasTextClip
		ifTrue: 
			[clipDepth := clipDepth + 1.
			hasTextClip := false]
]

{ #category : 'text' }
GtPdfiGraphicsState >> beginText [
	textMatrix := GtPdfiMatrix identity.
	lineMatrix := GtPdfiMatrix identity.
	hasTextClip := false.
	isApproximate := false
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> characterSpacing [
	^characterSpacing
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> characterSpacing: aNumber [
	characterSpacing := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> clipDepth [
	^clipDepth
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> color: anArray stroking: aBoolean [
	aBoolean ifTrue: [strokeColor := anArray] ifFalse: [fillColor := anArray]
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> colorSpace: aString stroking: aBoolean [
	aBoolean
		ifTrue: [strokeColorSpace := aString]
		ifFalse: [fillColorSpace := aString]
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> ctm [
	^ctm
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> ctm: aMatrix [
	ctm := aMatrix
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> dashArray [
	^dashArray
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> dashArray: anArray phase: aNumber [
	dashArray := anArray.
	dashPhase := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> dashPhase [
	^dashPhase
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> fields [
	^
	{'CTM' -> ctm.
	'Line width' -> lineWidth.
	'Line cap' -> lineCap.
	'Line join' -> lineJoin.
	'Miter limit' -> miterLimit.
	'Dash' -> (dashArray printString , ' ' , dashPhase printString).
	'Rendering intent' -> renderingIntent.
	'Flatness' -> flatness.
	'Stroke colour space' -> strokeColorSpace.
	'Stroke colour' -> strokeColor.
	'Fill colour space' -> fillColorSpace.
	'Fill colour' -> fillColor.
	'Font' -> font.
	'Font name' -> fontName.
	'Font size' -> fontSize.
	'Text matrix' -> textMatrix.
	'Line matrix' -> lineMatrix.
	'Character spacing' -> characterSpacing.
	'Word spacing' -> wordSpacing.
	'Horizontal scaling' -> horizontalScaling.
	'Leading' -> leading.
	'Rise' -> rise.
	'Render mode' -> renderMode.
	'Clip depth' -> clipDepth.
	'Pending clip (W)' -> hasPendingClip.
	'Pending text clip' -> hasTextClip.
	'Approximate' -> isApproximate}
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> fillColor [
	^fillColor
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> fillColorSpace [
	^fillColorSpace
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> flatness [
	^flatness
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> flatness: aNumber [
	flatness := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> font [
	^font
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> font: aFont named: aString size: aNumber [
	font := aFont.
	fontName := aString.
	fontSize := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> fontName [
	^fontName
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> fontSize [
	^fontSize
]

{ #category : 'forms' }
GtPdfiGraphicsState >> forForm: aFormXObject [
	"INSTRUCTIONS §7.4: a form starts with the invoker's state, CTM = form /Matrix x invoker CTM"
	^(self copy)
		ctm: (aFormXObject matrix multipliedBy: ctm);
		yourself
]

{ #category : 'views' }
GtPdfiGraphicsState >> gtFieldsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self fields]
		on: aView
		title: 'Fields'
		priority: 10)
		question: 'What are the values of the graphics and text state fields at this point of the content stream?';
		yourself
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> hasPendingClip [
	^hasPendingClip
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> hasPendingClip: aBoolean [
	hasPendingClip := aBoolean
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> hasTextClip [
	^hasTextClip
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> hasTextClip: aBoolean [
	hasTextClip := aBoolean
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> horizontalScaling [
	^horizontalScaling
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> horizontalScaling: aNumber [
	horizontalScaling := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> isApproximate [
	^isApproximate
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> isApproximate: aBoolean [
	isApproximate := aBoolean
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> leading [
	^leading
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> leading: aNumber [
	leading := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> lineCap [
	^lineCap
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> lineCap: aNumber [
	lineCap := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> lineJoin [
	^lineJoin
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> lineJoin: aNumber [
	lineJoin := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> lineMatrix [
	^lineMatrix
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> lineWidth [
	^lineWidth
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> lineWidth: aNumber [
	lineWidth := aNumber
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> miterLimit [
	^miterLimit
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> miterLimit: aNumber [
	miterLimit := aNumber
]

{ #category : 'text' }
GtPdfiGraphicsState >> moveTextBy: aPoint [
	lineMatrix := (GtPdfiMatrix translation: aPoint) multipliedBy: lineMatrix.
	textMatrix := lineMatrix
]

{ #category : 'text' }
GtPdfiGraphicsState >> nextLine [
	self moveTextBy: 0 @ leading negated
]

{ #category : 'printing' }
GtPdfiGraphicsState >> printOn: aStream [
	aStream
		nextPutAll: 'graphics state CTM ';
		print: ctm;
		nextPutAll: (isApproximate ifTrue: [' (approximate)'] ifFalse: [''])
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> renderMode [
	^renderMode
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> renderMode: anInteger [
	renderMode := anInteger
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> renderingIntent [
	^renderingIntent
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> renderingIntent: aString [
	renderingIntent := aString
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> rise [
	^rise
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> rise: aNumber [
	rise := aNumber
]

{ #category : 'initialization' }
GtPdfiGraphicsState >> setInitial [
	"PDF 32000-1 §8.4.1 and §9.3.1: initial values of the graphics and text state"
	ctm := GtPdfiMatrix identity.
	lineWidth := 1.
	lineCap := 0.
	lineJoin := 0.
	miterLimit := 10.
	dashArray := #().
	dashPhase := 0.
	renderingIntent := 'RelativeColorimetric'.
	flatness := 1.
	strokeColorSpace := 'DeviceGray'.
	strokeColor := #(0).
	fillColorSpace := 'DeviceGray'.
	fillColor := #(0).
	fontName := ''.
	font := GtPdfiMissingFont name: ''.
	fontSize := 0.
	textMatrix := GtPdfiMatrix identity.
	lineMatrix := GtPdfiMatrix identity.
	characterSpacing := 0.
	wordSpacing := 0.
	horizontalScaling := 100.
	leading := 0.
	rise := 0.
	renderMode := 0.
	clipDepth := 0.
	hasPendingClip := false.
	hasTextClip := false.
	isApproximate := false
]

{ #category : 'text' }
GtPdfiGraphicsState >> setTextMatrix: aMatrix [
	textMatrix := aMatrix.
	lineMatrix := aMatrix.
	isApproximate := false
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> strokeColor [
	^strokeColor
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> strokeColorSpace [
	^strokeColorSpace
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> textMatrix [
	^textMatrix
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> wordSpacing [
	^wordSpacing
]

{ #category : 'accessing' }
GtPdfiGraphicsState >> wordSpacing: aNumber [
	wordSpacing := aNumber
]
