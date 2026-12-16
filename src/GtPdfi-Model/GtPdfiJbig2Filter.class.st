"
I am the /JBIG2Decode image filter; GT has no decoder for it, so my image view explains that only the backend renders the data.
"
Class {
	#name : 'GtPdfiJbig2Filter',
	#superclass : 'GtPdfiImageFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiJbig2Filter class >> filterName [
	^'JBIG2Decode'
]
