"
I am the absence of lines: no block.
"
Class {
	#name : 'GtPdfwLepiterNoLines',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterNoLines >> blocksWith: aParagraphStyle [
	^#()
]

{ #category : 'accessing' }
GtPdfwLepiterNoLines >> kind [
	^#none
]
