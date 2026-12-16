"
I provide, on my class side, the view builders shared by the GT views of the inspector and differ: columned lists of operations, changes, objects, findings and other model objects, property lists, explanations, hex, text and source views of bytes, page drawings and titled side by side panes.
"
Class {
	#name : 'GtPdfiViewSupport',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'views' }
GtPdfiViewSupport class >> actualUnits: aBlock of: anAttribution on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: [aBlock value withIndexCollect: [:each :index | index -> each]];
		column: 'Index'
			text: [:each | (each key - 1) printString]
			width: 50;
		column: 'Kind'
			text: [:each | each value kind name]
			width: 120;
		column: 'Area'
			text: [:each | each value area printString]
			width: 260;
		column: 'Owner'
			text: [:each | (anAttribution ownerOf: each value) printString];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfiViewSupport class >> annotations: aBlock on: aView priority: aNumber [
	^(aView columnedList)
		title: 'Annotations';
		priority: aNumber;
		items: aBlock;
		column: 'Kind'
			text: [:each | each kind]
			width: 80;
		column: 'Subtype'
			text: [:each | each subtype]
			width: 80;
		column: 'Object'
			text: [:each | each object number printString]
			width: 60;
		column: 'Flags'
			text: [:each | each flags printString]
			width: 50;
		column: 'Hidden'
			text: [:each | each isHidden printString]
			width: 60;
		column: 'Rect'
			text: [:each | each rect printString]
			width: 160;
		column: 'Appearance' text: [:each | each appearance printString]
]

{ #category : 'views' }
GtPdfiViewSupport class >> blockChanges: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Change'
			text: [:each | each kindName]
			width: 70;
		column: 'A' text: [:each | each blockA printString];
		column: 'B' text: [:each | each blockB printString];
		column: 'Differing operations'
			text: [:each | each differingOperations size printString]
			width: 140
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> boxesOf: aPage [
	| container |
	container := self pageElementOf: aPage.
	container
		addChild: ((aPage toDevice: aPage mediaBox) outlineElementColor: Color gray).
	container
		addChild: ((aPage toDevice: aPage cropBox) outlineElementColor: Color blue).
	aPage annotations do: 
			[:each |
			container
				addChild: ((aPage toDevice: each rect) outlineElementColor: Color orange)].
	^self zoom: container extent: (self pageExtentOf: aPage)
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> colorFrom: anArray [
	anArray size = 1 ifTrue: [^Color gray: anArray first].
	anArray size = 3
		ifTrue: 
			[^Color
				r: anArray first
				g: anArray second
				b: anArray third].
	anArray size = 4
		ifTrue: 
			[^Color
				r: (1 - anArray first) * (1 - anArray fourth)
				g: (1 - anArray second) * (1 - anArray fourth)
				b: (1 - anArray third) * (1 - anArray fourth)].
	^Color black
]

{ #category : 'content' }
GtPdfiViewSupport class >> contentEditorOf: aContentSource [
	"Operations are highlighted in two alternating colours, so that their boundaries are visible"
	| text colors |
	text := (self printable: aContentSource bytes bytes) asRopedText
				glamorousCodeFont.
	colors := Array with: (BrGlamorousColors textHighlightColor alpha: 0.35)
				with: (BrGlamorousColors textHighlightColor alpha: 0.8).
	aContentSource operations do: 
			[:each |
			| start |
			start := aContentSource bytes contentOffsetOf: each range.
			each range size > 0
				ifTrue: 
					[(text from: start + 1 to: (start + each range size min: text size))
						highlight: (colors at: each index \\ 2 + 1)]].
	^(BrEditor new)
		aptitude: BrGlamorousCodeEditorAptitude new;
		text: text;
		matchParent
]

{ #category : 'content' }
GtPdfiViewSupport class >> contentNodes: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedTree)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		children: [:each | each treeChildren];
		column: 'Node' text: [:each | each printString truncateWithElipsisTo: 160];
		column: 'Kind'
			text: [:each | each nodeKindName]
			width: 160
]

{ #category : 'content' }
GtPdfiViewSupport class >> contentTextOf: aContentSource on: aView title: aTitle priority: aNumber [
	^(aView explicit)
		title: aTitle;
		priority: aNumber;
		stencil: [self contentEditorOf: aContentSource]
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> drawingOf: aPage [
	^self zoom: (self geometryOf: aPage) extent: (self pageExtentOf: aPage)
]

{ #category : 'views' }
GtPdfiViewSupport class >> events: aBlock on: aView priority: aNumber [
	^(aView columnedList)
		title: 'Events';
		priority: aNumber;
		items: [aBlock value withIndexCollect: [:each :index | index -> each]];
		column: 'Index'
			text: [:each | (each key - 1) printString]
			width: 50;
		column: 'Kind'
			text: [:each | each value factKey]
			width: 140;
		column: 'BBox'
			text: [:each | each value bbox printString]
			width: 200;
		column: 'Details' text: [:each | each value details];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfiViewSupport class >> expectedUnits: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Expected'
			text: [:each | each description]
			width: 160;
		column: 'Owner' text: [:each | each owner printString];
		send: [:each | each owner]
]

{ #category : 'views' }
GtPdfiViewSupport class >> explanation: aString on: aView title: aTitle priority: aNumber [
	^(aView textEditor)
		title: aTitle;
		priority: aNumber;
		text: [aString]
]

{ #category : 'views' }
GtPdfiViewSupport class >> explanationElementOf: aString [
	^(BrEditor new)
		aptitude: BrGlamorousRegularEditorAptitude new;
		text: aString asRopedText;
		beReadOnlyWithSelection;
		matchParent
]

{ #category : 'views' }
GtPdfiViewSupport class >> findings: aBlock on: aView priority: aNumber [
	^(aView columnedList)
		title: 'Findings';
		priority: aNumber;
		items: aBlock;
		column: 'Severity'
			text: [:each | each severity name asRopedText foreground: each severity color]
			width: 70;
		column: 'Kind'
			text: [:each | each kindName]
			width: 200;
		column: 'Description' text: [:each | each description];
		column: 'Subject'
			text: [:each | each subject gtDisplayString truncateTo: 80]
			width: 220
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> geometryOf: aPage [
	"§10: without a raster, the geometry of the events is drawn on a blank page of the page bounds"
	| container |
	container := self pageElementOf: aPage.
	aPage pageDump events
		do: [:each | each drawOn: container bounds: aPage deviceBounds].
	^container
]

{ #category : 'views' }
GtPdfiViewSupport class >> glyphUnits: aBlock of: anAttribution on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Glyph'
			text: [:each | each glyph character asString]
			width: 50;
		column: 'Font'
			text: [:each | each glyph font]
			width: 180;
		column: 'Origin'
			text: [:each | each glyph origin printString]
			width: 160;
		column: 'Owner' text: [:each | (anAttribution ownerOf: each) printString];
		send: [:each | each glyph]
]

{ #category : 'views' }
GtPdfiViewSupport class >> hexOf: aByteArray on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: [(0 to: aByteArray size - 1 by: 16) asArray];
		column: 'Offset'
			text: [:offset | offset printString]
			width: 80;
		column: 'Hex' text: [:offset | self hexRowOf: aByteArray at: offset];
		column: 'ASCII'
			text: 
				[:offset |
				self printable: (aByteArray copyFrom: offset + 1
							to: (offset + 16 min: aByteArray size))]
			width: 160
]

{ #category : 'text' }
GtPdfiViewSupport class >> hexRowOf: aByteArray at: anOffset [
	^' '
		join: ((aByteArray copyFrom: anOffset + 1
				to: (anOffset + 16 min: aByteArray size)) asArray
				collect: [:each | (each printStringBase: 16 length: 2 padded: true) asLowercase])
]

{ #category : 'text' }
GtPdfiViewSupport class >> isDisplayable: aByte [
	^(aByte between: 32 and: 126)
		or: [(#(9 10 13) includes: aByte) or: [aByte >= 160]]
]

{ #category : 'text' }
GtPdfiViewSupport class >> isText: aByteArray [
	^aByteArray isEmpty or: 
			[(aByteArray count: [:each | self isDisplayable: each]) / aByteArray size
				> 0.9]
]

{ #category : 'views' }
GtPdfiViewSupport class >> matches: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Rendered'
			text: [:each | each actual printString]
			width: 320;
		column: 'Expected'
			text: [:each | each expected description]
			width: 140;
		column: 'Owner' text: [:each | each owner printString];
		send: [:each | each]
]

{ #category : 'views' }
GtPdfiViewSupport class >> objects: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Number'
			text: [:each | each number printString]
			width: 60;
		column: 'Kind'
			text: [:each | each kindName]
			width: 90;
		column: 'Size'
			text: [:each | each range sizeDescription]
			width: 60;
		column: 'Range'
			text: [:each | each range printString]
			width: 110;
		column: 'Revision'
			text: [:each | each revision label]
			width: 70;
		column: 'Value' text: [:each | each value shortDescription]
]

{ #category : 'text' }
GtPdfiViewSupport class >> oneLine: aString [
	^aString collect: 
			[:each |
			(each = Character cr or: [each = Character lf])
				ifTrue: [Character space]
				ifFalse: [each]]
]

{ #category : 'views' }
GtPdfiViewSupport class >> operationChanges: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Change'
			text: [:each | each kindName]
			width: 70;
		column: 'Category'
			text: [:each | each categoryName]
			width: 160;
		column: 'A' text: [:each | each operationA printString];
		column: 'B' text: [:each | each operationB printString]
]

{ #category : 'content' }
GtPdfiViewSupport class >> operations: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Index'
			text: [:each | each index printString]
			width: 50;
		column: 'Offset'
			text: [:each | each range start printString]
			width: 60;
		column: 'Operator'
			text: [:each | each name]
			width: 70;
		column: 'Operands'
			text: [:each | each operandsKey truncateWithElipsisTo: 120];
		column: 'Family'
			text: [:each | each operator familyName]
			width: 150
]

{ #category : 'views' }
GtPdfiViewSupport class >> owners: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: [aBlock value withIndexCollect: [:each :index | index -> each]];
		column: 'Index'
			text: [:each | each key printString]
			width: 50;
		column: 'Owner' text: [:each | each value printString];
		send: [:each | each value]
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> pageElementOf: aPage [
	^(BlElement new)
		size: (self pageExtentOf: aPage);
		background: Color white;
		border: (BlBorder paint: Color lightGray width: 1)
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> pageExtentOf: aPage [
	| bounds |
	bounds := aPage deviceBounds.
	^(bounds width max: 1) @ (bounds height max: 1)
]

{ #category : 'views' }
GtPdfiViewSupport class >> pages: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Page'
			text: [:each | each number printString]
			width: 60;
		column: 'Object'
			text: [:each | each object number printString]
			width: 60;
		column: 'Media box' text: [:each | each mediaBox printString]
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> pane: anElement title: aString [
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		padding: (BlInsets all: 5);
		addChild: ((BrLabel new)
					aptitude: BrGlamorousLabelAptitude;
					text: aString;
					yourself);
		addChild: anElement;
		yourself
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> pathElement: aPath bounds: aRect [
	^(BlElement new)
		size: (aRect width max: 1) @ (aRect height max: 1);
		geometry: (BlSvgPath new svg: aPath svgPathString
					viewbox: (aRect left @ aRect top
							extent: (aRect width max: 1) @ (aRect height max: 1)))
]

{ #category : 'text' }
GtPdfiViewSupport class >> pointText: aPoint [
	^'(' , (GtPdfiValue keyOfNumber: aPoint x) , ', '
		, (GtPdfiValue keyOfNumber: aPoint y) , ')'
]

{ #category : 'text' }
GtPdfiViewSupport class >> printable: aByteArray [
	"Control bytes are shown as a middle dot so that binary data keeps its offsets in an editor"
	^(aByteArray asByteArray
		collect: [:each | (self isDisplayable: each) ifTrue: [each] ifFalse: [183]])
			asString
]

{ #category : 'views' }
GtPdfiViewSupport class >> properties: aBlock on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Property'
			text: [:each | each key]
			width: 180;
		column: 'Value' text: [:each | each value gtDisplayString truncateTo: 300];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfiViewSupport class >> revisions: aBlock on: aView priority: aNumber [
	^(aView columnedList)
		title: 'Revisions';
		priority: aNumber;
		items: aBlock;
		column: 'Index'
			text: [:each | each label]
			width: 50;
		column: 'Range'
			text: [:each | each range printString]
			width: 110;
		column: 'Objects'
			text: [:each | each objects size printString]
			width: 60;
		column: 'Xref'
			text: 
				[:each |
				', ' join: (each xrefSections
							collect: [:section | section kindName , ' @' , section range start printString])]
			width: 160;
		column: 'startxref'
			text: [:each | each startxref printString]
			width: 160;
		column: 'Trailer' text: [:each | each trailer dictionary shortDescription]
]

{ #category : 'views' }
GtPdfiViewSupport class >> segments: aBlock of: aScan on: aView title: aTitle priority: aNumber [
	^(aView columnedList)
		title: aTitle;
		priority: aNumber;
		items: aBlock;
		column: 'Offset'
			text: [:each | each range start printString]
			width: 70;
		column: 'Length'
			text: [:each | each range size printString]
			width: 70;
		column: 'Kind'
			text: [:each | each label]
			width: 140;
		column: 'Revision'
			text: [:each | (aScan revisionOf: each) label]
			width: 70;
		column: 'Content'
			text: 
				[:each |
				self oneLine: (self
							printable: (each range bytes first: (each range size min: 60)))]
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> sideBySide: anElement title: aString and: anotherElement title: anotherString [
	^(BlElement new)
		layout: BlLinearLayout horizontal;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		addChild: (self pane: anElement title: aString);
		addChild: (self pane: anotherElement title: anotherString);
		yourself
]

{ #category : 'views' }
GtPdfiViewSupport class >> sourceEditorOf: aRange [
	| string text editor |
	string := self printable: aRange source bytes.
	text := string asRopedText glamorousCodeFont.
	aRange size > 0
		ifTrue: 
			[(text from: aRange start + 1 to: aRange stop)
				highlight: BrGlamorousColors textHighlightColor].
	editor := (BrEditor new)
				aptitude: BrGlamorousCodeEditorAptitude new;
				text: text;
				matchParent.
	string isEmpty
		ifFalse: 
			[editor scrollToPosition: (string
						lineNumberCorrespondingToIndex: (aRange start + 1 min: string size))].
	^editor
]

{ #category : 'views' }
GtPdfiViewSupport class >> sourceOf: aRange on: aView title: aTitle priority: aNumber [
	^(aView explicit)
		title: aTitle;
		priority: aNumber;
		stencil: [self sourceEditorOf: aRange]
]

{ #category : 'actions' }
GtPdfiViewSupport class >> spawn: aBlock inBackgroundFrom: anElement [
	"INSTRUCTIONS §7.9: a measurement of a large document takes a minute; compute it outside the UI process and spawn it when it is ready"
	
	[| result |
	result := aBlock value.
	anElement enqueueTask: (BlTaskAction new
				action: [anElement phlow spawnObject: result])]
			forkAt: Processor userBackgroundPriority
			named: 'GtPdfi memory measurement'
]

{ #category : 'views' }
GtPdfiViewSupport class >> textOf: aByteArray on: aView title: aTitle priority: aNumber [
	^(aView textEditor)
		title: aTitle;
		priority: aNumber;
		glamorousMonospace;
		text: [self printable: aByteArray]
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> titleOf: aPage side: aString [
	^aString , ': ' , aPage document name , ', ' , aPage printString
]

{ #category : 'views' }
GtPdfiViewSupport class >> unicodeText: anInteger [
	anInteger < 0 ifTrue: [^'unknown'].
	^(String with: (Character value: anInteger)) , '  U+'
		, (anInteger printPaddedWith: $0 to: 4 base: 16)
]

{ #category : 'views' }
GtPdfiViewSupport class >> xrefSections: aBlock on: aView priority: aNumber [
	^(aView columnedList)
		title: 'Xref';
		priority: aNumber;
		items: aBlock;
		column: 'Kind'
			text: [:each | each kindName]
			width: 70;
		column: 'Offset'
			text: [:each | each range start printString]
			width: 70;
		column: 'Entries'
			text: [:each | each entries size printString]
			width: 70;
		column: 'Prev'
			text: [:each | each prevValue printString]
			width: 70;
		column: 'Revision'
			text: [:each | each revision label]
			width: 70;
		column: 'Consistent'
			text: [:each | (each entries allSatisfy: [:entry | entry isConsistent]) printString]
]

{ #category : 'drawing' }
GtPdfiViewSupport class >> zoom: anElement extent: aPoint [
	"Device space has one point per unit; twice that size is easier to read"
	anElement transformDo: 
			[:each |
			each
				topLeftOrigin;
				scaleBy: 2].
	^(BlElement new)
		size: aPoint * 2;
		addChild: anElement;
		yourself
]
