"
I am a chapter of the PDF specification: a number, a short title of our own and my sections.
"
Class {
	#name : 'GtPdfsChapter',
	#superclass : 'GtPdfsCatalogPart',
	#instVars : [
		'number',
		'title',
		'sections',
		'specification'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsChapter class >> number: aString title: aTitleString sections: aCollection [
	^self new setNumber: aString title: aTitleString sections: aCollection
]

{ #category : 'accessing' }
GtPdfsChapter >> features [
	^sections flatCollect: [:each | each features]
]

{ #category : 'accessing' }
GtPdfsChapter >> label [
	^number , ' ' , title
]

{ #category : 'accessing' }
GtPdfsChapter >> number [
	^number
]

{ #category : 'accessing' }
GtPdfsChapter >> sections [
	^sections
]

{ #category : 'initialization' }
GtPdfsChapter >> setNumber: aString title: aTitleString sections: aCollection [
	number := aString.
	title := aTitleString.
	sections := aCollection asArray.
	sections do: [:each | each setChapter: self]
]

{ #category : 'initialization' }
GtPdfsChapter >> setSpecification: aSpecification [
	specification := aSpecification
]

{ #category : 'accessing' }
GtPdfsChapter >> sides [
	^specification sides
]

{ #category : 'accessing' }
GtPdfsChapter >> specification [
	^specification
]

{ #category : 'accessing' }
GtPdfsChapter >> title [
	^title
]

{ #category : 'accessing' }
GtPdfsChapter >> treeChildren [
	^sections
]
