"
I record that a link or an outline item refers to a destination name that the document never defines; the link or item stays.
"
Class {
	#name : 'GtPdfwUndefinedDestination',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwUndefinedDestination >> statement [
	^'Destination ' , (GtPdfwDescriptionText quoted: subject)
		, ' is linked to but never defined'
]
