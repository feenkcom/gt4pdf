"
I am an operation of a text positioning operator: Td, TD, Tm or T*. I set the line matrix field and answer the line origin before and after in page space, the move between them and the text I position; a diff reports my changes as text moved.
"
Class {
	#name : 'GtPdfiTextPositioningOperation',
	#superclass : 'GtPdfiStateOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiTextPositioningOperation >> categoryNoun [
	^'text position'
]

{ #category : 'diff' }
GtPdfiTextPositioningOperation >> changeTo: anOperation [
	^GtPdfiChangedTextPositioningOperation from: self to: anOperation
]

{ #category : 'diff' }
GtPdfiTextPositioningOperation >> changedCategoryName [
	"INSTRUCTIONS §14.6: a changed text position moves the text it positions"
	^'text moved'
]

{ #category : 'views' }
GtPdfiTextPositioningOperation >> effectViewPriority [
	^3
]

{ #category : 'effects' }
GtPdfiTextPositioningOperation >> fieldsSet [
	"INSTRUCTIONS §14.3: TD also sets the leading, which is not counted"
	^Array with: GtPdfiLineMatrixField new
]

{ #category : 'views' }
GtPdfiTextPositioningOperation >> gtPositionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Line matrix before' -> self stateBefore lineMatrix.
			'Line matrix after' -> self stateAfter lineMatrix.
			'Line origin before' -> (self pointDescription: self lineOriginBefore).
			'Line origin after' -> (self pointDescription: self lineOriginAfter).
			'Move' -> (self pointDescription: self move).
			'Positioned text' -> self positionedText}]
		on: aView
		title: 'Position'
		priority: 1)
		question: 'Where does this operation move the text line, and which text does it position?';
		yourself
]

{ #category : 'geometry' }
GtPdfiTextPositioningOperation >> lineOriginAfter [
	^self lineOriginIn: self stateAfter
]

{ #category : 'geometry' }
GtPdfiTextPositioningOperation >> lineOriginBefore [
	^self lineOriginIn: self stateBefore
]

{ #category : 'geometry' }
GtPdfiTextPositioningOperation >> lineOriginIn: aGraphicsState [
	"INSTRUCTIONS §14.4: (0, 0) by the line matrix, then the CTM, then the page's userToDevice"
	^self pageSpacePointOf: (aGraphicsState lineMatrix transform: 0 @ 0)
		in: aGraphicsState
]

{ #category : 'geometry' }
GtPdfiTextPositioningOperation >> move [
	^self lineOriginAfter - self lineOriginBefore
]

{ #category : 'views' }
GtPdfiTextPositioningOperation >> pointDescription: aPoint [
	^(GtPdfiViewSupport pointText: aPoint) , ' (' , self pageSpaceName , ')'
]

{ #category : 'text' }
GtPdfiTextPositioningOperation >> positionedText [
	^' ' join: (self effectOperations collect: [:each | each displayedText])
]
