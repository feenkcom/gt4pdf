"
I gather consecutive lines of one kind of a text snippet and make their block.
"
Class {
	#name : 'GtPdfwLepiterLineGroup',
	#superclass : 'Object',
	#instVars : [
		'lines'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterLineGroup class >> ofKind: aSymbol [
	"The kind of a line is Lepiter data (LeHtmlTextLine>>kind); each becomes a group class here"
	| classes |
	classes := Dictionary new.
	classes
		at: #plain put: GtPdfwLepiterParagraphLineGroup;
		at: #ul put: GtPdfwLepiterBulletLineGroup;
		at: #ol put: GtPdfwLepiterNumberedLineGroup;
		at: #quote put: GtPdfwLepiterQuoteLineGroup.
	^(classes at: aSymbol ifAbsent: [GtPdfwLepiterParagraphLineGroup]) new
]

{ #category : 'testing' }
GtPdfwLepiterLineGroup >> acceptsKind: aSymbol [
	^self kind = aSymbol
]

{ #category : 'building' }
GtPdfwLepiterLineGroup >> addRuns: anArray line: aLeHtmlTextLine [
	lines add: anArray -> aLeHtmlTextLine
]

{ #category : 'building' }
GtPdfwLepiterLineGroup >> baseStyleIn: aTextVisitor [
	^aTextVisitor paragraphStyle
]

{ #category : 'building' }
GtPdfwLepiterLineGroup >> blocksWith: aParagraphStyle [
	self subclassResponsibility
]

{ #category : 'initialization' }
GtPdfwLepiterLineGroup >> initialize [
	super initialize.
	lines := OrderedCollection new
]

{ #category : 'building' }
GtPdfwLepiterLineGroup >> itemsOfLines [
	^lines asArray
		collect: [:each | GtPdfwListItem blocks: {GtPdfwParagraphBlock runs: each key}]
]

{ #category : 'building' }
GtPdfwLepiterLineGroup >> joinedRunsWith: anInlineStyle [
	"WRITER.md §W11.4: the lines of one block separated by line ends"
	| joined |
	joined := OrderedCollection new.
	lines do: [:each | joined addAll: each key]
		separatedBy: 
			[joined
				add: (GtPdfwTextRun string: (String with: Character lf) style: anInlineStyle)].
	^joined asArray
]

{ #category : 'accessing' }
GtPdfwLepiterLineGroup >> kind [
	self subclassResponsibility
]
