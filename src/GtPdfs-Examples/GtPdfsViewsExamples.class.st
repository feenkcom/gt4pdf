"
I am the examples of the views of GtPdfs.
"
Class {
	#name : 'GtPdfsViewsExamples',
	#superclass : 'Object',
	#category : 'GtPdfs-Examples',
	#package : 'GtPdfs-Examples'
}

{ #category : 'accessing' }
GtPdfsViewsExamples >> representatives [
	| census specification conformance status filter |
	census := GtPdfsCensusExamples new smallCensus.
	specification := census specification.
	conformance := specification featureAt: 'conformance PDF/A-2b'.
	status := specification writerSupport statusOf: conformance.
	filter := specification featureAt: 'filter LZWDecode'.
	^
	{specification.
	filter section chapter.
	filter section.
	filter.
	specification featureAt: 'area optional content'.
	conformance.
	status.
	status limitations first.
	census.
	GtPdfsCensus specification: specification
		packageNames: GtPdfsCensus examplePackageNames.
	census examples third.
	census evidenceOf: conformance.
	GtPdfsUsedFeatures specification: specification
		usage: census examples third writtenFiles first usage}
]

{ #category : 'accessing' }
GtPdfsViewsExamples >> viewClasses [
	^((#('GtPdfs-Model' 'GtPdfs-Examples')
		flatCollect: [:each | each asPackage definedClasses])
			select: [:each | each methods anySatisfy: [:method | method hasPragmaNamed: #gtView]])
			asSortedCollection: [:a :b | GtPdfiValue string: a name precedes: b name]
]

{ #category : 'examples' }
GtPdfsViewsExamples >> viewClassesCovered [
	"Every class with views has a representative whose views open"
	<gtExample>
	| representatives |
	representatives := self representatives.
	^self viewClasses asArray collect: 
			[:class |
			self assert: (representatives
						anySatisfy: [:each | each class includesBehavior: class])
				description: [class name , ' has no representative'].
			class
				-> (representatives detect: [:each | each class includesBehavior: class])]
]

{ #category : 'examples' }
GtPdfsViewsExamples >> viewsOpen [
	<gtExample>
	| representatives |
	representatives := self representatives.
	representatives do: [:each | self assertObjectPhlowViewsFor: each].
	^representatives
]
