"
I am the problem of an annotation that names a class or method that does not exist.
"
Class {
	#name : 'GtPdfwMissingCode',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwMissingCode >> statement [
	^'The code ' , subject , ' does not exist'
]
