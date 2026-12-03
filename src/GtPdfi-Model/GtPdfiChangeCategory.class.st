"
I am the group of differing operation changes of a content diff that share a category name, such as text changed. Categories sort by number of changes, most first, then by name; I draw my changes, and for changed texts their changed glyphs, as overlay layers on both pages.
"
Class {
	#name : 'GtPdfiChangeCategory',
	#superclass : 'Object',
	#instVars : [
		'name',
		'changes',
		'contentDiff'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiChangeCategory class >> name: aString changes: aCollection diff: aContentDiff [
	^self new setName: aString changes: aCollection diff: aContentDiff
]

{ #category : 'views' }
GtPdfiChangeCategory >> changedGlyphLayerColored: aColor [
	^GtPdfiOverlayLayer
		label: 'changed glyphs'
		color: aColor
		areasInA: (changes collect: [:each | each changedGlyphAreaInA])
		areasInB: (changes collect: [:each | each changedGlyphAreaInB])
]

{ #category : 'views' }
GtPdfiChangeCategory >> changedGlyphLayers [
	"Only changed texts know which of their glyphs changed"
	^(changes anySatisfy: [:each | each hasChangedGlyphs])
		ifTrue: [Array with: (self changedGlyphLayerColored: Color red)]
		ifFalse: [#()]
]

{ #category : 'views' }
GtPdfiChangeCategory >> changedGlyphsPicture [
	^GtPdfiFitDiffPicture
		pageA: contentDiff pageA
		pageB: contentDiff pageB
		layers: (Array with: (self changedGlyphLayerColored: Color orange))
]

{ #category : 'accessing' }
GtPdfiChangeCategory >> changes [
	^changes
]

{ #category : 'views' }
GtPdfiChangeCategory >> gtChangedGlyphsSideBySideFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Side by side (changed glyphs)';
		question: 'Which glyphs changed in the changes of this category, on both pages?';
		priority: 6;
		stencil: [self changedGlyphsPicture elementWithoutToggles]
]

{ #category : 'views' }
GtPdfiChangeCategory >> gtChangesFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		operationChanges: [changes]
		on: aView
		title: 'Changes'
		priority: 10)
		question: 'Which operation changes belong to this category?';
		yourself
]

{ #category : 'views' }
GtPdfiChangeCategory >> gtSideBySideFor: aView [
	<gtView>
	^(self picture withActions: aView explicit)
		title: 'Side by side';
		question: 'Where on the two pages do the changes of this category take effect?';
		priority: 5;
		stencil: [self picture element]
]

{ #category : 'views' }
GtPdfiChangeCategory >> layerColored: aColor [
	^GtPdfiOverlayLayer
		label: self printString
		color: aColor
		areasInA: (changes collect: [:each | each effectAreaInA])
		areasInB: (changes collect: [:each | each effectAreaInB])
]

{ #category : 'accessing' }
GtPdfiChangeCategory >> name [
	^name
]

{ #category : 'views' }
GtPdfiChangeCategory >> picture [
	^GtPdfiFitDiffPicture
		pageA: contentDiff pageA
		pageB: contentDiff pageB
		layers: (Array with: (self layerColored: Color orange))
				, self changedGlyphLayers
]

{ #category : 'comparing' }
GtPdfiChangeCategory >> precedes: aChangeCategory [
	"INSTRUCTIONS §14.6: more changes first, then the name in code-point order (Pharo's String < ignores case)"
	^self size > aChangeCategory size or: 
			[self size = aChangeCategory size
				and: [GtPdfiValue string: name precedes: aChangeCategory name]]
]

{ #category : 'printing' }
GtPdfiChangeCategory >> printOn: aStream [
	aStream
		nextPutAll: name;
		space;
		print: changes size
]

{ #category : 'initialization' }
GtPdfiChangeCategory >> setName: aString changes: aCollection diff: aContentDiff [
	name := aString.
	changes := aCollection asArray.
	contentDiff := aContentDiff
]

{ #category : 'accessing' }
GtPdfiChangeCategory >> size [
	^changes size
]
