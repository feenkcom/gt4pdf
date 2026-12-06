"
I am the problem of a snippet the export cannot show; a placeholder stands for it.
"
Class {
	#name : 'GtPdfwUnsupportedSnippet',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwUnsupportedSnippet >> statement [
	^'A snippet of the class ' , subject
		, ' is not exported; a placeholder stands for it'
]
