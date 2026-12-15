"
I am the problem of an annotation that names a class, method or package that does not exist.
"
Class {
	#name : 'GtPdfwUnresolvedCodeReference',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwUnresolvedCodeReference >> statement [
	^'The code ' , subject , ' does not exist'
]
