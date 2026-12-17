"
I am a kind of explicit destination, such as XYZ or Fit.
"
Class {
	#name : 'GtPdfsDestinationFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'destinationType'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsDestinationFeature class >> destinationType: aString [
	^self new setDestinationType: aString
]

{ #category : 'support' }
GtPdfsDestinationFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfDestination: self
]

{ #category : 'accessing' }
GtPdfsDestinationFeature >> destinationType [
	^destinationType
]

{ #category : 'testing' }
GtPdfsDestinationFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesDestinationType: destinationType
]

{ #category : 'accessing' }
GtPdfsDestinationFeature >> kindName [
	^'destination'
]

{ #category : 'accessing' }
GtPdfsDestinationFeature >> name [
	^destinationType
]

{ #category : 'accessing' }
GtPdfsDestinationFeature >> pdfNames [
	^Array with: destinationType
]

{ #category : 'initialization' }
GtPdfsDestinationFeature >> setDestinationType: aString [
	destinationType := aString
]
