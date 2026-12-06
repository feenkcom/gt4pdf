"
I am the clip of a group: a path and its fill rule.
"
Class {
	#name : 'GtPdfwClip',
	#superclass : 'Object',
	#instVars : [
		'path',
		'rule'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwClip class >> path: aPath rule: aFillRule [
	aPath ensurePaintable.
	^self new setPath: aPath rule: aFillRule
]

{ #category : 'accessing' }
GtPdfwClip >> bounds [
	^path bounds
]

{ #category : 'previewing' }
GtPdfwClip >> clipOn: aCanvas during: aBlock [
	aCanvas clip by: (path spartaPathOn: aCanvas) during: aBlock
]

{ #category : 'printing' }
GtPdfwClip >> descriptionPart [
	^' clip ' , path description , rule descriptionPart
]

{ #category : 'accessing' }
GtPdfwClip >> path [
	^path
]

{ #category : 'printing' }
GtPdfwClip >> printOn: aStream [
	aStream nextPutAll: self descriptionPart allButFirst
]

{ #category : 'accessing' }
GtPdfwClip >> rule [
	^rule
]

{ #category : 'initialization' }
GtPdfwClip >> setPath: aPath rule: aFillRule [
	path := aPath.
	rule := aFillRule
]

{ #category : 'writing' }
GtPdfwClip >> writeOn: aPdfTarget [
	"WRITER.md §W6.4: the path, then W (or W*) and n on two lines"
	aPdfTarget writePath: path.
	aPdfTarget writeOperator: rule clipOperator operands: #().
	aPdfTarget writeOperator: 'n' operands: #()
]
