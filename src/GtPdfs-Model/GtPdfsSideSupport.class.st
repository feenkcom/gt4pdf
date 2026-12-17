"
I am the support of one side of gt4pdf. I derive the status of a feature from the code (derivedStatusOf:), unless a status is declared for it, keep every method that justifies it, and attach the declared limitations, which make the feature partly supported. I also name the evidence levels of my side.
"
Class {
	#name : 'GtPdfsSideSupport',
	#superclass : 'Object',
	#instVars : [
		'declaredStatuses',
		'limitations'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsSideSupport class >> nonModelClasses [
	"The classes that use dictionary keys without interpreting a type: they are not type models"
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsSideSupport class >> nonModelMethods [
	"The methods of a class modelled by some of its methods that use dictionary keys without interpreting a type"
	^self subclassResponsibility
]

{ #category : 'declaring' }
GtPdfsSideSupport >> classNamed: aClassName [
	^GtPdfsClassReference named: aClassName
]

{ #category : 'declaring' }
GtPdfsSideSupport >> classSideMethod: aClassName selector: aSelector [
	^GtPdfsMethodReference classSideOf: aClassName selector: aSelector
]

{ #category : 'declaring' }
GtPdfsSideSupport >> declare: aFeatureKey as: aStatus [
	declaredStatuses at: aFeatureKey put: aStatus
]

{ #category : 'initialization' }
GtPdfsSideSupport >> declareLimitations [
	self subclassResponsibility
]

{ #category : 'initialization' }
GtPdfsSideSupport >> declareStatuses [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsSideSupport >> declaredCodeReferences [
	^(declaredStatuses values flatCollect: [:each | each sources])
		, (limitations values
				flatCollect: [:each | each flatCollect: [:limitation | limitation sources]])
			, self class nonModelClasses
]

{ #category : 'accessing' }
GtPdfsSideSupport >> declaredKeys [
	^(declaredStatuses keys , limitations keys) asSet
]

{ #category : 'accessing' }
GtPdfsSideSupport >> declaredLimitations [
	"Feature key -> the limitations declared for it"
	^limitations
]

{ #category : 'support' }
GtPdfsSideSupport >> derivedStatusOf: aFeature [
	^(declaredStatuses at: aFeature key
		ifAbsent: [aFeature derivedStatusOn: self])
			withLimitations: (limitations at: aFeature key ifAbsent: [#()])
]

{ #category : 'census' }
GtPdfsSideSupport >> evidenceLevels [
	"The kinds of evidence a census collects for a feature on this side, in the order of the views"
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> fallbackStatus [
	"The status of a name that the code does not use"
	^self subclassResponsibility
]

{ #category : 'initialization' }
GtPdfsSideSupport >> initialize [
	super initialize.
	declaredStatuses := Dictionary new.
	limitations := Dictionary new.
	self
		declareStatuses;
		declareLimitations
]

{ #category : 'declaring' }
GtPdfsSideSupport >> limit: aFeatureKey to: aString in: aCodeReference [
	self
		limit: aFeatureKey
		to: aString
		inAll: (Array with: aCodeReference)
]

{ #category : 'declaring' }
GtPdfsSideSupport >> limit: aFeatureKey to: aString inAll: aCollection [
	(limitations at: aFeatureKey ifAbsentPut: [OrderedCollection new])
		add: (GtPdfsLimitation text: aString sources: aCollection)
]

{ #category : 'declaring' }
GtPdfsSideSupport >> method: aClassName selector: aSelector [
	^GtPdfsMethodReference className: aClassName selector: aSelector
]

{ #category : 'support' }
GtPdfsSideSupport >> methodsOf: aString in: aDictionary [
	^(aDictionary at: aString ifAbsent: [#()]) asArray
]

{ #category : 'support' }
GtPdfsSideSupport >> methodsOf: aString in: aDictionary inType: aTypeName [
	"The methods of the model of the type that use the name"
	| models |
	models := self typeModels at: aTypeName ifAbsent: [#()].
	^(self methodsOf: aString in: aDictionary)
		select: [:method | models anySatisfy: [:each | each includesMethod: method]]
]

{ #category : 'census' }
GtPdfsSideSupport >> recordsOf: aCensusExample [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsSideSupport >> sideName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsSideSupport >> statusOf: aFeature [
	^aFeature statusOn: self
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfArea: anAreaFeature [
	"An area is partly supported when one of its indicator features is supported, with the supported ones as its limitation; otherwise it has the fallback status"
	| supported sources |
	supported := anAreaFeature indicators
				select: [:each | (self derivedStatusOf: each) isSupported].
	sources := supported
				flatCollect: [:each | (self derivedStatusOf: each) sources].
	^supported isEmpty
		ifTrue: [self fallbackStatus]
		ifFalse: 
			[GtPdfsPartlySupported sources: sources
				limitations: 
					{GtPdfsLimitation
						text: 'only ' , (', ' join: (supported collect: [:each | each name]))
						sources: sources}]
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfColorSpace: aColorSpaceFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfConformance: aConformanceFeature [
	^self fallbackStatus
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfDestination: aDestinationFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfEntry: anEntryFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfFileStructure: aFileStructureFeature [
	^self fallbackStatus
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfFilter: aFilterFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfMethods: aCollection [
	"Supported by all the methods found, or the fallback status when none is found"
	^aCollection isEmpty
		ifTrue: [self fallbackStatus]
		ifFalse: 
			[GtPdfsSupported
				sources: (aCollection collect: [:each | GtPdfsMethodReference method: each])]
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfOperator: anOperatorFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfPredictor: aPredictorFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfSubtype: aSubtypeFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfType: aTypeFeature [
	^self subclassResponsibility
]

{ #category : 'support' }
GtPdfsSideSupport >> statusOfValue: aValueFeature [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsSideSupport >> typeModels [
	"Type name -> the code references of the classes and methods that read or write the dictionaries of the type"
	^self subclassResponsibility
]

{ #category : 'checking' }
GtPdfsSideSupport >> unclassifiedMethodsUsing: aCollectionOfKeys [
	"The methods that use one of the keys but that are neither in a type model nor declared as not a model, by class or by method"
	| references |
	references := (self typeModels values flatCollect: [:each | each])
				, self class nonModelClasses , self class nonModelMethods.
	^(((aCollectionOfKeys
		flatCollect: [:each | self methodsOf: each in: self usedKeys]) asSet
		reject: [:method | references anySatisfy: [:each | each includesMethod: method]])
			collect: [:each | each printString])
			asSortedCollection: [:a :b | GtPdfiValue string: a precedes: b]
]

{ #category : 'accessing' }
GtPdfsSideSupport >> usedKeys [
	"Key name -> the methods of my packages that use it as a dictionary key"
	^self subclassResponsibility
]
