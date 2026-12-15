"
I am the target that draws: I check the placement of content commands like my superclass and collect them into a page preview, tracking the transforms of the open groups for the highlight.
"
Class {
	#name : 'GtPdfwPreviewTarget',
	#superclass : 'GtPdfwValidatingTarget',
	#instVars : [
		'preview',
		'matrices'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPreviewTarget class >> page: aPageSize [
	"WRITER.md §W6.3: a preview target starts inside a page"
	^self new setPageSize: aPageSize
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeBeginGroup: aCommand [
	super executeBeginGroup: aCommand.
	preview add: aCommand.
	matrices addLast: aCommand transform * matrices last
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeDestination: aCommand [
	super executeDestination: aCommand.
	preview add: aCommand
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeEndGroup: aCommand [
	super executeEndGroup: aCommand.
	preview add: aCommand.
	matrices removeLast
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeFill: aCommand [
	super executeFill: aCommand.
	preview add: aCommand
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeForm: aCommand [
	super executeForm: aCommand.
	preview add: aCommand
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeImage: aCommand [
	super executeImage: aCommand.
	preview add: aCommand
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeLink: aCommand [
	super executeLink: aCommand.
	preview add: aCommand
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeStroke: aCommand [
	super executeStroke: aCommand.
	preview add: aCommand
]

{ #category : 'executing' }
GtPdfwPreviewTarget >> executeText: aCommand [
	super executeText: aCommand.
	preview add: aCommand
]

{ #category : 'running' }
GtPdfwPreviewTarget >> highlight: aCommand [
	"The highlight is drawn under the transforms of the groups open before aCommand"
	preview highlight: (GtPdfwPreviewHighlight command: aCommand
				matrix: (aCommand highlightMatrixIn: matrices last))
]

{ #category : 'initialization' }
GtPdfwPreviewTarget >> initialize [
	super initialize.
	preview := GtPdfwPagePreview pageSize: currentPageSize.
	matrices := OrderedCollection with: GtPdfwMatrix identity
]

{ #category : 'accessing' }
GtPdfwPreviewTarget >> preview [
	^preview
]

{ #category : 'running' }
GtPdfwPreviewTarget >> previewOf: aCollection thenDrawingHighlighted: aCommand [
	"The commands of aCollection, then aCommand highlighted and drawn"
	self run: aCollection.
	self highlight: aCommand.
	self run: {aCommand}.
	^preview
]

{ #category : 'running' }
GtPdfwPreviewTarget >> previewOf: aCollection thenHighlighting: aCommand [
	"The commands of aCollection, then aCommand highlighted but not drawn"
	self run: aCollection.
	self highlight: aCommand.
	^preview
]

{ #category : 'printing' }
GtPdfwPreviewTarget >> printOn: aStream [
	aStream nextPutAll: 'preview target, '.
	preview printOn: aStream
]

{ #category : 'running' }
GtPdfwPreviewTarget >> run: aCollection [
	(aCollection select: [:each | each isContent])
		do: [:each | each executeOn: self]
]

{ #category : 'initialization' }
GtPdfwPreviewTarget >> setPageSize: aPageSize [
	preview := GtPdfwPagePreview pageSize: aPageSize.
	currentPageSize := aPageSize.
	isInsidePage := true
]
