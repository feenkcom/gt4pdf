"
I am the non-zero winding rule (f, W).
"
Class {
	#name : 'GtPdfwNonZeroRule',
	#superclass : 'GtPdfwFillRule',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNonZeroRule >> clipOperator [
	^'W'
]

{ #category : 'printing' }
GtPdfwNonZeroRule >> descriptionPart [
	^''
]

{ #category : 'accessing' }
GtPdfwNonZeroRule >> fillOperator [
	^'f'
]
