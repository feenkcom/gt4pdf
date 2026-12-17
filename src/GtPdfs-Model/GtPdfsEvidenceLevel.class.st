"
I am a kind of evidence an example gives of a feature on one side. My subclasses say which census records they accept. Only the levels that compare the feature with an independent reading are checks (isCheck).
"
Class {
	#name : 'GtPdfsEvidenceLevel',
	#superclass : 'Object',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'evidence' }
GtPdfsEvidenceLevel >> accepts: aRecord of: aFeature in: aCensus [
	^self subclassResponsibility
]

{ #category : 'evidence' }
GtPdfsEvidenceLevel >> examplesOf: aFeature on: aSideSupport in: aCensus [
	"The examples, most focused first, with a record that uses the feature and that I accept, for the features I verify"
	^(self verifies: aFeature)
		ifTrue: 
			[(aCensus examplesUsing: aFeature on: aSideSupport) select: 
					[:example |
					(aSideSupport recordsOf: example) anySatisfy: 
							[:record |
							(self accepts: record of: aFeature in: aCensus)
								and: [aFeature isUsedBy: record usage]]]]
		ifFalse: [#()]
]

{ #category : 'testing' }
GtPdfsEvidenceLevel >> isCheck [
	"Whether an example of this level checks the feature, beyond using it"
	^false
]

{ #category : 'accessing' }
GtPdfsEvidenceLevel >> label [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfsEvidenceLevel >> printOn: aStream [
	aStream nextPutAll: self label
]

{ #category : 'testing' }
GtPdfsEvidenceLevel >> verifies: aFeature [
	"A level that is not a check counts every feature the file uses"
	^true
]
