"
I take the floor of font units in whole thousandths (rounding down, also for negative metrics), for documents whose widths must match a reader or another writer that truncates them.
"
Class {
	#name : 'GtPdfwFloorWidths',
	#superclass : 'GtPdfwWidthRule',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwFloorWidths >> printOn: aStream [
	aStream nextPutAll: 'thousandths rounded down'
]

{ #category : 'metrics' }
GtPdfwFloorWidths >> thousandthsOf: aNumber unitsPerEm: anInteger [
	^(aNumber * 1000 / anInteger) floor
]
