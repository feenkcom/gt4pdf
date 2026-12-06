"
I am something the writer could not do exactly as asked: a fallback was used and the document goes on. I keep a subject, an origin summary and how often it happened.
"
Class {
	#name : 'GtPdfwProblem',
	#superclass : 'Object',
	#instVars : [
		'subject',
		'originSummary',
		'count'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'views' }
GtPdfwProblem class >> listOf: aBlock question: aString on: aView [
	^(aView columnedList)
		title: 'Problems';
		question: aString;
		priority: 40;
		items: aBlock;
		column: 'Problem'
			text: [:each | each class name]
			width: 200;
		column: 'Description' text: [:each | each description];
		column: 'Origin' text: [:each | each originSummary description]
]

{ #category : 'instance creation' }
GtPdfwProblem class >> subject: anObject originSummary: anOriginSummary [
	^self new setSubject: anObject originSummary: anOriginSummary
]

{ #category : 'accessing' }
GtPdfwProblem >> addRepeat [
	count := count + 1
]

{ #category : 'testing' }
GtPdfwProblem >> allowsFigureCaching [
	"WRITER.md §W11.7: whether a figure that has this problem may be kept in a figure cache"
	^true
]

{ #category : 'accessing' }
GtPdfwProblem >> count [
	^count
]

{ #category : 'accessing' }
GtPdfwProblem >> description [
	"WRITER.md §W12: one sentence with the facts, repeats counted"
	^count > 1
		ifTrue: [self statement , ' (' , count printString , ' times)']
		ifFalse: [self statement]
]

{ #category : 'views' }
GtPdfwProblem >> gtDescriptionFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Description';
		question: 'What could the writer not do exactly as asked?';
		priority: 10;
		text: [self description asRopedText]
]

{ #category : 'views' }
GtPdfwProblem >> gtOriginFor: aView [
	<gtView>
	^(aView forward)
		title: 'Origin';
		question: 'From which kind of block, and from what, does this problem come?';
		priority: 30;
		object: [originSummary];
		view: #gtDescriptionFor:
]

{ #category : 'views' }
GtPdfwProblem >> gtSubjectFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Subject';
		question: 'Which value is this problem about?';
		priority: 20;
		items: [{subject}];
		column: 'Subject' text: [:each | each gtDisplayString];
		column: 'Class'
			text: [:each | each class name]
			width: 160
]

{ #category : 'testing' }
GtPdfwProblem >> identifyingKey [
	"WRITER.md §W12: a problem is identified by its kind and subject"
	^
	{self class.
	subject}
]

{ #category : 'accessing' }
GtPdfwProblem >> originSummary [
	^originSummary
]

{ #category : 'printing' }
GtPdfwProblem >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwProblem >> setSubject: anObject originSummary: anOriginSummary [
	subject := anObject.
	originSummary := anOriginSummary.
	count := 1
]

{ #category : 'accessing' }
GtPdfwProblem >> statement [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwProblem >> subject [
	^subject
]

{ #category : 'copying' }
GtPdfwProblem >> withFigureSubject: aSnippetUidString originSummary: anOriginSummary [
	"WRITER.md §W12: the problems of a figure are about its snippet"
	^self withSubject: aSnippetUidString originSummary: anOriginSummary
]

{ #category : 'copying' }
GtPdfwProblem >> withSubject: anObject originSummary: anOriginSummary [
	"The same problem about another subject, counted once"
	^self copy setSubject: anObject originSummary: anOriginSummary
]
