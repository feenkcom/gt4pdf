"
I make quote lines one quote.
"
Class {
	#name : 'GtPdfwLepiterQuoteLineGroup',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterQuoteLineGroup >> baseStyleIn: aTextVisitor [
	^aTextVisitor style quoteStyle
]

{ #category : 'building' }
GtPdfwLepiterQuoteLineGroup >> blocksWith: aParagraphStyle [
	^
	{GtPdfwQuoteBlock
		blocks: {GtPdfwParagraphBlock runs: (self joinedRunsWith: aParagraphStyle)}}
]

{ #category : 'accessing' }
GtPdfwLepiterQuoteLineGroup >> kind [
	^#quote
]
