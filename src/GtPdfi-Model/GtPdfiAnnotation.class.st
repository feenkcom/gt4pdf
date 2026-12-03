"
I represent one entry of a page's /Annots array: its dictionary, its kind (widget or annotation) and its normal appearance stream. A page dump answers a copy of me with the kind and appearance the backend rendered (renderedAs:appearance:). I report a finding when I am hidden (/F flag Hidden or NoView) and when the backend synthesized an appearance because I have none.
"
Class {
	#name : 'GtPdfiAnnotation',
	#superclass : 'Object',
	#instVars : [
		'document',
		'page',
		'object',
		'dictionary',
		'annotsIndex',
		'kind',
		'appearance'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiAnnotation class >> document: aDocument page: aPage object: anObject dictionary: aDictionary annotsIndex: anIndex kind: aKind appearance: anAppearance [
	^self new
		setDocument: aDocument
		page: aPage
		object: anObject
		dictionary: aDictionary
		annotsIndex: anIndex
		kind: aKind
		appearance: anAppearance
]

{ #category : 'instance creation' }
GtPdfiAnnotation class >> page: aPage object: anObject dictionary: aDictionary annotsIndex: anIndex [
	"INSTRUCTIONS §5.5: kind and appearance as the /Annots entry gives them; a page dump replaces them with what the backend rendered"
	^self
		document: aPage document
		page: aPage
		object: anObject
		dictionary: aDictionary
		annotsIndex: anIndex
		kind: (((aDictionary at: 'Subtype') isName: 'Widget')
				ifTrue: ['widget']
				ifFalse: ['annotation'])
		appearance: (aPage document appearanceIn: aDictionary)
]

{ #category : 'building' }
GtPdfiAnnotation >> addFindingsTo: aDocument [
	self isHidden
		ifTrue: 
			[aDocument addFinding: (GtPdfiHiddenAnnotationFinding
						subject: self
						range: self range
						description: self label , ' is hidden (/F ' , self flags printString , ')')]
]

{ #category : 'attribution' }
GtPdfiAnnotation >> addRenderingFindingsOf: aSourceRendering to: aCollection [
	"INSTRUCTIONS §7.5: without an appearance, MuPDF synthesizes one when the source has events"
	(self isHidden not and: 
			[self appearanceContents isEmpty
				and: [aSourceRendering sourceDump events notEmpty]])
		ifTrue: 
			[aCollection add: (GtPdfiSynthesizedAppearanceFinding
						subject: self
						range: self range
						description: self label
								, ' has no appearance stream; the backend synthesized one ('
									, aSourceRendering sourceDump events size printString , ' events)')]
]

{ #category : 'accessing' }
GtPdfiAnnotation >> annotsIndex [
	^annotsIndex
]

{ #category : 'accessing' }
GtPdfiAnnotation >> appearance [
	^appearance
]

{ #category : 'accessing' }
GtPdfiAnnotation >> appearanceContents [
	^page appearanceContents select: [:each | each annotation == self]
]

{ #category : 'accessing' }
GtPdfiAnnotation >> dictionary [
	^dictionary
]

{ #category : 'accessing' }
GtPdfiAnnotation >> document [
	^document
]

{ #category : 'attribution' }
GtPdfiAnnotation >> expectedUnitsFor: aSourceRendering [
	"INSTRUCTIONS §7.5: a hidden annotation renders nothing; its appearance is invoked like a form, the clip units owned by the appearance source"
	| units |
	units := OrderedCollection new.
	self isHidden ifTrue: [^units].
	self appearanceContents do: 
			[:each |
			(GtPdfiExpectedUnitWalk
				source: each
				sourceRendering: aSourceRendering
				units: units) addInvocationOf: each ownedBy: each].
	^units
]

{ #category : 'accessing' }
GtPdfiAnnotation >> flags [
	^(dictionary resolvedAt: 'F') integerOr: 0
]

{ #category : 'views' }
GtPdfiAnnotation >> gtAppearanceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Appearance';
		question: 'Which appearance stream draws this annotation?';
		priority: 20;
		object: [appearance];
		view: #gtSummaryFor:
]

{ #category : 'views' }
GtPdfiAnnotation >> gtOperationsFor: aView [
	<gtView>
	self appearanceContents isEmpty ifTrue: [^aView empty].
	^(aView forward)
		title: 'Operations';
		question: 'Which content operations does the appearance stream of this annotation contain?';
		priority: 25;
		object: [self appearanceContents first];
		view: #gtOperationsFor:
]

{ #category : 'views' }
GtPdfiAnnotation >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Kind' -> kind.
			'Subtype' -> self subtype.
			'Object' -> object.
			'Annots index' -> annotsIndex.
			'Flags' -> self flags.
			'Hidden' -> self isHidden.
			'Rect' -> self rect.
			'Appearance' -> appearance.
			'Page' -> page}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What kind of annotation is this, where is its rectangle and is it hidden?';
		yourself
]

{ #category : 'testing' }
GtPdfiAnnotation >> isHidden [
	"PDF 32000-1 §12.5.3: annotation flag bit 2 is Hidden, bit 6 is NoView"
	^(self flags bitAnd: 2) ~= 0 or: [(self flags bitAnd: 32) ~= 0]
]

{ #category : 'accessing' }
GtPdfiAnnotation >> kind [
	^kind
]

{ #category : 'printing' }
GtPdfiAnnotation >> label [
	^kind , ' ' , object number printString
]

{ #category : 'accessing' }
GtPdfiAnnotation >> object [
	^object
]

{ #category : 'accessing' }
GtPdfiAnnotation >> page [
	^page
]

{ #category : 'printing' }
GtPdfiAnnotation >> printOn: aStream [
	aStream
		nextPutAll: kind;
		space;
		nextPutAll: self subtype;
		nextPutAll: ' (object ';
		print: object number;
		nextPut: $)
]

{ #category : 'accessing' }
GtPdfiAnnotation >> range [
	^object range
]

{ #category : 'accessing' }
GtPdfiAnnotation >> rect [
	^(dictionary resolvedAt: 'Rect') rectOr: GtPdfiNoRect new
]

{ #category : 'accessing' }
GtPdfiAnnotation >> renderedAs: aKind appearance: anAppearance [
	^self class
		document: document
		page: page
		object: object
		dictionary: dictionary
		annotsIndex: annotsIndex
		kind: aKind
		appearance: anAppearance
]

{ #category : 'initialization' }
GtPdfiAnnotation >> setDocument: aDocument page: aPage object: anObject dictionary: aDictionary annotsIndex: anIndex kind: aKind appearance: anAppearance [
	document := aDocument.
	page := aPage.
	object := anObject.
	dictionary := aDictionary.
	annotsIndex := anIndex.
	kind := aKind.
	appearance := anAppearance
]

{ #category : 'accessing' }
GtPdfiAnnotation >> subtype [
	^(dictionary resolvedAt: 'Subtype') nameOr: ''
]
