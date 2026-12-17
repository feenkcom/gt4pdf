"
I am a broad area of the specification kept as one row, such as transparency or interactive forms. Indicator features stand for me: I am partly supported on a side when one of them is.
"
Class {
	#name : 'GtPdfsAreaFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'area',
		'indicatorKeys',
		'indicators'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsAreaFeature class >> area: aString indicatorKeys: aCollection [
	^self new setArea: aString indicatorKeys: aCollection
]

{ #category : 'support' }
GtPdfsAreaFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfArea: self
]

{ #category : 'views' }
GtPdfsAreaFeature >> gtIndicatorsFor: aView [
	<gtView>
	^(section featureListOn: aView items: [indicators])
		title: 'Indicators';
		question: 'Which features of the area decide its status: the area is partly supported on a side when one of them is supported there?';
		priority: 8;
		yourself
]

{ #category : 'accessing' }
GtPdfsAreaFeature >> indicators [
	^indicators
]

{ #category : 'testing' }
GtPdfsAreaFeature >> isUsedBy: aDocumentUsage [
	^indicators anySatisfy: [:each | each isUsedBy: aDocumentUsage]
]

{ #category : 'accessing' }
GtPdfsAreaFeature >> kindName [
	^'area'
]

{ #category : 'accessing' }
GtPdfsAreaFeature >> name [
	^area
]

{ #category : 'initialization' }
GtPdfsAreaFeature >> resolveIn: aSpecification [
	indicators := indicatorKeys
				collect: [:each | aSpecification featureAt: each]
]

{ #category : 'initialization' }
GtPdfsAreaFeature >> setArea: aString indicatorKeys: aCollection [
	area := aString.
	indicatorKeys := aCollection asArray.
	indicators := #()
]
