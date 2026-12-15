"
I am the preview of one page: its size, the content commands drawn on it and an optional highlighted command. I need no PDF bytes; GtPdfwPagePreviewElement draws me.
"
Class {
	#name : 'GtPdfwPagePreview',
	#superclass : 'Object',
	#instVars : [
		'pageSize',
		'commands',
		'highlight'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'views' }
GtPdfwPagePreview class >> listOf: aBlock question: aString on: aView [
	^(aView explicit)
		title: 'Preview';
		question: aString;
		priority: 15;
		stencil: 
				[(BrVerticalPane new)
					hMatchParent;
					vFitContent;
					cellSpacing: 10;
					padding: (BlInsets all: 10);
					addChildren: (aBlock value collect: [:each | each asElement]);
					asScrollableElement]
]

{ #category : 'instance creation' }
GtPdfwPagePreview class >> of: aCollection upTo: anIndex [
	"WRITER.md §W13: the page of the command at anIndex up to and including it, the command highlighted; a command before the first page or between two pages has no page"
	| start target |
	start := (anIndex to: 1 by: -1) detect: 
					[:each |
					(aCollection at: each) isBeginPage
						or: [each < anIndex and: [(aCollection at: each) isEndPage]]]
				ifNone: [0].
	start = 0
		ifTrue: 
			[^GtPdfwNoPagePreview reason: 'This command comes before the first page.'].
	(aCollection at: start) isEndPage
		ifTrue: [^GtPdfwNoPagePreview reason: 'This command comes between pages.'].
	target := GtPdfwPreviewTarget page: (aCollection at: start) pageSize.
	^target previewOf: (aCollection copyFrom: start + 1 to: anIndex - 1)
		thenDrawingHighlighted: (aCollection at: anIndex)
]

{ #category : 'instance creation' }
GtPdfwPagePreview class >> pageSize: aPageSize [
	^self new setPageSize: aPageSize
]

{ #category : 'instance creation' }
GtPdfwPagePreview class >> pageSize: aPageSize commands: aCollection [
	"The content commands of aCollection, in a preview of one page"
	^(GtPdfwPreviewTarget page: aPageSize)
		run: aCollection;
		preview
]

{ #category : 'instance creation' }
GtPdfwPagePreview class >> pagesOf: aCollection [
	"One preview per begin page of aCollection, with the content commands that follow it"
	| previews target |
	previews := OrderedCollection new.
	target := GtPdfwPreviewTarget new.
	aCollection do: 
			[:each |
			each isBeginPage
				ifTrue: 
					[target := GtPdfwPreviewTarget page: each pageSize.
					previews add: target preview].
			target run: {each}].
	^previews asArray
]

{ #category : 'building' }
GtPdfwPagePreview >> add: aCommand [
	commands add: aCommand
]

{ #category : 'converting' }
GtPdfwPagePreview >> asElement [
	^GtPdfwPagePreviewElement preview: self
]

{ #category : 'accessing' }
GtPdfwPagePreview >> commands [
	^commands asArray
]

{ #category : 'views' }
GtPdfwPagePreview >> gtPreviewFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Preview';
		question: 'What does this page look like, drawn from its commands?';
		priority: 10;
		stencil: 
				[(BrVerticalPane new)
					fitContent;
					cellSpacing: 5;
					padding: (BlInsets all: 10);
					addChild: ((BrLabel new)
								aptitude: BrGlamorousLabelAptitude new;
								text: 'Click the page to show or hide its links and destinations');
					addChild: self asElement;
					asScrollableElement]
]

{ #category : 'accessing' }
GtPdfwPagePreview >> highlight [
	^highlight
]

{ #category : 'building' }
GtPdfwPagePreview >> highlight: aPreviewHighlight [
	highlight := aPreviewHighlight
]

{ #category : 'accessing' }
GtPdfwPagePreview >> pageSize [
	^pageSize
]

{ #category : 'printing' }
GtPdfwPagePreview >> printOn: aStream [
	aStream
		nextPutAll: 'preview of a page ';
		nextPutAll: pageSize description;
		nextPutAll: ', ';
		print: commands size;
		nextPutAll: ' commands'
]

{ #category : 'initialization' }
GtPdfwPagePreview >> setPageSize: aPageSize [
	pageSize := aPageSize.
	commands := OrderedCollection new.
	highlight := GtPdfwNoPreviewHighlight new
]
