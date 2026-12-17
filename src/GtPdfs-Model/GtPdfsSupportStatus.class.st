"
I am the support of a feature on one side, reader or writer. I say where the code decides it (sources, sorted GtPdfsCodeReferences) and which limitations apply.
"
Class {
	#name : 'GtPdfsSupportStatus',
	#superclass : 'Object',
	#instVars : [
		'sources'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsSupportStatus class >> label [
	^self subclassResponsibility
]

{ #category : 'instance creation' }
GtPdfsSupportStatus class >> source: aCodeReference [
	^self sources: (Array with: aCodeReference)
]

{ #category : 'instance creation' }
GtPdfsSupportStatus class >> sources: aCollection [
	^self new setSources: aCollection
]

{ #category : 'accessing' }
GtPdfsSupportStatus class >> statusClasses [
	"In the order of the columns of the summary"
	^
	{GtPdfsSupported.
	GtPdfsPartlySupported.
	GtPdfsKeptAsData.
	GtPdfsReportedUnsupported.
	GtPdfsRefused.
	GtPdfsNotSupported}
]

{ #category : 'accessing' }
GtPdfsSupportStatus >> color [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsSupportStatus >> coloredLabel [
	^self label asRopedText foreground: self color
]

{ #category : 'views' }
GtPdfsSupportStatus >> gtLimitationsFor: aView [
	<gtView>
	self limitations isEmpty ifTrue: [^aView empty].
	^(aView columnedList)
		title: 'Limitations';
		question: 'What does this status leave out, and which code sets each limit?';
		priority: 5;
		items: [self limitations];
		column: 'Limitation' text: [:each | each text];
		column: 'Sources'
			text: [:each | each sourcesText]
			width: 300;
		send: [:each | each]
]

{ #category : 'views' }
GtPdfsSupportStatus >> gtSourcesFor: aView [
	<gtView>
	^(aView list)
		title: 'Sources';
		question: 'Which code gives the feature this status?';
		priority: 10;
		items: [sources];
		itemText: [:each | each description];
		send: [:each | each spawnTarget]
]

{ #category : 'testing' }
GtPdfsSupportStatus >> isGap [
	^true
]

{ #category : 'testing' }
GtPdfsSupportStatus >> isPartlySupported [
	^false
]

{ #category : 'testing' }
GtPdfsSupportStatus >> isRefused [
	^false
]

{ #category : 'testing' }
GtPdfsSupportStatus >> isSupported [
	^false
]

{ #category : 'accessing' }
GtPdfsSupportStatus >> label [
	^self class label
]

{ #category : 'accessing' }
GtPdfsSupportStatus >> limitations [
	^#()
]

{ #category : 'printing' }
GtPdfsSupportStatus >> printOn: aStream [
	aStream
		nextPutAll: self label;
		nextPutAll: ' (';
		nextPutAll: self sourcesText;
		nextPut: $)
]

{ #category : 'initialization' }
GtPdfsSupportStatus >> setSources: aCollection [
	sources := GtPdfsCodeReference sorted: aCollection
]

{ #category : 'accessing' }
GtPdfsSupportStatus >> sources [
	^sources
]

{ #category : 'accessing' }
GtPdfsSupportStatus >> sourcesText [
	^sources isEmpty
		ifTrue: ['none']
		ifFalse: [', ' join: (sources collect: [:each | each description])]
]

{ #category : 'converting' }
GtPdfsSupportStatus >> withLimitations: aCollection [
	^self
]
