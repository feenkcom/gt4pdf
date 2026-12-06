"
I am the problem of a link to a page that exists but is not exported.
"
Class {
	#name : 'GtPdfwPageNotExported',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwPageNotExported class >> title: aTitle database: aDatabaseName originSummary: anOriginSummary [
	^self subject: 
			{aTitle.
			aDatabaseName}
		originSummary: anOriginSummary
]

{ #category : 'accessing' }
GtPdfwPageNotExported >> statement [
	^'The page ' , (GtPdfwDescriptionText quoted: subject first) , ' of '
		, (GtPdfwDescriptionText quoted: subject second)
			, ' is linked to but not exported; its label is shown in gray'
]
