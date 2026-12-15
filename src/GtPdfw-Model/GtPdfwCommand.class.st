"
I am an immutable step that writes part of a PDF. I carry absolute state and my origin, and execute myself on a target by double dispatch.
"
Class {
	#name : 'GtPdfwCommand',
	#superclass : 'Object',
	#instVars : [
		'origin'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'ston persistence' }
GtPdfwCommand class >> stonAllInstVarNames [
	"WRITER.md §W11.7: commands are cached without their origins; a command read back has GtPdfwNoOrigin until it is given one"
	^super stonAllInstVarNames reject: [:each | each asString = 'origin']
]

{ #category : 'executing' }
GtPdfwCommand >> becomeNextIn: anExecution [
	
]

{ #category : 'accessing' }
GtPdfwCommand >> bounds [
	^GtPdfwNoBounds new
]

{ #category : 'accessing' }
GtPdfwCommand >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwCommand >> errorMessageSuffix [
	"What an error about this command adds after its reason"
	^': ' , self description
]

{ #category : 'executing' }
GtPdfwCommand >> executeOn: aTarget [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwCommand >> glyphTexts [
	^#()
]

{ #category : 'views' }
GtPdfwCommand >> gtDescriptionFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Description';
		question: 'What does this command do, with which values?';
		priority: 10;
		text: [self description asRopedText glamorousCodeFont]
]

{ #category : 'views' }
GtPdfwCommand >> gtOriginFor: aView [
	<gtView>
	^(aView forward)
		title: 'Origin';
		question: 'From which block, snippet and page does this command come?';
		priority: 20;
		object: [origin];
		view: #gtChainFor:
]

{ #category : 'previewing' }
GtPdfwCommand >> highlightMatrixIn: aMatrix [
	^aMatrix
]

{ #category : 'initialization' }
GtPdfwCommand >> initialize [
	super initialize.
	origin := GtPdfwNoOrigin new
]

{ #category : 'nesting' }
GtPdfwCommand >> innerNesting [
	"WRITER.md §W5.11: how much deeper than where it starts the command nests q while it draws"
	^0
]

{ #category : 'testing' }
GtPdfwCommand >> isBeginPage [
	^false
]

{ #category : 'testing' }
GtPdfwCommand >> isContent [
	"WRITER.md §W6.2: the content commands are groups, fills, strokes, text, images, forms, links and destinations"
	^false
]

{ #category : 'testing' }
GtPdfwCommand >> isEndPage [
	^false
]

{ #category : 'nesting' }
GtPdfwCommand >> nestingChange [
	"WRITER.md §W5.11: how much the q nesting is deeper after the command"
	^0
]

{ #category : 'accessing' }
GtPdfwCommand >> origin [
	^origin
]

{ #category : 'previewing' }
GtPdfwCommand >> overlayOn: aPreviewPainter pageWidth: aNumber [
	
]

{ #category : 'previewing' }
GtPdfwCommand >> previewOn: aPreviewPainter [
	
]

{ #category : 'printing' }
GtPdfwCommand >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwCommand >> setOrigin: anOrigin [
	origin := anOrigin
]

{ #category : 'executing' }
GtPdfwCommand >> stepIn: anExecution [
	anExecution executeCommand: self
]

{ #category : 'copying' }
GtPdfwCommand >> withOrigin: anOrigin [
	^self copy setOrigin: anOrigin
]
