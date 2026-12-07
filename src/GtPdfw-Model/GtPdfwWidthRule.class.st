"
I am the abstract rule that turns font units into the whole thousandths of an em a face uses for widths and metrics, in the layout and in the PDF alike.
"
Class {
	#name : 'GtPdfwWidthRule',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'metrics' }
GtPdfwWidthRule >> thousandthsOf: aNumber unitsPerEm: anInteger [
	self subclassResponsibility
]
