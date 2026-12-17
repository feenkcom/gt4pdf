"
I am a supported feature with limitations, each with the methods that set it.
"
Class {
	#name : 'GtPdfsPartlySupported',
	#superclass : 'GtPdfsSupportStatus',
	#instVars : [
		'limitations'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsPartlySupported class >> label [
	^'partly supported'
]

{ #category : 'instance creation' }
GtPdfsPartlySupported class >> source: aCodeReference limitations: aCollection [
	^self sources: (Array with: aCodeReference) limitations: aCollection
]

{ #category : 'instance creation' }
GtPdfsPartlySupported class >> sources: aCollection limitations: aLimitationCollection [
	^self new setSources: aCollection limitations: aLimitationCollection
]

{ #category : 'accessing' }
GtPdfsPartlySupported >> color [
	^Color orange darker
]

{ #category : 'testing' }
GtPdfsPartlySupported >> isPartlySupported [
	^true
]

{ #category : 'testing' }
GtPdfsPartlySupported >> isSupported [
	^true
]

{ #category : 'accessing' }
GtPdfsPartlySupported >> limitations [
	^limitations
]

{ #category : 'initialization' }
GtPdfsPartlySupported >> setSources: aCollection limitations: aLimitationCollection [
	self setSources: aCollection.
	limitations := aLimitationCollection asArray
]

{ #category : 'converting' }
GtPdfsPartlySupported >> withLimitations: aCollection [
	^GtPdfsPartlySupported sources: sources
		limitations: limitations , aCollection asArray
]
