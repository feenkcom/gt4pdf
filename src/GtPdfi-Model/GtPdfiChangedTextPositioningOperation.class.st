"
I am a changed text positioning operation. I answer the move (B - A) of the line origin after the operation and whether both operations position the same text, meaning their effect operations have equal keys; my Move map view shows the move in a GtPdfiMovementMapElement.
"
Class {
	#name : 'GtPdfiChangedTextPositioningOperation',
	#superclass : 'GtPdfiChangedOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'views' }
GtPdfiChangedTextPositioningOperation >> gtMoveMapFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Move map';
		question: 'Where on the page does the line origin move from A to B, and which glyphs move with it?';
		priority: 6;
		stencil: [GtPdfiMovementMapElement change: self];
		actionButtonIcon: BrGlamorousVectorIcons zoomout
			tooltip: 'Zoom the top picture out'
			action: [:aButton :aTab | aTab viewContentElement zoomBy: 2 / 3];
		actionButtonIcon: BrGlamorousVectorIcons zoomin
			tooltip: 'Zoom the top picture in'
			action: [:aButton :aTab | aTab viewContentElement zoomBy: 3 / 2];
		actionButtonIcon: BrGlamorousVectorIcons zoomtofit
			tooltip: 'Back to the starting zoom and position'
			action: [:aButton :aTab | aTab viewContentElement reset]
]

{ #category : 'views' }
GtPdfiChangedTextPositioningOperation >> gtMovementFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Line origin after A' -> (operationA pointDescription: self lineOriginInA).
			'Line origin after B' -> (operationB pointDescription: self lineOriginInB).
			'Move (B - A)' -> (GtPdfiViewSupport pointText: self movement).
			'Positioned text in A' -> operationA positionedText.
			'Positioned text in B' -> operationB positionedText.
			'Same positioned text' -> self hasSamePositionedText}]
		on: aView
		title: 'Movement'
		priority: 5)
		question: 'How far does this operation move the line origin from A to B, and is the positioned text the same?';
		yourself
]

{ #category : 'diff' }
GtPdfiChangedTextPositioningOperation >> hasSamePositionedText [
	"INSTRUCTIONS §14.5: the same positioned text means equal operation keys of the effect operations"
	^(operationA effectOperations collect: [:each | each key])
		= (operationB effectOperations collect: [:each | each key])
]

{ #category : 'diff' }
GtPdfiChangedTextPositioningOperation >> lineOriginInA [
	^operationA lineOriginAfter
]

{ #category : 'diff' }
GtPdfiChangedTextPositioningOperation >> lineOriginInB [
	^operationB lineOriginAfter
]

{ #category : 'diff' }
GtPdfiChangedTextPositioningOperation >> movement [
	^self lineOriginInB - self lineOriginInA
]
