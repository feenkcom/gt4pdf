"
I turn the transformation pushes of the recording canvas into groups with their matrix.
"
Class {
	#name : 'GtPdfwSpartaTransformationBuilder',
	#superclass : 'SpartaTransformationBuilder',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'accessing' }
GtPdfwSpartaTransformationBuilder >> current [
	^canvas currentSpartaMatrix
]

{ #category : 'transforming' }
GtPdfwSpartaTransformationBuilder >> pop: aSpartaTransformation [
	canvas pop
]

{ #category : 'transforming' }
GtPdfwSpartaTransformationBuilder >> push: aSpartaTransformation [
	"WRITER.md §W11.8: a transformation push opens a group with its matrix"
	canvas pushMatrix: (canvas matrixOf: aSpartaTransformation asMatrix)
]
