"
I am the absence of a line group: I make no block.
"
Class {
	#name : 'GtPdfwLepiterNoLineGroup',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterNoLineGroup >> blocksWith: aParagraphStyle [
	^#()
]

{ #category : 'accessing' }
GtPdfwLepiterNoLineGroup >> kind [
	^#none
]
