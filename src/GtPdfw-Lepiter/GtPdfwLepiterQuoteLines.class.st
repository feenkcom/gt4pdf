"
I make quote lines one quote.
"
Class {
	#name : 'GtPdfwLepiterQuoteLines',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterQuoteLines >> baseStyleIn: aTextVisitor [
	^aTextVisitor style quoteStyle
]

{ #category : 'building' }
GtPdfwLepiterQuoteLines >> blocksWith: aParagraphStyle [
	^
	{GtPdfwQuoteBlock
		blocks: {GtPdfwParagraphBlock runs: (self joinedRunsWith: aParagraphStyle)}}
]

{ #category : 'accessing' }
GtPdfwLepiterQuoteLines >> kind [
	^#quote
]
