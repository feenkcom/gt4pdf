"
I am the /JPXDecode image filter (JPEG 2000); GT has no decoder for it, so my image view explains that only the backend renders the data.
"
Class {
	#name : 'GtPdfiJpxFilter',
	#superclass : 'GtPdfiImageFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiJpxFilter class >> filterName [
	^'JPXDecode'
]
