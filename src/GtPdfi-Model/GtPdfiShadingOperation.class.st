"
I am an operation of the sh operator. I answer the shading named by my operand in the resources, resolved, and show it in my Shading view.
"
Class {
	#name : 'GtPdfiShadingOperation',
	#superclass : 'GtPdfiDrawingOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiShadingOperation >> categoryNoun [
	^'shading'
]

{ #category : 'views' }
GtPdfiShadingOperation >> gtShadingFor: aView [
	<gtView>
	^(aView forward)
		title: 'Shading';
		question: 'Which shading dictionary does this operation paint?';
		priority: 1;
		object: [self shading];
		view: #gtValueTreeFor:
]

{ #category : 'accessing' }
GtPdfiShadingOperation >> shading [
	^(source resources shadings at: self nameOperand) resolved
]
