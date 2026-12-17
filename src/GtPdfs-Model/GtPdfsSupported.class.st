"
I am a supported feature.
"
Class {
	#name : 'GtPdfsSupported',
	#superclass : 'GtPdfsSupportStatus',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsSupported class >> label [
	^'supported'
]

{ #category : 'accessing' }
GtPdfsSupported >> color [
	^Color green muchDarker
]

{ #category : 'testing' }
GtPdfsSupported >> isGap [
	^false
]

{ #category : 'testing' }
GtPdfsSupported >> isSupported [
	^true
]

{ #category : 'converting' }
GtPdfsSupported >> withLimitations: aCollection [
	^aCollection isEmpty
		ifTrue: [self]
		ifFalse: [GtPdfsPartlySupported sources: sources limitations: aCollection]
]
