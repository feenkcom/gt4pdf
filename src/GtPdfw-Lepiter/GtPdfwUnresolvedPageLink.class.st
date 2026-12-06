"
I am the problem of a link to a page that does not exist, or to a database that is not loaded.
"
Class {
	#name : 'GtPdfwUnresolvedPageLink',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwUnresolvedPageLink class >> title: aTitle database: aDatabaseName originSummary: anOriginSummary [
	^self subject: 
			{aTitle.
			aDatabaseName}
		originSummary: anOriginSummary
]

{ #category : 'accessing' }
GtPdfwUnresolvedPageLink >> statement [
	^'The link to ' , (GtPdfwDescriptionText quoted: subject first) , ' in '
		, (GtPdfwDescriptionText quoted: subject second)
			, ' names no page; its label is shown in gray'
]
