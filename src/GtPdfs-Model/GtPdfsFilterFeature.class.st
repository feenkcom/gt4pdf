"
I am a standard stream filter.
"
Class {
	#name : 'GtPdfsFilterFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'filter'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsFilterFeature class >> filter: aString [
	^self new setFilter: aString
]

{ #category : 'support' }
GtPdfsFilterFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfFilter: self
]

{ #category : 'accessing' }
GtPdfsFilterFeature >> filter [
	^filter
]

{ #category : 'testing' }
GtPdfsFilterFeature >> isFilter [
	^true
]

{ #category : 'testing' }
GtPdfsFilterFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesFilter: filter
]

{ #category : 'census' }
GtPdfsFilterFeature >> isVerifiedBy: aCheck [
	^aCheck verifiesFilter: filter
]

{ #category : 'accessing' }
GtPdfsFilterFeature >> kindName [
	^'filter'
]

{ #category : 'accessing' }
GtPdfsFilterFeature >> name [
	^filter
]

{ #category : 'accessing' }
GtPdfsFilterFeature >> pdfNames [
	^Array with: filter
]

{ #category : 'initialization' }
GtPdfsFilterFeature >> setFilter: aString [
	filter := aString
]
