"
I stand for a figure that could not be made (an error while building, settling or drawing, a missing or unsupported picture, figures not exported); I am written as the placeholder Figure failed: <reason>. Not to be confused with the problem GtPdfwFigureFailed, which I usually carry.
"
Class {
	#name : 'GtPdfwFigurePlaceholder',
	#superclass : 'GtPdfwFigureResult',
	#instVars : [
		'reason',
		'problems'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwFigurePlaceholder class >> reason: aString [
	^self new setReason: aString
		problems: {GtPdfwFigureFailed ofElementReason: aString}
]

{ #category : 'instance creation' }
GtPdfwFigurePlaceholder class >> reason: aString problems: aCollection [
	^self new setReason: aString problems: aCollection asArray
]

{ #category : 'counting' }
GtPdfwFigurePlaceholder >> addTo: aFigureCounts [
	aFigureCounts addFailed
]

{ #category : 'flow' }
GtPdfwFigurePlaceholder >> blocksWithCaption: aCollectionOfRuns style: aStyle [
	"WRITER.md §W11.7: a placeholder Figure failed: <description>"
	^
	{GtPdfwPlaceholderBlock runs: 
			{GtPdfwTextRun string: 'Figure failed: ' , reason
				style: aStyle placeholderStyle}}
]

{ #category : 'views' }
GtPdfwFigurePlaceholder >> gtSummaryFor: aView [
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
GtPdfwFigurePlaceholder >> isCacheable [
	^false
]

{ #category : 'testing' }
GtPdfwFigurePlaceholder >> isFailed [
	^true
]

{ #category : 'testing' }
GtPdfwFigurePlaceholder >> isVector [
	^false
]

{ #category : 'printing' }
GtPdfwFigurePlaceholder >> printOn: aStream [
	aStream
		nextPutAll: 'failed figure: ';
		nextPutAll: reason
]

{ #category : 'accessing' }
GtPdfwFigurePlaceholder >> problems [
	^problems
]

{ #category : 'accessing' }
GtPdfwFigurePlaceholder >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfwFigurePlaceholder >> setReason: aString problems: anArray [
	reason := aString.
	problems := anArray
]

{ #category : 'copying' }
GtPdfwFigurePlaceholder >> withCommandOrigin: anOrigin [
	^self
]
