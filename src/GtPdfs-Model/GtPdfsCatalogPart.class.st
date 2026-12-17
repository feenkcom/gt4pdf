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

{ #category : 'views' }
GtPdfsCatalogPart >> featureListOn: aView items: aBlock [
	"A list of features with their section and their status on each side, shared by the lists of features"
	| view |
	view := (aView columnedList)
				items: aBlock;
				column: 'Section'
					text: [:each | each section number]
					width: 80;
				column: 'Feature'
					text: [:each | each key]
					width: 300.
	self sides do: 
			[:side |
			view
				column: side sideName
				text: [:each | each statusTextOn: side]
				width: 140].
	^view
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> features [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> gaps [
	^self features select: [:each | each isGap]
]

{ #category : 'views' }
GtPdfsCatalogPart >> gtGapsFor: aView [
	<gtView>
	^(self featureListOn: aView items: [self gaps])
		title: 'Gaps';
		question: 'Which features are not fully supported on one side at least: partly supported, kept as data, reported unsupported, refused or not supported?';
		priority: 20;
		yourself
]

{ #category : 'views' }
GtPdfsCatalogPart >> gtLimitationsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Limitations';
		question: 'Which limitations do the features have that the reader or the writer partly supports, and which code sets each limit?';
		priority: 15;
		items: [self limitations];
		column: 'Feature'
			text: [:each | each key key]
			width: 260;
		column: 'Side'
			text: [:each | each value key sideName]
			width: 60;
		column: 'Limitation' text: [:each | each value value text];
		column: 'Sources'
			text: [:each | each value value sourcesText]
			width: 300;
		send: [:each | each value value]
]

{ #category : 'views' }
GtPdfsCatalogPart >> gtSummaryFor: aView [
	<gtView>
	| view sideNames |
	sideNames := ' / '
				join: (self sides collect: [:each | each sideName asLowercase]).
	view := (aView columnedList)
				title: 'Summary';
				question: 'How many features of each part does gt4pdf support, per status? Each status cell gives the count for the '
							, sideNames , '.';
				priority: 5;
				items: [self summaryParts];
				column: 'Part'
					text: [:each | each label]
					width: 260;
				column: 'Features'
					text: [:each | each featureCount printString]
					width: 70.
	GtPdfsSupportStatus statusClasses do: 
			[:status |
			view
				column: status label
				text: 
					[:each |
					' / ' join: (self sides
								collect: [:side | (each countOf: status on: side) printString])]
				width: 150].
	^view
]

{ #category : 'views' }
GtPdfsCatalogPart >> gtSupportFor: aView [
	<gtView>
	| view |
	view := (aView columnedTree)
				title: 'Support';
				question: 'Which parts of the PDF specification do the gt4pdf reader and writer support, part by part, with which limitations?';
				priority: 10;
				items: [self treeChildren];
				children: [:each | each treeChildren];
				column: 'Specification'
					text: [:each | each treeLabel]
					width: 300.
	self sides do: 
			[:side |
			view
				column: side sideName
				text: [:each | each statusTextOn: side]
				width: 480].
	^view
		column: 'Limitations' text: [:each | each limitationsText];
		column: 'Notes' text: [:each | each notesText];
		yourself
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> label [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsCatalogPart >> limitations [
	"Feature -> (side -> limitation) for every limitation of every feature"
	^self features
		flatCollect: [:feature | feature limitations collect: [:each | feature -> each]]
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
GtPdfsCatalogPart >> sides [
	"The reader and writer support, for my columns"
	^self subclassResponsibility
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
GtPdfsCatalogPart >> summaryParts [
	"The rows of my summary: my parts, then my total"
	^self treeChildren , {self}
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
