"
I am the problems of a writer, a layout or a Lepiter build, one per kind and subject in the order first found, with repeats counted (WRITER.md §W12). I find a repeat through the problem's identifying key, so adding stays linear.
"
Class {
	#name : 'GtPdfwProblemList',
	#superclass : 'Object',
	#instVars : [
		'problems'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'adding' }
GtPdfwProblemList >> add: aProblem [
	"WRITER.md §W12: one problem per kind and subject, repeats counted"
	problems
		at: aProblem identifyingKey
		ifPresent: [:each | each addRepeat]
		ifAbsentPut: [aProblem]
]

{ #category : 'accessing' }
GtPdfwProblemList >> asArray [
	^problems values asArray
]

{ #category : 'views' }
GtPdfwProblemList >> gtProblemsFor: aView [
	<gtView>
	^GtPdfwProblem
		listOf: [self asArray]
		question: 'Which problems does this list hold, how often was each found, and where did it come from?'
		on: aView
]

{ #category : 'initialization' }
GtPdfwProblemList >> initialize [
	super initialize.
	problems := OrderedDictionary new
]

{ #category : 'printing' }
GtPdfwProblemList >> printOn: aStream [
	aStream
		print: problems size;
		nextPutAll: ' problems'
]

{ #category : 'accessing' }
GtPdfwProblemList >> size [
	^problems size
]
