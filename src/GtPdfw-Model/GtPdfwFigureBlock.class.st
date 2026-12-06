"
I am a figure: an image or a form with its natural size in points and caption runs; the layout scales me down to fit and centres me.
"
Class {
	#name : 'GtPdfwFigureBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'picture',
		'naturalSize',
		'caption'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFigureBlock class >> picture: anImageOrForm size: aPoint caption: aCollection [
	^self new
		setPicture: anImageOrForm
		size: aPoint
		caption: aCollection asArray
]

{ #category : 'layout' }
GtPdfwFigureBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addFigure: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwFigureBlock >> caption [
	^caption
]

{ #category : 'accessing' }
GtPdfwFigureBlock >> kindName [
	^'figure'
]

{ #category : 'accessing' }
GtPdfwFigureBlock >> naturalSize [
	^naturalSize
]

{ #category : 'accessing' }
GtPdfwFigureBlock >> picture [
	^picture
]

{ #category : 'initialization' }
GtPdfwFigureBlock >> setPicture: anImageOrForm size: aPoint caption: anArray [
	picture := anImageOrForm.
	naturalSize := aPoint.
	caption := anArray
]

{ #category : 'accessing' }
GtPdfwFigureBlock >> summaryText [
	^picture description , ' at '
		, (GtPdfwDescriptionText real: naturalSize x) , 'x'
		, (GtPdfwDescriptionText real: naturalSize y) , (caption isEmpty
					ifTrue: ['']
					ifFalse: 
						[' ' , (GtPdfwDescriptionText
									quoted: (self shortened: (self textOfRuns: caption)))])
]
