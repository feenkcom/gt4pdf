"
I make bullet lines one bullet list.
"
Class {
	#name : 'GtPdfwLepiterBulletLineGroup',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterBulletLineGroup >> blocksWith: aParagraphStyle [
	^{GtPdfwListBlock kind: GtPdfwBulletListKind new items: self itemsOfLines}
]

{ #category : 'accessing' }
GtPdfwLepiterBulletLineGroup >> kind [
	^#ul
]
