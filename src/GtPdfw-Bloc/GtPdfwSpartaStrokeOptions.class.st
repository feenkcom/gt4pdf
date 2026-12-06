"
I am the stroke options of the recording canvas, which become a GtPdfw stroke style.
"
Class {
	#name : 'GtPdfwSpartaStrokeOptions',
	#superclass : 'Object',
	#traits : 'TSpartaStrokeOptions',
	#classTraits : 'TSpartaStrokeOptions classTrait',
	#instVars : [
		'width',
		'cap',
		'join',
		'dashPattern',
		'dashOffset'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwSpartaStrokeOptions class >> default [
	^self new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> capButt [
	cap := GtPdfwButtCap new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> capRound [
	cap := GtPdfwRoundCap new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> capSquare [
	cap := GtPdfwSquareCap new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> dashOffset: aNumber [
	dashOffset := aNumber
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> dashPattern: anArray [
	dashPattern := anArray asArray
]

{ #category : 'initialization' }
GtPdfwSpartaStrokeOptions >> initialize [
	"The PDF initial state"
	super initialize.
	width := 1.
	cap := GtPdfwButtCap new.
	join := GtPdfwMiterJoin new.
	dashPattern := #().
	dashOffset := 0
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> joinBevel [
	join := GtPdfwBevelJoin new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> joinMiter [
	join := GtPdfwMiterJoin new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> joinMiterOrBevel [
	"Skia draws it as a miter join"
	join := GtPdfwMiterJoin new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> joinRound [
	join := GtPdfwRoundJoin new
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> miterLimit: aNumber [
	"GtPdfwStrokeStyle has no miter limit (§W6.1): PDF's 10, Skia's default too, is written"
	
]

{ #category : 'converting' }
GtPdfwSpartaStrokeOptions >> strokeStyle [
	^GtPdfwStrokeStyle
		width: width
		cap: cap
		join: join
		dash: (dashPattern isEmpty
				ifTrue: [GtPdfwDash solid]
				ifFalse: [GtPdfwDash lengths: dashPattern phase: dashOffset])
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> width [
	^width
]

{ #category : 'accessing' }
GtPdfwSpartaStrokeOptions >> width: aNumber [
	width := aNumber
]
