"
I am a placeholder: inline runs in a thin box, standing for something that is not exported.
"
Class {
	#name : 'GtPdfwPlaceholderBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'runs'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPlaceholderBlock class >> runs: aCollection [
	^self new setRuns: aCollection asArray
]

{ #category : 'layout' }
GtPdfwPlaceholderBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addPlaceholder: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwPlaceholderBlock >> kindName [
	^'placeholder'
]

{ #category : 'accessing' }
GtPdfwPlaceholderBlock >> runs [
	^runs
]

{ #category : 'initialization' }
GtPdfwPlaceholderBlock >> setRuns: anArray [
	runs := anArray
]

{ #category : 'accessing' }
GtPdfwPlaceholderBlock >> summaryText [
	^GtPdfwDescriptionText quoted: (self shortened: self text)
]

{ #category : 'accessing' }
GtPdfwPlaceholderBlock >> text [
	^self textOfRuns: runs
]
