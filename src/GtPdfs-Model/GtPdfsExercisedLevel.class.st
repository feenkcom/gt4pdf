"
I am the weakest evidence: an example wrote or read a file that uses the feature.
"
Class {
	#name : 'GtPdfsExercisedLevel',
	#superclass : 'GtPdfsEvidenceLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'evidence' }
GtPdfsExercisedLevel >> accepts: aRecord of: aFeature in: aCensus [
	^true
]

{ #category : 'evidence' }
GtPdfsExercisedLevel >> examplesOf: aFeature on: aSideSupport in: aCensus [
	^aCensus examplesUsing: aFeature on: aSideSupport
]

{ #category : 'accessing' }
GtPdfsExercisedLevel >> label [
	^'exercised'
]
