"
I am an immutable path of segments in PDF user space, filled, stroked or used as a clip. GtPdfwPathBuilder builds me.
"
Class {
	#name : 'GtPdfwPath',
	#superclass : 'Object',
	#instVars : [
		'segments'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPath class >> build: aBlock [
	| builder |
	builder := GtPdfwPathBuilder new.
	aBlock value: builder.
	^builder path
]

{ #category : 'instance creation' }
GtPdfwPath class >> rectangle: aRectangle [
	^self segments: {GtPdfwRectangleSegment rectangle: aRectangle}
]

{ #category : 'instance creation' }
GtPdfwPath class >> segments: aCollection [
	^self new setSegments: aCollection asArray
]

{ #category : 'accessing' }
GtPdfwPath >> bounds [
	"WRITER.md §W6.1: the rectangle of all points, control points included"
	| points |
	points := self points.
	^points isEmpty
		ifTrue: [GtPdfwNoBounds new]
		ifFalse: [Rectangle encompassing: points]
]

{ #category : 'printing' }
GtPdfwPath >> description [
	"WRITER.md §W6.4: a path that is one rectangle is described as rect x y width height"
	^self isRectangle
		ifTrue: 
			['rect ' , (GtPdfwDescriptionText rectangle: segments first rectangle)]
		ifFalse: ['path ' , segments size printString , ' segments']
]

{ #category : 'testing' }
GtPdfwPath >> ensurePaintable [
	"WRITER.md §W1, PDF 32000-1 §8.5.2, §8.5.3: painting or clipping with a path that has no current point is misuse, not invalid content; such a path is still a value (its preview says why it draws nothing)"
	segments isEmpty
		ifTrue: [GtPdfwWriterError signal: 'A path needs at least one segment'].
	segments first startsSubpath
		ifFalse: 
			[GtPdfwWriterError
				signal: 'A path starts with a move or a rectangle, not with '
						, segments first description]
]

{ #category : 'views' }
GtPdfwPath >> gtDrawingFor: aView [
	<gtView>
	^(aView forward)
		title: 'Drawing';
		question: 'What does this path look like when it is stroked?';
		priority: 20;
		object: [self preview];
		view: #gtPreviewFor:
]

{ #category : 'views' }
GtPdfwPath >> gtSegmentsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Segments';
		question: 'Which segments make this path, and which operators write them?';
		priority: 10;
		items: [segments];
		column: 'Index'
			text: [:each :index | index]
			width: 50;
		column: 'Operator'
			text: [:each | each operator]
			width: 70;
		column: 'Coordinates'
			text: [:each | GtPdfwDescriptionText reals: each coordinates]
]

{ #category : 'testing' }
GtPdfwPath >> isRectangle [
	^segments size = 1 and: [segments first isRectangle]
]

{ #category : 'accessing' }
GtPdfwPath >> points [
	^segments flatCollect: [:each | each points]
]

{ #category : 'previewing' }
GtPdfwPath >> preview [
	"The path stroked in black on a page of its bounds and a margin of 10"
	| bounds |
	self points isEmpty
		ifTrue: [^GtPdfwNoPagePreview reason: 'An empty path draws nothing.'].
	bounds := self bounds.
	^GtPdfwPagePreview pageSize: (GtPdfwPageSize width: bounds width + 20
				height: bounds height + 20)
		commands: 
			{GtPdfwBeginGroupCommand
				transform: (GtPdfwMatrix translation: 10 @ 10 - bounds origin)
				clip: GtPdfwNoClip new.
			GtPdfwStrokeCommand
				path: self
				color: Color black
				style: GtPdfwStrokeStyle default.
			GtPdfwEndGroupCommand new}
]

{ #category : 'printing' }
GtPdfwPath >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'accessing' }
GtPdfwPath >> segments [
	^segments
]

{ #category : 'initialization' }
GtPdfwPath >> setSegments: anArray [
	segments := anArray
]

{ #category : 'previewing' }
GtPdfwPath >> spartaPathOn: aCanvas [
	| builder |
	builder := aCanvas path.
	segments do: [:each | each addToSpartaPath: builder].
	^builder finish
]
