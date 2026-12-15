"
I am a box of a laid-out page: a block, its line (0 for the whole block), my rectangle in PDF user space and the commands I draw.
"
Class {
	#name : 'GtPdfwLayoutBox',
	#superclass : 'Object',
	#instVars : [
		'block',
		'lineIndex',
		'rectangle',
		'commands'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLayoutBox class >> block: aFlowBlock lineIndex: anInteger rectangle: aRectangle commands: aCollection [
	^self new
		setBlock: aFlowBlock
		lineIndex: anInteger
		rectangle: aRectangle
		commands: aCollection asArray
]

{ #category : 'accessing' }
GtPdfwLayoutBox >> block [
	^block
]

{ #category : 'accessing' }
GtPdfwLayoutBox >> commands [
	^commands
]

{ #category : 'views' }
GtPdfwLayoutBox >> gtCommandsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Commands';
		question: 'Which commands does this box of the layout draw?';
		priority: 10;
		items: [commands];
		column: 'Command'
			text: [:each | each class name]
			width: 200;
		column: 'Description' text: [:each | each description]
]

{ #category : 'accessing' }
GtPdfwLayoutBox >> lineIndex [
	"The line of the block; for a table the row, header rows first; for a figure 0 is the picture and the caption lines follow; 0 for a box of the whole block"
	^lineIndex
]

{ #category : 'accessing' }
GtPdfwLayoutBox >> outlineCommand [
	"Drawn only in the preview with boxes, never in a PDF"
	^GtPdfwStrokeCommand
		path: (GtPdfwPath rectangle: rectangle)
		color: (Color
				r: 0.2
				g: 0.4
				b: 1
				alpha: 0.6)
		style: (GtPdfwStrokeStyle default withWidth: 1 / 2)
]

{ #category : 'printing' }
GtPdfwLayoutBox >> printOn: aStream [
	aStream
		nextPutAll: block kindName;
		nextPutAll: ' line ';
		print: lineIndex;
		nextPutAll: ' at ';
		nextPutAll: (GtPdfwDescriptionText rectangle: rectangle)
]

{ #category : 'accessing' }
GtPdfwLayoutBox >> rectangle [
	"In PDF user space"
	^rectangle
]

{ #category : 'initialization' }
GtPdfwLayoutBox >> setBlock: aFlowBlock lineIndex: anInteger rectangle: aRectangle commands: anArray [
	block := aFlowBlock.
	lineIndex := anInteger.
	rectangle := aRectangle.
	commands := anArray
]
