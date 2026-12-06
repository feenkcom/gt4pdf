"
I stand for the block of a snippet origin before the layout places the block.
"
Class {
	#name : 'GtPdfwNoBlock',
	#superclass : 'GtPdfwBlock',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'layout' }
GtPdfwNoBlock >> addUnitsTo: aLayout context: aFlowContext [
	"Stands for the block of an origin before the layout: it places nothing"
	
]

{ #category : 'views' }
GtPdfwNoBlock >> chainEntriesAtLine: anIndex [
	^#()
]

{ #category : 'views' }
GtPdfwNoBlock >> gtBlocksFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Blocks';
		question: 'Which blocks make up this block?';
		priority: 10;
		text: 
				['No block: the layout has not placed the block of this origin yet'
					asRopedText]
]

{ #category : 'views' }
GtPdfwNoBlock >> gtLaidOutFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Laid out';
		question: 'Onto which pages, and into which boxes, is this block laid out?';
		priority: 20;
		text: ['No block: there is nothing to lay out' asRopedText]
]

{ #category : 'accessing' }
GtPdfwNoBlock >> kindName [
	^'snippet'
]

{ #category : 'printing' }
GtPdfwNoBlock >> originSuffixAtLine: anIndex [
	"Before the layout there is no block and no line to name"
	^''
]

{ #category : 'accessing' }
GtPdfwNoBlock >> summaryText [
	^'(not laid out yet)'
]
