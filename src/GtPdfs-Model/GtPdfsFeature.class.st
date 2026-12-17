"
I am a feature of the PDF specification. My subclasses know how to find themselves in a GtPdfsDocumentUsage (isUsedBy:) and which question to ask a side support (derivedStatusOn:). I hold the status each side of the specification computed for me (statusOn:).
"
Class {
	#name : 'GtPdfsFeature',
	#superclass : 'Object',
	#instVars : [
		'section',
		'statuses'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'census' }
GtPdfsFeature >> censusTargetIn: aCensus [
	^aCensus evidenceOf: self
]

{ #category : 'accessing' }
GtPdfsFeature >> codeReferences [
	^statuses flatCollect: 
			[:each |
			each value sources
				, (each value limitations flatCollect: [:limitation | limitation sources])]
]

{ #category : 'support' }
GtPdfsFeature >> derivedStatusOn: aSideSupport [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsFeature >> entryKeys [
	^#()
]

{ #category : 'accessing' }
GtPdfsFeature >> evidenceTextOf: anEvidenceLevel on: aSideSupport in: aCensus [
	^(((aCensus evidenceOf: self) evidenceOn: aSideSupport)
		examplesAtLevel: anEvidenceLevel class) size
		printString
]

{ #category : 'views' }
GtPdfsFeature >> gtLimitationsFor: aView [
	<gtView>
	self limitations isEmpty ifTrue: [^aView empty].
	^(aView columnedList)
		title: 'Limitations';
		question: 'What do the reader and the writer not support of this feature, and which code sets the limit?';
		priority: 10;
		items: [self limitations];
		column: 'Side'
			text: [:each | each key sideName]
			width: 60;
		column: 'Limitation' text: [:each | each value text];
		column: 'Sources'
			text: [:each | each value sourcesText]
			width: 260;
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfsFeature >> gtSourcesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Sources';
		question: 'Which code gives this feature its status and its limitations, on each side?';
		priority: 15;
		items: [self sourceRows];
		column: 'Side'
			text: [:each | each first sideName]
			width: 60;
		column: 'Gives'
			text: [:each | each second]
			width: 260;
		column: 'Source' text: [:each | each third description];
		send: [:each | each third spawnTarget]
]

{ #category : 'views' }
GtPdfsFeature >> gtStatusFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Chapter' -> section chapter.
			'Section' -> section.
			'Kind' -> self kindName}
					, (statuses collect: [:each | each key sideName -> each value])]
		on: aView
		title: 'Status'
		priority: 5)
		question: 'In which chapter and section is this feature, how do the reader and the writer support it, and which code says so?';
		yourself
]

{ #category : 'initialization' }
GtPdfsFeature >> initialize [
	super initialize.
	statuses := #()
]

{ #category : 'testing' }
GtPdfsFeature >> isFilter [
	^false
]

{ #category : 'testing' }
GtPdfsFeature >> isGap [
	^statuses anySatisfy: [:each | each value isGap]
]

{ #category : 'testing' }
GtPdfsFeature >> isOperator [
	^false
]

{ #category : 'testing' }
GtPdfsFeature >> isUsedBy: aDocumentUsage [
	^self subclassResponsibility
]

{ #category : 'testing' }
GtPdfsFeature >> isVerifiedBy: aCheck [
	"Whether the check compares this feature, beyond the file using it"
	^false
]

{ #category : 'census' }
GtPdfsFeature >> isVerifiedBy: aCheck in: aFileRecord [
	"Whether the check verifies me in that file"
	^self isVerifiedBy: aCheck
]

{ #category : 'accessing' }
GtPdfsFeature >> key [
	^self kindName , ' ' , self name
]

{ #category : 'accessing' }
GtPdfsFeature >> kindName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsFeature >> limitations [
	"Side -> limitation pairs"
	^statuses flatCollect: 
			[:each |
			each value limitations collect: [:limitation | each key -> limitation]]
]

{ #category : 'accessing' }
GtPdfsFeature >> limitationsText [
	^'; ' join: (self limitations
				collect: [:each | each key sideName , ': ' , each value text])
]

{ #category : 'accessing' }
GtPdfsFeature >> name [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsFeature >> notesText [
	^''
]

{ #category : 'accessing' }
GtPdfsFeature >> pdfNames [
	"The PDF names this feature stands for; the catalog must know every name the writer writes"
	^#()
]

{ #category : 'printing' }
GtPdfsFeature >> printOn: aStream [
	aStream nextPutAll: self key
]

{ #category : 'initialization' }
GtPdfsFeature >> resolveIn: aSpecification [
	
]

{ #category : 'accessing' }
GtPdfsFeature >> section [
	^section
]

{ #category : 'initialization' }
GtPdfsFeature >> setSection: aSection [
	section := aSection
]

{ #category : 'initialization' }
GtPdfsFeature >> setStatuses: aCollection [
	"Side -> status pairs, in the order of the sides of the specification"
	statuses := aCollection asArray
]

{ #category : 'accessing' }
GtPdfsFeature >> sourceRows [
	"Side, what the code gives and the code reference, for each source of my statuses and of their limitations"
	^statuses flatCollect: 
			[:each |
			(each value sources collect: 
					[:source |
					
					{each key.
					each value label.
					source}])
				, (each value limitations flatCollect: 
							[:limitation |
							limitation sources collect: 
									[:source |
									
									{each key.
									'limit: ' , limitation text.
									source}]])]
]

{ #category : 'accessing' }
GtPdfsFeature >> statusOn: aSideSupport [
	^(statuses detect: [:each | each key == aSideSupport]
		ifNone: [self error: 'no status on the side ' , aSideSupport sideName])
			value
]

{ #category : 'accessing' }
GtPdfsFeature >> statusTextOn: aSideSupport [
	^(self statusOn: aSideSupport) coloredLabel
]

{ #category : 'accessing' }
GtPdfsFeature >> supportedTextOn: aSideSupport [
	^self statusTextOn: aSideSupport
]

{ #category : 'accessing' }
GtPdfsFeature >> treeChildren [
	^#()
]

{ #category : 'accessing' }
GtPdfsFeature >> treeLabel [
	^self key
]

{ #category : 'accessing' }
GtPdfsFeature >> typeNames [
	"The dictionary types the feature belongs to"
	^#()
]
