"
I answer the faces of the fonts GT ships, read from BrGlamorousFonts on first use and kept until resetCache: the nearest weight of a family and style, and shortcuts for Source Sans Pro and Source Code Pro.
"
Class {
	#name : 'GtPdfwFonts',
	#superclass : 'Object',
	#classVars : [
		'Faces'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'faces' }
GtPdfwFonts class >> face: aFamilyName weight: aNumber italic: aBoolean [
	"WRITER.md §W1: the one allowed lazy cache, a face is read on its first use"
	| specification |
	specification := self
				specificationOf: aFamilyName
				weight: aNumber
				italic: aBoolean.
	^Faces at: 
			{specification familyName.
			specification weight.
			specification isItalic}
		ifAbsentPut: 
			[GtPdfwFontFace
				file: (GtPdfwTrueTypeFile bytes: specification bytes)
				familyName: specification familyName
				weight: specification weight
				italic: specification isItalic]
]

{ #category : 'accessing' }
GtPdfwFonts class >> facesOf: aFamilyName italic: aBoolean [
	"Every GT face of the family and style, lightest first; empty when GT has no such family"
	^((BrGlamorousFonts fontSpecifications
		select: [:each | each familyName = aFamilyName and: [each isItalic = aBoolean]])
			asSortedCollection: [:a :b | a weight <= b weight]) asArray
		collect: 
			[:each |
			self
				face: aFamilyName
				weight: each weight
				italic: aBoolean]
]

{ #category : 'accessing' }
GtPdfwFonts class >> includesFace: aFontFace [
	^Faces includes: aFontFace
]

{ #category : 'class initialization' }
GtPdfwFonts class >> initialize [
	"Also run when a load changes this method: faces read by an earlier version of GtPdfwFontFace lack its newer settings"
	self resetCache
]

{ #category : 'faces' }
GtPdfwFonts class >> is: aSpecification nearerTo: aNumber than: anotherSpecification [
	"WRITER.md §W7.2: the nearest weight; on a tie the lighter one"
	| distance otherDistance |
	distance := (aSpecification weight - aNumber) abs.
	otherDistance := (anotherSpecification weight - aNumber) abs.
	^distance < otherDistance or: 
			[distance = otherDistance
				and: [aSpecification weight < anotherSpecification weight]]
]

{ #category : 'faces' }
GtPdfwFonts class >> monoBold [
	^self face: 'Source Code Pro' weight: 700 italic: false
]

{ #category : 'faces' }
GtPdfwFonts class >> monoBoldItalic [
	^self face: 'Source Code Pro' weight: 700 italic: true
]

{ #category : 'faces' }
GtPdfwFonts class >> monoItalic [
	^self face: 'Source Code Pro' weight: 400 italic: true
]

{ #category : 'faces' }
GtPdfwFonts class >> monoRegular [
	^self face: 'Source Code Pro' weight: 400 italic: false
]

{ #category : 'cache' }
GtPdfwFonts class >> resetCache [
	Faces := Dictionary new
]

{ #category : 'faces' }
GtPdfwFonts class >> sansBold [
	^self face: 'Source Sans Pro' weight: 700 italic: false
]

{ #category : 'faces' }
GtPdfwFonts class >> sansBoldItalic [
	^self face: 'Source Sans Pro' weight: 700 italic: true
]

{ #category : 'faces' }
GtPdfwFonts class >> sansItalic [
	^self face: 'Source Sans Pro' weight: 400 italic: true
]

{ #category : 'faces' }
GtPdfwFonts class >> sansRegular [
	^self face: 'Source Sans Pro' weight: 400 italic: false
]

{ #category : 'faces' }
GtPdfwFonts class >> specificationOf: aFamilyName weight: aNumber italic: aBoolean [
	| candidates |
	candidates := BrGlamorousFonts fontSpecifications
				select: [:each | each familyName = aFamilyName and: [each isItalic = aBoolean]].
	candidates isEmpty
		ifTrue: 
			[GtPdfwWriterError signal: 'GT has no font ' , aFamilyName
						, (aBoolean ifTrue: [' italic'] ifFalse: [''])].
	^candidates inject: candidates first
		into: 
			[:best :each |
			(self is: each nearerTo: aNumber than: best) ifTrue: [each] ifFalse: [best]]
]
