"
I make a page label start at the next page.
"
Class {
	#name : 'GtPdfwPageLabelCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'label'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPageLabelCommand class >> label: aPageLabel [
	^self new setLabel: aPageLabel
]

{ #category : 'accessing' }
GtPdfwPageLabelCommand >> description [
	^label description
]

{ #category : 'executing' }
GtPdfwPageLabelCommand >> executeOn: aTarget [
	aTarget executePageLabel: self
]

{ #category : 'accessing' }
GtPdfwPageLabelCommand >> label [
	^label
]

{ #category : 'initialization' }
GtPdfwPageLabelCommand >> setLabel: aPageLabel [
	label := aPageLabel
]
