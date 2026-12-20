Extension { #name : 'GtPhlowViewWithError' }

{ #category : '*GToolkit-Phlow-Export' }
GtPhlowViewWithError >> exportedDataWith: anExportStrategy builder: aBuilder [
	^aBuilder failureOf: self error: self exception
]
