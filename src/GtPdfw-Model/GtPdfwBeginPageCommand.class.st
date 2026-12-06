"
I begin a page of a given size.
"
Class {
	#name : 'GtPdfwBeginPageCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'pageSize'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwBeginPageCommand class >> pageSize: aPageSize [
	^self new setPageSize: aPageSize
]

{ #category : 'accessing' }
GtPdfwBeginPageCommand >> description [
	^'begin page '
		, (GtPdfwDescriptionText reals: 
					{pageSize width.
					pageSize height})
]

{ #category : 'executing' }
GtPdfwBeginPageCommand >> executeOn: aTarget [
	aTarget executeBeginPage: self
]

{ #category : 'testing' }
GtPdfwBeginPageCommand >> isBeginPage [
	^true
]

{ #category : 'accessing' }
GtPdfwBeginPageCommand >> pageSize [
	^pageSize
]

{ #category : 'initialization' }
GtPdfwBeginPageCommand >> setPageSize: aPageSize [
	pageSize := aPageSize
]
