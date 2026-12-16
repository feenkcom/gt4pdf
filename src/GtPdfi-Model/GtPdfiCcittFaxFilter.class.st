"
I am the /CCITTFaxDecode image filter; my decode parameters (/K, /Columns, /Rows, /BlackIs1 …) stay available on the encoded image data.
"
Class {
	#name : 'GtPdfiCcittFaxFilter',
	#superclass : 'GtPdfiImageFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiCcittFaxFilter class >> filterName [
	^'CCITTFaxDecode'
]
