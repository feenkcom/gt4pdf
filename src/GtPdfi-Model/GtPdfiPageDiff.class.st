"
I am the diff of the pages with the same number in documents A and B. I hold their pixel diff, a GtPdfiNoPixelDiff when a raster is missing or the rasters differ in size, and their content diff, and forward my views and descriptions to them.
"
Class {
	#name : 'GtPdfiPageDiff',
	#superclass : 'Object',
	#instVars : [
		'number',
		'pageA',
		'pageB',
		'pixelDiff',
		'contentDiff'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPageDiff class >> pageA: aPage pageB: anotherPage [
	^self new setPageA: aPage pageB: anotherPage
]

{ #category : 'printing' }
GtPdfiPageDiff >> categoriesDescription [
	^contentDiff categoriesDescription
]

{ #category : 'printing' }
GtPdfiPageDiff >> changesDescription [
	^contentDiff changesDescription
]

{ #category : 'accessing' }
GtPdfiPageDiff >> contentDiff [
	^contentDiff
]

{ #category : 'views' }
GtPdfiPageDiff >> gtBlockChangesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Block changes';
		question: 'How were the top-level blocks of this page matched between A and B?';
		priority: 20;
		object: [contentDiff];
		view: #gtBlockChangesFor:
]

{ #category : 'views' }
GtPdfiPageDiff >> gtChangeCategoriesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Change categories';
		question: 'Which categories of change does this page have, and how many changes are in each?';
		priority: 25;
		object: [contentDiff];
		view: #gtChangeCategoriesFor:
]

{ #category : 'views' }
GtPdfiPageDiff >> gtOperationChangesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Operation changes';
		question: 'Which operations differ on this page between A and B?';
		priority: 30;
		object: [contentDiff];
		view: #gtOperationChangesFor:
]

{ #category : 'views' }
GtPdfiPageDiff >> gtOperationsSideBySideFor: aView [
	<gtView>
	^(aView forward)
		title: 'Side by side (operations)';
		question: 'Where on this page does each change category take effect?';
		priority: 11;
		object: [contentDiff];
		view: #gtOperationsSideBySideFor:
]

{ #category : 'views' }
GtPdfiPageDiff >> gtPixelCellsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Pixel cells';
		question: 'Which pixel cells of this page differ between the rasters?';
		priority: 40;
		object: [pixelDiff];
		view: #gtPixelCellsFor:
]

{ #category : 'views' }
GtPdfiPageDiff >> gtSideBySideFor: aView [
	<gtView>
	^(aView forward)
		title: 'Side by side';
		question: 'Where on this page are the differing operations, the moved blocks and the differing pixels?';
		priority: 10;
		object: [contentDiff];
		view: #gtSideBySideFor:
]

{ #category : 'accessing' }
GtPdfiPageDiff >> number [
	^number
]

{ #category : 'printing' }
GtPdfiPageDiff >> operationsDescription [
	^contentDiff operationsDescription
]

{ #category : 'accessing' }
GtPdfiPageDiff >> pageA [
	^pageA
]

{ #category : 'accessing' }
GtPdfiPageDiff >> pageB [
	^pageB
]

{ #category : 'accessing' }
GtPdfiPageDiff >> pixelDiff [
	^pixelDiff
]

{ #category : 'printing' }
GtPdfiPageDiff >> printOn: aStream [
	aStream
		nextPutAll: 'page ';
		print: number;
		nextPutAll: ': ';
		nextPutAll: self statusDescription
]

{ #category : 'initialization' }
GtPdfiPageDiff >> setPageA: aPage pageB: anotherPage [
	number := aPage number.
	pageA := aPage.
	pageB := anotherPage.
	pixelDiff := GtPdfiPixelDiff pageA: aPage pageB: anotherPage.
	contentDiff := GtPdfiContentDiff
				pageA: aPage
				pageB: anotherPage
				pixelDiff: pixelDiff
]

{ #category : 'printing' }
GtPdfiPageDiff >> statusDescription [
	^contentDiff summaryDescription , '; ' , pixelDiff summaryDescription
]

{ #category : 'printing' }
GtPdfiPageDiff >> textChangesDescription [
	^contentDiff textChangesDescription
]
