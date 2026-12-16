"
I am a method of the code appendix: its highlighted source.
"
Class {
	#name : 'GtPdfwLepiterMethodReference',
	#superclass : 'GtPdfwLepiterCodeReference',
	#instVars : [
		'method'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterMethodReference class >> method: aCompiledMethod name: aString [
	^self new setMethod: aCompiledMethod name: aString
]

{ #category : 'querying' }
GtPdfwLepiterMethodReference class >> methodOf: aMethodNameNode ifFound: aBlock ifNone: anotherBlock [
	"The method an annotation names, as the export looks it up: inherited methods count"
	| behavior |
	behavior := aMethodNameNode behavior.
	^(behavior isNil
		or: [(behavior canUnderstand: aMethodNameNode methodName) not])
			ifTrue: [anotherBlock value]
			ifFalse: [aBlock value: (behavior lookupSelector: aMethodNameNode methodName)]
]

{ #category : 'querying' }
GtPdfwLepiterMethodReference class >> nameOf: aMethodNameNode [
	"Class>>selector, as written"
	^aMethodNameNode className asString
		, (aMethodNameNode classToken isNil ifTrue: [''] ifFalse: [' class'])
			, '>>' , aMethodNameNode methodName asString
]

{ #category : 'building' }
GtPdfwLepiterMethodReference >> codeBlocksWith: aHighlighter [
	^{GtPdfwCodeBlock lines: (aHighlighter methodLines: method)}
]

{ #category : 'accessing' }
GtPdfwLepiterMethodReference >> referencedCode [
	^method
]

{ #category : 'initialization' }
GtPdfwLepiterMethodReference >> setMethod: aCompiledMethod name: aString [
	method := aCompiledMethod.
	name := aString
]
