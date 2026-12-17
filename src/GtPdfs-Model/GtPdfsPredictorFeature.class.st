"
I am a family of predictors of the LZW and Flate filters: TIFF or PNG, with the /Predictor values of the family.
"
Class {
	#name : 'GtPdfsPredictorFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'family',
		'values'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsPredictorFeature class >> family: aString values: anArray [
	^self new setFamily: aString values: anArray
]

{ #category : 'support' }
GtPdfsPredictorFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfPredictor: self
]

{ #category : 'accessing' }
GtPdfsPredictorFeature >> family [
	^family
]

{ #category : 'testing' }
GtPdfsPredictorFeature >> isUsedBy: aDocumentUsage [
	^values anySatisfy: [:each | aDocumentUsage usesPredictor: each]
]

{ #category : 'accessing' }
GtPdfsPredictorFeature >> kindName [
	^'predictor'
]

{ #category : 'accessing' }
GtPdfsPredictorFeature >> name [
	^values size = 1
		ifTrue: [family , ' (' , values first printString , ')']
		ifFalse: 
			[family , ' (' , values first printString , ' to '
				, values last printString , ')']
]

{ #category : 'initialization' }
GtPdfsPredictorFeature >> setFamily: aString values: anArray [
	family := aString.
	values := anArray asArray
]

{ #category : 'accessing' }
GtPdfsPredictorFeature >> values [
	^values
]
