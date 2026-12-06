"
I am the vertical extent of a quote on the page being laid out, from which its bar is drawn when the page is closed.
"
Class {
	#name : 'GtPdfwQuoteExtent',
	#superclass : 'Object',
	#instVars : [
		'bar',
		'top',
		'bottom'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwQuoteExtent class >> bar: aQuoteBar top: aTop bottom: aBottom [
	^self new setBar: aQuoteBar top: aTop bottom: aBottom
]

{ #category : 'accessing' }
GtPdfwQuoteExtent >> bar [
	^bar
]

{ #category : 'placing' }
GtPdfwQuoteExtent >> boxIn: aLayout [
	"WRITER.md §W8.1: the bar's left edge at the quote's left edge, over the quote's height on this page"
	| rectangle |
	rectangle := aLayout
				rectangleLeft: bar left
				top: top
				width: aLayout style quoteBarWidth
				height: bottom - top.
	^GtPdfwLayoutBox
		block: bar block
		lineIndex: 0
		rectangle: rectangle
		commands: 
			{(GtPdfwFillCommand
				path: (GtPdfwPath rectangle: rectangle)
				color: aLayout style quoteBarColor
				rule: GtPdfwNonZeroRule new)
					withOrigin: (bar block origin forBlock: bar block line: 0)}
]

{ #category : 'building' }
GtPdfwQuoteExtent >> includeTop: aTop bottom: aBottom [
	top := top min: aTop.
	bottom := bottom max: aBottom
]

{ #category : 'printing' }
GtPdfwQuoteExtent >> printOn: aStream [
	aStream print: bar
]

{ #category : 'initialization' }
GtPdfwQuoteExtent >> setBar: aQuoteBar top: aTop bottom: aBottom [
	bar := aQuoteBar.
	top := aTop.
	bottom := aBottom
]
