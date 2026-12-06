"
I make plain lines one paragraph, separated by line ends.
"
Class {
	#name : 'GtPdfwLepiterParagraphLines',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterParagraphLines >> blocksWith: aParagraphStyle [
	^{GtPdfwParagraphBlock runs: (self joinedRunsWith: aParagraphStyle)}
]

{ #category : 'accessing' }
GtPdfwLepiterParagraphLines >> kind [
	^#plain
]
