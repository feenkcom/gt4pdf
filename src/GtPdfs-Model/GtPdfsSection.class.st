"
I am a section of the PDF specification: the number of its clause in ISO 32000-1, a short title of our own, the features it defines and notes on how PDF 2.0 differs.
"
Class {
	#name : 'GtPdfsSection',
	#superclass : 'GtPdfsCatalogPart',
	#instVars : [
		'number',
		'title',
		'features',
		'notes',
		'chapter'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsSection class >> number: aString title: aTitleString features: aCollection [
	^self
		number: aString
		title: aTitleString
		features: aCollection
		notes: #()
]

{ #category : 'instance creation' }
GtPdfsSection class >> number: aString title: aTitleString features: aCollection notes: aNoteCollection [
	^self new
		setNumber: aString
		title: aTitleString
		features: aCollection
		notes: aNoteCollection
]

{ #category : 'accessing' }
GtPdfsSection >> chapter [
	^chapter
]

{ #category : 'accessing' }
GtPdfsSection >> features [
	^features
]

{ #category : 'testing' }
GtPdfsSection >> hasWellFormedNumber [
	"An ISO 32000-1 clause such as 7.4.4.4, an annex such as Annex F, or the ISO 19005-2 standard itself"
	^(number matchesRegex: '\d+(\.\d+)*')
		or: [(number matchesRegex: 'Annex [A-L]') or: [number = 'ISO 19005-2']]
]

{ #category : 'accessing' }
GtPdfsSection >> label [
	^number , ' ' , title
]

{ #category : 'accessing' }
GtPdfsSection >> notesText [
	^'; ' join: notes
]

{ #category : 'accessing' }
GtPdfsSection >> number [
	^number
]

{ #category : 'initialization' }
GtPdfsSection >> setChapter: aChapter [
	chapter := aChapter
]

{ #category : 'initialization' }
GtPdfsSection >> setNumber: aString title: aTitleString features: aCollection notes: aNoteCollection [
	number := aString.
	title := aTitleString.
	features := aCollection asArray.
	notes := aNoteCollection asArray.
	features do: [:each | each setSection: self]
]

{ #category : 'accessing' }
GtPdfsSection >> sides [
	^chapter sides
]

{ #category : 'accessing' }
GtPdfsSection >> summaryParts [
	^{self}
]

{ #category : 'accessing' }
GtPdfsSection >> title [
	^title
]

{ #category : 'accessing' }
GtPdfsSection >> treeChildren [
	^features
]
