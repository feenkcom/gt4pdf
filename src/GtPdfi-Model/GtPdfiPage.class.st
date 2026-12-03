"
I represent a page of a document: its page object, media and crop boxes, rotation and resources (inherited through the page tree), annotations, page contents and appearance contents, with the page dump and the rendering from the backend. I answer the findings about me and map user space to device space through the page dump.
"
Class {
	#name : 'GtPdfiPage',
	#superclass : 'Object',
	#instVars : [
		'document',
		'number',
		'object',
		'mediaBox',
		'cropBox',
		'rotation',
		'resources',
		'annotations',
		'pageDump',
		'rendering',
		'contents',
		'appearanceContents'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPage class >> document: aDocument number: aNumber object: anObject pageDump: aPageDump [
	^self new
		setDocument: aDocument
		number: aNumber
		object: anObject
		pageDump: aPageDump
]

{ #category : 'building' }
GtPdfiPage >> addFindingsTo: aDocument [
	pageDump addFindingsFor: self to: aDocument.
	annotations do: [:each | each addFindingsTo: aDocument].
	self contentSources do: [:each | each addFindingsTo: aDocument].
	pageDump addCrossCheckOf: contents to: aDocument.
	rendering addFindingsTo: aDocument
]

{ #category : 'accessing' }
GtPdfiPage >> annotations [
	^annotations
]

{ #category : 'accessing' }
GtPdfiPage >> appearanceContents [
	^appearanceContents
]

{ #category : 'accessing' }
GtPdfiPage >> contentSources [
	^(Array with: contents) , appearanceContents asArray
]

{ #category : 'accessing' }
GtPdfiPage >> contentStreamObjects [
	| entry items |
	entry := object value at: 'Contents'.
	items := entry resolved items.
	^(items isEmpty
		ifTrue: [Array with: entry referencedObject]
		ifFalse: [items collect: [:each | each referencedObject]])
			select: [:each | each isStream]
]

{ #category : 'accessing' }
GtPdfiPage >> contents [
	^contents
]

{ #category : 'accessing' }
GtPdfiPage >> cropBox [
	^cropBox
]

{ #category : 'geometry' }
GtPdfiPage >> deviceBounds [
	^pageDump deviceBoundsFor: self
]

{ #category : 'accessing' }
GtPdfiPage >> document [
	^document
]

{ #category : 'accessing' }
GtPdfiPage >> findings [
	^document findings select: 
			[:each |
			each subject == self or: 
					[(annotations includes: each subject) or: 
							[each subject == object
								or: [rendering sourceRenderings includes: each subject]]]]
]

{ #category : 'geometry' }
GtPdfiPage >> flippedMediaBoxMatrix [
	"Device space without a backend: origin at the top-left of the media box, y downwards, rotation ignored"
	| normalized |
	normalized := mediaBox normalized.
	^GtPdfiMatrix
		a: 1
		b: 0
		c: 0
		d: -1
		e: normalized left negated
		f: normalized bottom
]

{ #category : 'views' }
GtPdfiPage >> gtAnnotationsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		annotations: [annotations]
		on: aView
		priority: 50)
		question: 'Which annotations does this page have, and which of them are hidden?';
		yourself
]

{ #category : 'views' }
GtPdfiPage >> gtBoxesFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Boxes';
		question: 'Where are the media box, the crop box and the annotation rectangles of this page?';
		priority: 40;
		stencil: [(GtPdfiViewSupport boxesOf: self) asScrollableElement]
]

{ #category : 'views' }
GtPdfiPage >> gtFindingsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		findings: [self findings]
		on: aView
		priority: 60)
		question: 'Which problems were found on this page?';
		yourself
]

{ #category : 'views' }
GtPdfiPage >> gtMemoryFor: aView [
	<gtView>
	^(aView forward)
		title: 'Memory';
		question: 'How much memory do the parts of this page use?';
		priority: 90;
		object: [self memoryMeasurement];
		view: #gtPartsFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'Measurement'
			tooltip: 'Inspect the memory measurement of this page'
			action: [:aButton | aButton phlow spawnObject: self memoryMeasurement]
]

{ #category : 'views' }
GtPdfiPage >> gtOperationsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Operations';
		question: 'Which operations do the contents of this page contain?';
		priority: 25;
		object: [contents];
		view: #gtOperationsFor:
]

{ #category : 'views' }
GtPdfiPage >> gtRasterFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Raster';
		question: 'What does this page look like in the raster image of the backend?';
		priority: 20;
		stencil: [(self raster rasterElementFor: self) asScrollableElement]
]

{ #category : 'views' }
GtPdfiPage >> gtRenderedFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Rendered';
		question: 'What does this page look like when redrawn from the drawing events of the backend?';
		priority: 21;
		stencil: [rendering renderedElement]
]

{ #category : 'views' }
GtPdfiPage >> gtResourcesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Resources';
		question: 'Which named resources can the contents of this page use?';
		priority: 30;
		object: [resources];
		view: #gtEntriesFor:
]

{ #category : 'views' }
GtPdfiPage >> gtStructureFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		contentNodes: [self contentSources]
		on: aView
		title: 'Structure'
		priority: 26)
		question: 'How are the page contents and the annotation appearances of this page structured in blocks and form invocations?';
		yourself
]

{ #category : 'views' }
GtPdfiPage >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Number' -> number.
			'Object' -> object.
			'Media box' -> mediaBox.
			'Crop box' -> cropBox.
			'Rotation' -> rotation.
			'Resources from' -> resources supplier.
			'Annotations' -> annotations size.
			'Page dump' -> pageDump.
			'Raster' -> self raster.
			'Device bounds' -> self deviceBounds.
			'User to device' -> self userToDevice.
			'Rendering' -> rendering}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What are the boxes, the rotation, the page dump and the rendering of this page?';
		yourself
]

{ #category : 'views' }
GtPdfiPage >> gtTextFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		glyphUnits: [rendering glyphUnits]
		of: rendering
		on: aView
		title: 'Text'
		priority: 27)
		question: 'Which glyphs does this page show, and which operation owns each of them?';
		yourself
]

{ #category : 'accessing' }
GtPdfiPage >> mediaBox [
	^mediaBox
]

{ #category : 'geometry' }
GtPdfiPage >> mediaBoxBounds [
	| normalized |
	normalized := mediaBox normalized.
	^GtPdfiRect
		left: 0
		top: 0
		right: normalized width
		bottom: normalized height
]

{ #category : 'memory' }
GtPdfiPage >> memoryEstimate [
	^self memoryMeasurement
]

{ #category : 'memory' }
GtPdfiPage >> memoryMeasurement [
	^GtPdfiMemoryWalk new measurePage: self
]

{ #category : 'memory' }
GtPdfiPage >> memoryWeights [
	"INSTRUCTIONS §7.9: one weight per page part (contents, glyphs, other events, attribution), from collection sizes only"
	| events textEvents glyphs |
	events := pageDump events.
	textEvents := events select: [:each | each glyphs notEmpty].
	glyphs := textEvents inject: 0 into: [:sum :each | sum + each glyphs size].
	^Array
		with: self operations size + 1
		with: textEvents size + glyphs + 1
		with: events size - textEvents size + pageDump sources size + 1
		with: glyphs + events size + 1
]

{ #category : 'accessing' }
GtPdfiPage >> number [
	^number
]

{ #category : 'accessing' }
GtPdfiPage >> object [
	^object
]

{ #category : 'accessing' }
GtPdfiPage >> operations [
	^contents operations
]

{ #category : 'accessing' }
GtPdfiPage >> pageDump [
	^pageDump
]

{ #category : 'printing' }
GtPdfiPage >> printOn: aStream [
	aStream
		nextPutAll: 'page ';
		print: number;
		nextPutAll: ' (object ';
		print: object number;
		nextPut: $)
]

{ #category : 'accessing' }
GtPdfiPage >> raster [
	^pageDump raster
]

{ #category : 'accessing' }
GtPdfiPage >> rendering [
	^rendering
]

{ #category : 'accessing' }
GtPdfiPage >> resources [
	^resources
]

{ #category : 'accessing' }
GtPdfiPage >> rotation [
	^rotation
]

{ #category : 'initialization' }
GtPdfiPage >> setDocument: aDocument number: aNumber object: anObject pageDump: aPageDump [
	document := aDocument.
	number := aNumber.
	object := anObject.
	pageDump := aPageDump.
	mediaBox := (aDocument inherited: 'MediaBox' from: anObject)
				rectOr: GtPdfiNoRect new.
	cropBox := (aDocument inherited: 'CropBox' from: anObject)
				rectOr: mediaBox.
	rotation := (aDocument inherited: 'Rotate' from: anObject) integerOr: 0.
	resources := GtPdfiResources
				document: aDocument
				dictionary: (aDocument inherited: 'Resources' from: anObject)
						dictionaryOrEmpty
				supplier: (aDocument nodeSupplying: 'Resources' from: anObject).
	annotations := aPageDump annotationsFor: self.
	contents := GtPdfiPageContents page: self.
	appearanceContents := annotations
				flatCollect: [:each | each appearance appearanceContentsFor: each].
	rendering := aPageDump renderingFor: self
]

{ #category : 'geometry' }
GtPdfiPage >> toDevice: aRect [
	^aRect transformedBy: self userToDevice
]

{ #category : 'geometry' }
GtPdfiPage >> userToDevice [
	^pageDump userToDeviceFor: self
]
