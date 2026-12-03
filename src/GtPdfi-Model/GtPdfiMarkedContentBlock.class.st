"
I am a marked-content section of a content stream, opened by BMC or BDC and closed by EMC.
"
Class {
	#name : 'GtPdfiMarkedContentBlock',
	#superclass : 'GtPdfiBlock',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMarkedContentBlock >> kindName [
	^'marked content ' , opener name , '...EMC'
]
