"
I am one segment of a path: I know the operator that writes me and its coordinates.
"
Class {
	#name : 'GtPdfwPathSegment',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwPathSegment >> addToSpartaPath: aPathBuilder [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwPathSegment >> coordinates [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwPathSegment >> description [
	^self coordinates isEmpty
		ifTrue: [self operator]
		ifFalse: 
			[(GtPdfwDescriptionText reals: self coordinates) , ' ' , self operator]
]

{ #category : 'testing' }
GtPdfwPathSegment >> isRectangle [
	^false
]

{ #category : 'writing' }
GtPdfwPathSegment >> operands [
	^self coordinates collect: [:each | GtPdfwReal value: each]
]

{ #category : 'accessing' }
GtPdfwPathSegment >> operator [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwPathSegment >> points [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwPathSegment >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'testing' }
GtPdfwPathSegment >> startsSubpath [
	"PDF 32000-1 §8.5.2: a path starts with m or re; the other operators need a current point"
	^false
]
