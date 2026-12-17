"
I am the features of the catalog that one document uses, with their status on each side. I am the PDF features view of a read document.
"
Class {
	#name : 'GtPdfsUsedFeatures',
	#superclass : 'Object',
	#instVars : [
		'specification',
		'features'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsUsedFeatures class >> specification: aSpecification usage: aDocumentUsage [
	^self new setSpecification: aSpecification
		features: (aSpecification featuresUsedBy: aDocumentUsage)
]

{ #category : 'accessing' }
GtPdfsUsedFeatures >> features [
	^features
]

{ #category : 'views' }
GtPdfsUsedFeatures >> gtFeaturesFor: aView [
	<gtView>
	^(specification featureListOn: aView items: [features])
		title: 'Features';
		question: 'Which features of the PDF specification does this file use, and how does gt4pdf support them?';
		priority: 5;
		yourself
]

{ #category : 'printing' }
GtPdfsUsedFeatures >> printOn: aStream [
	aStream
		print: features size;
		nextPutAll: ' features used'
]

{ #category : 'initialization' }
GtPdfsUsedFeatures >> setSpecification: aSpecification features: aCollection [
	specification := aSpecification.
	features := aCollection
]
