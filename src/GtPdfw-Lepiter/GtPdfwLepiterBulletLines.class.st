"
I make bullet lines one bullet list.
"
Class {
	#name : 'GtPdfwLepiterBulletLines',
	#superclass : 'GtPdfwLepiterLineGroup',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterBulletLines >> blocksWith: aParagraphStyle [
	^{GtPdfwListBlock kind: GtPdfwBulletListKind new items: self itemsOfLines}
]

{ #category : 'accessing' }
GtPdfwLepiterBulletLines >> kind [
	^#ul
]
