"
I round font units to whole thousandths half up, as MuPDF reads widths (WRITER.md §W7.2). I am the default of every face.
"
Class {
	#name : 'GtPdfwRoundedWidths',
	#superclass : 'GtPdfwWidthRule',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwRoundedWidths >> printOn: aStream [
	aStream nextPutAll: 'thousandths rounded half up'
]

{ #category : 'metrics' }
GtPdfwRoundedWidths >> thousandthsOf: aNumber unitsPerEm: anInteger [
	"WRITER.md §W7.2: metrics in whole thousandths of an em, rounded half up as MuPDF reads widths"
	^(aNumber * 1000 / anInteger + (1 / 2)) floor
]
