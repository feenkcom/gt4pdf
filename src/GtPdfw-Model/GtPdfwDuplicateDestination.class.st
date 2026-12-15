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
	"Repeats count the later definitions"
	^'A later definition of destination '
		, (GtPdfwDescriptionText quoted: subject)
			, ' is ignored; the first definition is kept'
]
