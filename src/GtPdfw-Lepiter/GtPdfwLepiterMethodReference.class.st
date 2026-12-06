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
