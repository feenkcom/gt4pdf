"
I am the missing side of a deleted or inserted block of the content diff. I have no operations, an empty key and GtPdfiNoArea as area, and describe my range as none.
"
Class {
	#name : 'GtPdfiNoDiffBlock',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoDiffBlock >> area [
	^GtPdfiNoArea new
]

{ #category : 'accessing' }
GtPdfiNoDiffBlock >> key [
	^''
]

{ #category : 'accessing' }
GtPdfiNoDiffBlock >> operations [
	^#()
]

{ #category : 'printing' }
GtPdfiNoDiffBlock >> printOn: aStream [
	aStream nextPutAll: 'no block'
]

{ #category : 'printing' }
GtPdfiNoDiffBlock >> rangeDescription [
	^'none'
]
