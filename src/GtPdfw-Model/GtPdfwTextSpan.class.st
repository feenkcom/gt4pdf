"
I pair a text run with the link run it is in, for the line breaker.
"
Class {
	#name : 'GtPdfwTextSpan',
	#superclass : 'Object',
	#instVars : [
		'run',
		'link'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTextSpan class >> run: aTextRun link: aLinkRunOrNoLink [
	^self new setRun: aTextRun link: aLinkRunOrNoLink
]

{ #category : 'accessing' }
GtPdfwTextSpan >> link [
	^link
]

{ #category : 'printing' }
GtPdfwTextSpan >> printOn: aStream [
	aStream print: run
]

{ #category : 'accessing' }
GtPdfwTextSpan >> run [
	^run
]

{ #category : 'initialization' }
GtPdfwTextSpan >> setRun: aTextRun link: aLinkRunOrNoLink [
	run := aTextRun.
	link := aLinkRunOrNoLink
]

{ #category : 'accessing' }
GtPdfwTextSpan >> style [
	^run style
]
