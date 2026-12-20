"
I am a changed colour operation. I show, for A and B, the colour in effect after the operation: the side it sets (stroke or fill), the colour space, the components and a swatch.
"
Class {
	#name : 'GtPdfiChangedColorOperation',
	#superclass : 'GtPdfiChangedOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'diff' }
GtPdfiChangedColorOperation >> colorInA [
	^operationA colorAfter
]

{ #category : 'diff' }
GtPdfiChangedColorOperation >> colorInB [
	^operationB colorAfter
]

{ #category : 'views' }
GtPdfiChangedColorOperation >> gtColorDifferenceFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Colour difference';
		question: 'How does the colour this operation sets differ between A and B?';
		priority: 5;
		items: [Array with: 'A' -> self colorInA with: 'B' -> self colorInB];
		column: 'Document'
			text: [:each | each key]
			width: 70;
		column: 'Side'
			text: [:each | self sideName]
			width: 50;
		column: 'Colour space'
			text: [:each | each value colorSpaceName]
			width: 120;
		column: 'Components'
			text: [:each | each value componentsDescription]
			width: 160;
		column: 'Swatch' stencil: [:each | each value swatchElement];
		send: [:each | each value];
		exportAsDataWithPictures
]

{ #category : 'diff' }
GtPdfiChangedColorOperation >> sideName [
	^operationA side name
]
