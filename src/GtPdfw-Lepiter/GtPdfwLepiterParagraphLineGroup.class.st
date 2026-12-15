"
I make plain lines one paragraph, separated by line ends.
"
Class {
	#name : 'GtPdfwLepiterParagraphLineGroup',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterParagraphLineGroup >> blocksWith: aParagraphStyle [
	^{GtPdfwParagraphBlock runs: (self joinedRunsWith: aParagraphStyle)}
]

{ #category : 'accessing' }
GtPdfwLepiterParagraphLineGroup >> kind [
	^#plain
]
