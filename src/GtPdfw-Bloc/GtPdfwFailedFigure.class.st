"
I am a figure that could not be made: an error while building, settling or drawing it, a missing or unsupported picture, a failed example, or figures asked of GtPdfwNoFigures directly. I am written as Figure failed: <reason>, counted as failed and never cached, and I usually carry the problem GtPdfwFigureFailed.
"
Class {
	#name : 'GtPdfwFailedFigure',
	#superclass : 'GtPdfwFigureResult',
	#instVars : [
		'reason',
		'problems'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwFailedFigure class >> reason: aString [
	^self new setReason: aString
		problems: {GtPdfwFigureFailed ofElementReason: aString}
]

{ #category : 'instance creation' }
GtPdfwFailedFigure class >> reason: aString problems: aCollection [
	^self new setReason: aString problems: aCollection asArray
]

{ #category : 'counting' }
GtPdfwFailedFigure >> addTo: aFigureCounts [
	aFigureCounts addFailed
]

{ #category : 'flow' }
GtPdfwFailedFigure >> blocksWithCaption: aCollectionOfRuns style: aStyle [
	"WRITER.md §W11.7: a placeholder Figure failed: <description>"
	^
	{GtPdfwPlaceholderBlock runs: 
			{GtPdfwTextRun string: 'Figure failed: ' , reason
				style: aStyle placeholderStyle}}
]

{ #category : 'views' }
GtPdfwFailedFigure >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'Why does a placeholder stand for this figure, and which problems were recorded?';
		priority: 20;
		items: 
				[{'reason' -> reason} , (problems collect: [:each | 'problem' -> each])];
		column: 'Property'
			text: [:each | each key]
			width: 120;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'testing' }
GtPdfwFailedFigure >> isCacheable [
	^false
]

{ #category : 'testing' }
GtPdfwFailedFigure >> isFailed [
	^true
]

{ #category : 'testing' }
GtPdfwFailedFigure >> isVector [
	^false
]

{ #category : 'printing' }
GtPdfwFailedFigure >> printOn: aStream [
	aStream
		nextPutAll: 'failed figure: ';
		nextPutAll: reason
]

{ #category : 'accessing' }
GtPdfwFailedFigure >> problems [
	^problems
]

{ #category : 'accessing' }
GtPdfwFailedFigure >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfwFailedFigure >> setReason: aString problems: anArray [
	reason := aString.
	problems := anArray
]

{ #category : 'copying' }
GtPdfwFailedFigure >> withCommandOrigin: anOrigin [
	^self
]

{ #category : 'copying' }
GtPdfwFailedFigure >> withProblems: aCollection [
	^GtPdfwFailedFigure reason: reason
		problems: problems , aCollection asArray
]
