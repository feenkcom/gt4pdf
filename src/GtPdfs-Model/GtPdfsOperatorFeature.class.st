"
I am a content stream operator of Annex A.
"
Class {
	#name : 'GtPdfsOperatorFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'operator'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsOperatorFeature class >> operator: aString [
	^self new setOperator: aString
]

{ #category : 'support' }
GtPdfsOperatorFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfOperator: self
]

{ #category : 'testing' }
GtPdfsOperatorFeature >> isOperator [
	^true
]

{ #category : 'testing' }
GtPdfsOperatorFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesOperator: operator
]

{ #category : 'testing' }
GtPdfsOperatorFeature >> isVerifiedBy: aCheck [
	^aCheck verifiesOperator: operator
]

{ #category : 'census' }
GtPdfsOperatorFeature >> isVerifiedBy: aCheck in: aFileRecord [
	^aCheck verifiesOperator: operator in: aFileRecord
]

{ #category : 'accessing' }
GtPdfsOperatorFeature >> kindName [
	^'operator'
]

{ #category : 'accessing' }
GtPdfsOperatorFeature >> name [
	^operator
]

{ #category : 'accessing' }
GtPdfsOperatorFeature >> operator [
	^operator
]

{ #category : 'initialization' }
GtPdfsOperatorFeature >> setOperator: aString [
	operator := aString
]
