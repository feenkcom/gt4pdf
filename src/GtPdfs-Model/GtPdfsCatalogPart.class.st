"
I am a part of the catalog shown as a row of the specification trees: the specification, a chapter or a section. I count the statuses of my features on each side, so that my row shows how many of my features have each status.
"
Class {
	#name : 'GtPdfsCatalogPart',
	#superclass : 'Object',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'census' }
GtPdfsCatalogPart >> censusTargetIn: aCensus [
	^self
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> countOf: aStatusClass on: aSideSupport [
	^(self statusCountsOn: aSideSupport) occurrencesOf: aStatusClass
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> evidenceTextOf: anEvidenceLevel on: aSideSupport in: aCensus [
	"The number of my features with at least one example of the level, for my row in a tree"
	| count |
	count := (self features select: 
					[:each |
					(((aCensus evidenceOf: each) evidenceOn: aSideSupport)
						examplesAtLevel: anEvidenceLevel class) notEmpty])
				size.
	^count printString
		, (count = 1 ifTrue: [' feature'] ifFalse: [' features'])
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> featureCount [
	^self features size
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> features [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> label [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> limitationsText [
	^''
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> notesText [
	^''
]

{ #category : 'printing' }
GtPdfsCatalogPart >> printOn: aStream [
	aStream nextPutAll: self label
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> statusCountsOn: aSideSupport [
	^(self features collect: [:each | (each statusOn: aSideSupport) class])
		asBag
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> statusTextOn: aSideSupport [
	"The number of my features with each status, for my row in a tree"
	| counts |
	counts := self statusCountsOn: aSideSupport.
	^', '
		join: ((GtPdfsSupportStatus statusClasses
				select: [:each | (counts occurrencesOf: each) > 0])
					collect: [:each | (counts occurrencesOf: each) printString , ' ' , each label])
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> supportedTextOn: aSideSupport [
	^(self features
		select: [:each | (each statusOn: aSideSupport) isSupported]) size
		printString , ' of '
		, self featureCount printString , ' supported'
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> treeChildren [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> treeLabel [
	^self label
]
