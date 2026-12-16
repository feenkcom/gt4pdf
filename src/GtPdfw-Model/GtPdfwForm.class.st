"
I am reusable content: commands within bounds, written once as a form XObject and drawn by form commands. I am identified by identity.
"
Class {
	#name : 'GtPdfwForm',
	#superclass : 'Object',
	#instVars : [
		'bounds',
		'commands'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwForm class >> bounds: aRectangle commands: aCollection [
	"A copy: a form shared by commands never changes (WRITER.md §W1). Its commands are checked here, once, so no target checks them again (§W5.5)"
	| commands |
	commands := Array withAll: aCollection.
	GtPdfwFormValidatingTarget new run: commands.
	^self new setBounds: aRectangle commands: commands
]

{ #category : 'instance creation' }
GtPdfwForm class >> bounds: aRectangle do: aBlock [
	"The block receives a page builder; the commands it adds are the form's"
	| script |
	script := GtPdfwScript new.
	aBlock value: (GtPdfwPageBuilder script: script).
	^self bounds: aRectangle commands: script commands
]

{ #category : 'writing' }
GtPdfwForm >> boundingBox [
	^GtPdfwArray
		withAll: (
			{bounds origin x.
			bounds origin y.
			bounds corner x.
			bounds corner y}
					collect: [:each | GtPdfwReal value: each])
]

{ #category : 'accessing' }
GtPdfwForm >> bounds [
	^bounds
]

{ #category : 'caching' }
GtPdfwForm >> cacheEntryOfFigure: aFigure [
	^aFigure vectorCacheEntry
]

{ #category : 'accessing' }
GtPdfwForm >> commands [
	^commands
]

{ #category : 'printing' }
GtPdfwForm >> description [
	^'form of ' , commands size printString , ' commands in '
		, (GtPdfwDescriptionText rectangle: bounds)
]

{ #category : 'layout' }
GtPdfwForm >> figureCommandIn: aRectangle [
	"Its bounds mapped onto the rectangle. A side of size 0 (a line, an empty element) has nothing to scale: it keeps the scale 1"
	^GtPdfwFormCommand form: self
		transform: (GtPdfwMatrix translation: bounds origin negated)
				* (GtPdfwMatrix scale: (self scaleOf: bounds width onto: aRectangle width)
								@ (self scaleOf: bounds height onto: aRectangle height))
					* (GtPdfwMatrix translation: aRectangle origin)
]

{ #category : 'views' }
GtPdfwForm >> gtCommandsFor: aView [
	<gtView>
	^GtPdfwScriptEntry
		listOf: self
		question: 'Which commands draw this form, in order, and where does each come from?'
		on: aView
]

{ #category : 'views' }
GtPdfwForm >> gtPictureFor: aView [
	<gtView>
	^(aView forward)
		title: 'Picture';
		question: 'What does this form draw?';
		priority: 10;
		object: [self preview];
		view: #gtPreviewFor:
]

{ #category : 'views' }
GtPdfwForm >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'Which bounds and how many commands has this form?';
		priority: 20;
		items: 
				[
				{'Bounds' -> (GtPdfwDescriptionText rectangle: bounds).
				'Commands' -> commands size.
				'Filter' -> 'FlateDecode in compact mode, none in readable mode'}];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString]
]

{ #category : 'testing' }
GtPdfwForm >> isVectorPicture [
	^true
]

{ #category : 'accessing' }
GtPdfwForm >> naturalSize [
	"WRITER.md §W8.4: a form's natural size is its bounds"
	^bounds extent
]

{ #category : 'accessing' }
GtPdfwForm >> nestingDepth [
	"The deepest q nesting of my content when it starts at 0"
	| depth deepest |
	depth := 0.
	deepest := 0.
	commands do: 
			[:each |
			deepest := deepest max: depth + each innerNesting.
			depth := depth + each nestingChange].
	^deepest
]

{ #category : 'previewing' }
GtPdfwForm >> preview [
	(bounds width = 0 or: [bounds height = 0])
		ifTrue: 
			[^GtPdfwNoPagePreview
				reason: 'A form without width or height draws nothing visible.'].
	^(self previewTarget)
		run: commands;
		preview
]

{ #category : 'previewing' }
GtPdfwForm >> previewTarget [
	"A page of the form's size, its origin moved to the page's"
	^(GtPdfwPreviewTarget
		page: (GtPdfwPageSize width: bounds width height: bounds height))
		run: 
				{GtPdfwBeginGroupCommand
					transform: (GtPdfwMatrix translation: bounds origin negated)
					clip: GtPdfwNoClip new};
		yourself
]

{ #category : 'previewing' }
GtPdfwForm >> previewUpTo: anIndex [
	^self previewTarget previewOf: (commands first: anIndex - 1)
		thenDrawingHighlighted: (commands at: anIndex)
]

{ #category : 'printing' }
GtPdfwForm >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'layout' }
GtPdfwForm >> scaleOf: aSize onto: aTargetSize [
	^aSize = 0 ifTrue: [1] ifFalse: [aTargetSize / aSize]
]

{ #category : 'initialization' }
GtPdfwForm >> setBounds: aRectangle commands: anArray [
	bounds := aRectangle.
	commands := anArray
]

{ #category : 'copying' }
GtPdfwForm >> withCommandOrigin: anOrigin [
	"The same drawing whose commands come from anOrigin"
	^GtPdfwForm bounds: bounds
		commands: (commands collect: [:each | each withOrigin: anOrigin])
]
