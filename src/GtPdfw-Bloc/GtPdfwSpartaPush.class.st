"
I am one push of the recording canvas: the matrix it applied and the number of end groups its pop writes.
"
Class {
	#name : 'GtPdfwSpartaPush',
	#superclass : 'Object',
	#instVars : [
		'matrix',
		'groupCount'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwSpartaPush class >> matrix: aMatrix groupCount: anInteger [
	^self new setMatrix: aMatrix groupCount: anInteger
]

{ #category : 'accessing' }
GtPdfwSpartaPush >> groupCount [
	"The end groups its pop writes"
	^groupCount
]

{ #category : 'accessing' }
GtPdfwSpartaPush >> matrix [
	^matrix
]

{ #category : 'initialization' }
GtPdfwSpartaPush >> setMatrix: aMatrix groupCount: anInteger [
	matrix := aMatrix.
	groupCount := anInteger
]
