"
I truncate font units to whole thousandths (floor), for callers whose widths must match a writer that truncates.
"
Class {
	#name : 'GtPdfwTruncatedWidths',
	#superclass : 'GtPdfwWidthRule',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwTruncatedWidths >> printOn: aStream [
	aStream nextPutAll: 'thousandths truncated'
]

{ #category : 'metrics' }
GtPdfwTruncatedWidths >> thousandthsOf: aNumber unitsPerEm: anInteger [
	^(aNumber * 1000 / anInteger) floor
]
