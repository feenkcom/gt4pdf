"
I am a memory report whose page parts are measured on sampled pages and scaled by page weights to the whole document. I record how many pages were sampled out of how many, and my Precise view computes the full measurement.
"
Class {
	#name : 'GtPdfiMemoryEstimate',
	#superclass : 'GtPdfiMemoryReport',
	#instVars : [
		'sampledPageCount',
		'pageCount'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMemoryEstimate class >> subject: anObject parts: someParts sampledPageCount: anInteger pageCount: anotherInteger [
	^(self subject: anObject parts: someParts) setSampledPageCount: anInteger
		pageCount: anotherInteger
]

{ #category : 'views' }
GtPdfiMemoryEstimate >> gtPreciseFor: aView [
	<gtView>
	^(aView forward)
		title: 'Precise';
		question: 'How much memory does each part take when every object is measured instead of estimated from sampled pages?';
		priority: 40;
		object: [subject memoryMeasurement];
		view: #gtPartsFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'Measurement'
			tooltip: 'Measure every object, in the background, and inspect the measurement'
			action: 
				[:aButton |
				GtPdfiViewSupport spawn: [subject memoryMeasurement]
					inBackgroundFrom: aButton]
]

{ #category : 'accessing' }
GtPdfiMemoryEstimate >> kindName [
	^'estimate'
]

{ #category : 'accessing' }
GtPdfiMemoryEstimate >> pageCount [
	^pageCount
]

{ #category : 'accessing' }
GtPdfiMemoryEstimate >> sampledPageCount [
	^sampledPageCount
]

{ #category : 'initialization' }
GtPdfiMemoryEstimate >> setSampledPageCount: anInteger pageCount: anotherInteger [
	sampledPageCount := anInteger.
	pageCount := anotherInteger
]

{ #category : 'accessing' }
GtPdfiMemoryEstimate >> summaryItems [
	^super summaryItems , 
			{'Pages sampled'
				-> (sampledPageCount printString , ' of ' , pageCount printString)}
]
