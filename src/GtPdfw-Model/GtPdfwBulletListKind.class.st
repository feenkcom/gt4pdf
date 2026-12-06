"
I am the kind of a bullet list: every marker is a bullet.
"
Class {
	#name : 'GtPdfwBulletListKind',
	#superclass : 'GtPdfwListKind',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwBulletListKind >> description [
	^'bullet list'
]

{ #category : 'accessing' }
GtPdfwBulletListKind >> markerAt: anIndex style: aStyle [
	^aStyle bulletMarker
]
