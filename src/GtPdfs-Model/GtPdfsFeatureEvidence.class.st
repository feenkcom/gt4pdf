"
I am the evidence a census collected of one feature, on every side.
"
Class {
	#name : 'GtPdfsFeatureEvidence',
	#superclass : 'Object',
	#instVars : [
		'feature',
		'evidences'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsFeatureEvidence class >> feature: aFeature census: aCensus [
	^self new setFeature: aFeature
		evidences: (aCensus specification sides
				collect: [:each | GtPdfsEvidence feature: aFeature side: each census: aCensus])
]

{ #category : 'accessing' }
GtPdfsFeatureEvidence >> entries [
	"Side, evidence level and example, for the views"
	^evidences flatCollect: 
			[:evidence |
			evidence entries collect: 
					[:each |
					
					{evidence side.
					each key.
					each value}]]
]

{ #category : 'accessing' }
GtPdfsFeatureEvidence >> evidenceOn: aSideSupport [
	^evidences detect: [:each | each side == aSideSupport]
]

{ #category : 'accessing' }
GtPdfsFeatureEvidence >> evidences [
	^evidences
]

{ #category : 'accessing' }
GtPdfsFeatureEvidence >> feature [
	^feature
]

{ #category : 'views' }
GtPdfsFeatureEvidence >> gtExamplesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Examples';
		question: 'Which examples give evidence of this feature, per side and level, the examples about it first?';
		priority: 5;
		items: [self entries];
		column: 'Side'
			text: [:each | each first sideName]
			width: 60;
		column: 'Evidence'
			text: [:each | each second label]
			width: 180;
		column: 'Example' text: [:each | each third name];
		column: 'Outcome'
			text: [:each | each third outcomeDescription]
			width: 70;
		send: [:each | each third]
]

{ #category : 'views' }
GtPdfsFeatureEvidence >> gtFeatureFor: aView [
	<gtView>
	^(aView forward)
		title: 'Feature';
		question: 'How do the reader and the writer support this feature?';
		priority: 10;
		object: [feature];
		view: #gtStatusFor:
]

{ #category : 'printing' }
GtPdfsFeatureEvidence >> printOn: aStream [
	aStream
		nextPutAll: 'Evidence of ';
		nextPutAll: feature key
]

{ #category : 'initialization' }
GtPdfsFeatureEvidence >> setFeature: aFeature evidences: aCollection [
	feature := aFeature.
	evidences := aCollection asArray
]
