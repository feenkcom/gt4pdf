"
I am a code block: lines, each an array of inline runs, never cut at spaces, on a gray background with a padding.
"
Class {
	#name : 'GtPdfwCodeBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'lines'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwCodeBlock class >> lines: aCollection [
	"Each line is a collection of inline runs"
	^self new setLines: (aCollection collect: [:each | each asArray]) asArray
]

{ #category : 'layout' }
GtPdfwCodeBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addCode: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwCodeBlock >> kindName [
	^'code'
]

{ #category : 'accessing' }
GtPdfwCodeBlock >> lines [
	^lines
]

{ #category : 'initialization' }
GtPdfwCodeBlock >> setLines: anArray [
	lines := anArray
]

{ #category : 'accessing' }
GtPdfwCodeBlock >> summaryText [
	^lines size printString , ' lines' , (lines isEmpty
				ifTrue: ['']
				ifFalse: 
					[' ' , (GtPdfwDescriptionText
								quoted: (self shortened: (self textOfRuns: lines first)))])
]
