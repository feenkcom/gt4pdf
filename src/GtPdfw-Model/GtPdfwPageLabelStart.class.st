"
I am a page label and the page index from which it applies.
"
Class {
	#name : 'GtPdfwPageLabelStart',
	#superclass : 'Object',
	#instVars : [
		'pageIndex',
		'label'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPageLabelStart class >> pageIndex: anInteger label: aPageLabel [
	^self new setPageIndex: anInteger label: aPageLabel
]

{ #category : 'writing' }
GtPdfwPageLabelStart >> addTo: aNumsArray [
	"WRITER.md §W5.8: page indexes in /Nums are 0-based"
	aNumsArray
		add: (GtPdfwInteger value: pageIndex - 1);
		add: label dictionary
]

{ #category : 'accessing' }
GtPdfwPageLabelStart >> label [
	^label
]

{ #category : 'accessing' }
GtPdfwPageLabelStart >> pageIndex [
	^pageIndex
]

{ #category : 'printing' }
GtPdfwPageLabelStart >> printOn: aStream [
	aStream
		nextPutAll: label description;
		nextPutAll: ' from page ';
		print: pageIndex
]

{ #category : 'initialization' }
GtPdfwPageLabelStart >> setPageIndex: anInteger label: aPageLabel [
	pageIndex := anInteger.
	label := aPageLabel
]

{ #category : 'accessing' }
GtPdfwPageLabelStart >> textOfPageIndex: anInteger [
	^label textOfPageIndex: anInteger - pageIndex + 1
]
