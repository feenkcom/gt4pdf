"
I am a page laid out by GtPdfwLayout: my boxes know their block and line; my commands are the begin page, the template's decorations, the boxes' commands and the end page.
"
Class {
	#name : 'GtPdfwLaidOutPage',
	#superclass : 'Object',
	#instVars : [
		'pageSize',
		'pageIndex',
		'labelText',
		'chapterTitle',
		'isChapterStart',
		'template',
		'boxes'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'views' }
GtPdfwLaidOutPage class >> listOf: aBlock question: aString on: aView [
	^(aView explicit)
		title: 'Laid out';
		question: aString;
		priority: 20;
		stencil: 
				[(BrVerticalPane new)
					hMatchParent;
					vFitContent;
					cellSpacing: 10;
					padding: (BlInsets all: 10);
					addChildren: (aBlock value collect: [:each | each boxPreview asElement]);
					asScrollableElement]
]

{ #category : 'instance creation' }
GtPdfwLaidOutPage class >> pageSize: aPageSize index: anIndex labelText: aString chapterTitle: aTitle isChapterStart: aBoolean template: aPageTemplate boxes: aCollection [
	^self new
		setPageSize: aPageSize
		index: anIndex
		labelText: aString
		chapterTitle: aTitle
		isChapterStart: aBoolean
		template: aPageTemplate
		boxes: aCollection asArray
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> boxPreview [
	^GtPdfwPagePreview pageSize: pageSize
		commands: (template decorate: self) , self contentCommands
				, (boxes collect: [:each | each outlineCommand])
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> boxes [
	^boxes
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> chapterTitle [
	^chapterTitle
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> commands [
	"WRITER.md §W8.6: begin page, decorations, content, end page"
	^{GtPdfwBeginPageCommand pageSize: pageSize} , (template decorate: self)
		, self contentCommands , {GtPdfwEndPageCommand new}
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> contentCommands [
	^boxes flatCollect: [:each | each commands]
]

{ #category : 'views' }
GtPdfwLaidOutPage >> gtBoxesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Boxes';
		question: 'Which block and line does each box of this page hold, and where?';
		priority: 20;
		items: [boxes];
		column: 'Block' text: [:each | each block printString];
		column: 'Line'
			text: [:each | each lineIndex]
			width: 50;
		column: 'Rectangle'
			text: [:each | GtPdfwDescriptionText rectangle: each rectangle]
			width: 200
]

{ #category : 'views' }
GtPdfwLaidOutPage >> gtPreviewWithBoxesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Preview with boxes';
		question: 'What does this page look like, with the box of every block and line outlined?';
		priority: 10;
		object: [self boxPreview];
		view: #gtPreviewFor:
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> isChapterStart [
	^isChapterStart
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> labelText [
	^labelText
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> pageIndex [
	^pageIndex
]

{ #category : 'accessing' }
GtPdfwLaidOutPage >> pageSize [
	^pageSize
]

{ #category : 'printing' }
GtPdfwLaidOutPage >> printOn: aStream [
	aStream
		nextPutAll: 'laid-out page ';
		print: pageIndex;
		nextPutAll: ' (';
		nextPutAll: labelText;
		nextPutAll: '), ';
		print: boxes size;
		nextPutAll: ' boxes'
]

{ #category : 'initialization' }
GtPdfwLaidOutPage >> setPageSize: aPageSize index: anIndex labelText: aString chapterTitle: aTitle isChapterStart: aBoolean template: aPageTemplate boxes: anArray [
	pageSize := aPageSize.
	pageIndex := anIndex.
	labelText := aString.
	chapterTitle := aTitle.
	isChapterStart := aBoolean.
	template := aPageTemplate.
	boxes := anArray
]
