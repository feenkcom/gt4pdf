"
I compare the preview of a page with mutool's raster of the written page, at one pixel per point, cell by cell of 16 x 16 pixels (WRITER.md §W14.2).
"
Class {
	#name : 'GtPdfwGeometryCheck',
	#superclass : 'Object',
	#instVars : [
		'previewForm',
		'rasterForm',
		'cells'
	],
	#category : 'GtPdfw-Tools',
	#package : 'GtPdfw-Tools'
}

{ #category : 'checking' }
GtPdfwGeometryCheck class >> channelMeansOf: aForm cell: aPoint [
	| size sums |
	size := GtPdfiPixelDiff cellSize.
	sums := Array new: 3 withAll: 0.
	0 to: size - 1
		do: 
			[:y |
			0 to: size - 1
				do: 
					[:x |
					| color |
					color := aForm colorAt: (aPoint x * size + x) @ (aPoint y * size + y).
					sums at: 1 put: (sums at: 1) + (color red * 255).
					sums at: 2 put: (sums at: 2) + (color green * 255).
					sums at: 3 put: (sums at: 3) + (color blue * 255)]].
	^sums collect: [:each | each / (size * size)]
]

{ #category : 'checking' }
GtPdfwGeometryCheck class >> differingCellsOf: aForm and: anotherForm [
	"WRITER.md §W14.2: cells of 16 x 16 pixels as GtPdfiPixelDiff lays them out; a cell differs when the mean of a channel differs by more than 24/255"
	| size columns rows cells |
	size := GtPdfiPixelDiff cellSize.
	columns := (aForm width min: anotherForm width) // size.
	rows := (aForm height min: anotherForm height) // size.
	cells := OrderedCollection new.
	0 to: rows - 1
		do: 
			[:j |
			0 to: columns - 1
				do: 
					[:i |
					| meansA meansB |
					meansA := self channelMeansOf: aForm cell: i @ j.
					meansB := self channelMeansOf: anotherForm cell: i @ j.
					((1 to: 3) anySatisfy: [:k | ((meansA at: k) - (meansB at: k)) abs > 24])
						ifTrue: [cells add: i @ j]]].
	^cells asArray
]

{ #category : 'checking' }
GtPdfwGeometryCheck class >> execution: aFinishedExecution [
	"WRITER.md §W14.2: the preview of the first recorded page against mutool's raster of the same page of the file, both at one pixel per point"
	| backend record raster preview |
	backend := GtPdfiMutoolBackend rasterScale: 1.
	backend isAvailable
		ifFalse: 
			[^GtPdfwSkippedGeometryCheck reason: 'not run: mutool is not available'].
	record := aFinishedExecution records first.
	raster := ((GtPdfiDocument
				bytes: aFinishedExecution bytes
				name: 'GtPdfw'
				backend: backend) pages
				at: record pageIndex) raster
				form.
	preview := self previewFormOf: record preview.
	^self
		previewForm: preview
		rasterForm: raster
		cells: (self differingCellsOf: preview and: raster)
]

{ #category : 'instance creation' }
GtPdfwGeometryCheck class >> previewForm: aForm rasterForm: anotherForm cells: anArray [
	^self new setPreviewForm: aForm rasterForm: anotherForm cells: anArray
]

{ #category : 'checking' }
GtPdfwGeometryCheck class >> previewFormOf: aPagePreview [
	| element canvas |
	element := aPagePreview asElement pixelsPerPoint: 1.
	element showsOverlay: false.
	element forceLayout.
	canvas := Bloc preferableSpartaCanvas extent: element extent ceiling.
	element fullDrawOnSpartaCanvas: canvas.
	^canvas asForm
]

{ #category : 'accessing' }
GtPdfwGeometryCheck >> cells [
	^cells
]

{ #category : 'views' }
GtPdfwGeometryCheck >> gtCellsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Cells';
		question: 'Which cells of 16 x 16 pixels differ between the preview and the mutool raster?';
		priority: 10;
		items: [cells];
		column: 'i' text: [:each | each x];
		column: 'j' text: [:each | each y]
]

{ #category : 'views' }
GtPdfwGeometryCheck >> gtPicturesFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Pictures';
		question: 'How do the preview (left) and the mutool raster (right) look?';
		priority: 20;
		stencil: 
				[(BrHorizontalPane new)
					fitContent;
					cellSpacing: 10;
					padding: (BlInsets all: 10);
					addChildren: 
							{previewForm asElement.
							rasterForm asElement}]
]

{ #category : 'testing' }
GtPdfwGeometryCheck >> isSuccess [
	^cells isEmpty
]

{ #category : 'accessing' }
GtPdfwGeometryCheck >> previewForm [
	^previewForm
]

{ #category : 'printing' }
GtPdfwGeometryCheck >> printOn: aStream [
	aStream
		nextPutAll: 'geometry check: ';
		print: cells size;
		nextPutAll: ' differing cells of 16 x 16 pixels'
]

{ #category : 'accessing' }
GtPdfwGeometryCheck >> rasterForm [
	^rasterForm
]

{ #category : 'initialization' }
GtPdfwGeometryCheck >> setPreviewForm: aForm rasterForm: anotherForm cells: anArray [
	previewForm := aForm.
	rasterForm := anotherForm.
	cells := anArray
]

{ #category : 'testing' }
GtPdfwGeometryCheck >> wasRun [
	^true
]
