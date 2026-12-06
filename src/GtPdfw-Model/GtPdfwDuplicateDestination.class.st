"
I record that a destination name was defined more than once; the first definition is kept.
"
Class {
	#name : 'GtPdfwDuplicateDestination',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwDuplicateDestination >> statement [
	^'Destination ' , (GtPdfwDescriptionText quoted: subject)
		, ' is defined more than once; the first definition is kept'
]
