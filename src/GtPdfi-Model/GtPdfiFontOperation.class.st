"
I am an operation of the Tf operator. I answer the font of my state after, show it in my Font view, and produce a GtPdfiChangedFontOperation in a diff.
"
Class {
	#name : 'GtPdfiFontOperation',
	#superclass : 'GtPdfiTextStateOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'diff' }
GtPdfiFontOperation >> changeTo: anOperation [
	^GtPdfiChangedFontOperation from: self to: anOperation
]

{ #category : 'accessing' }
GtPdfiFontOperation >> font [
	^self stateAfter font
]

{ #category : 'views' }
GtPdfiFontOperation >> gtFontFor: aView [
	<gtView>
	^(aView forward)
		title: 'Font';
		question: 'Which font does this operation select?';
		priority: 3;
		object: [self font];
		view: #gtSummaryFor:
]
