"
I end the page, unless nothing has been placed on it yet.
"
Class {
	#name : 'GtPdfwPageBreakBlock',
	#superclass : 'GtPdfwBlock',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'layout' }
GtPdfwPageBreakBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addPageBreak: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwPageBreakBlock >> kindName [
	^'page break'
]

{ #category : 'accessing' }
GtPdfwPageBreakBlock >> summaryText [
	^''
]
