"
I end the current page; the page and the objects first used on it are written then.
"
Class {
	#name : 'GtPdfwEndPageCommand',
	#superclass : 'GtPdfwCommand',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwEndPageCommand >> description [
	^'end page'
]

{ #category : 'executing' }
GtPdfwEndPageCommand >> executeOn: aTarget [
	aTarget executeEndPage: self
]

{ #category : 'testing' }
GtPdfwEndPageCommand >> isEndPage [
	^true
]
