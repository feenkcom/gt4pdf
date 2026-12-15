"
I make numbered lines one numbered list that starts at the first line's number.
"
Class {
	#name : 'GtPdfwLepiterNumberedLineGroup',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterNumberedLineGroup >> blocksWith: aParagraphStyle [
	"WRITER.md §W11.4: a numbered list starts at the number of its first line"
	^
	{GtPdfwListBlock
		kind: (GtPdfwNumberedListKind start: lines first value number)
		items: self itemsOfLines}
]

{ #category : 'accessing' }
GtPdfwLepiterNumberedLineGroup >> kind [
	^#ol
]
