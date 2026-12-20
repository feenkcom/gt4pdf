Extension { #name : 'GtPhlowColumnedTreeView' }

{ #category : '*GToolkit-Phlow-Export' }
GtPhlowColumnedTreeView >> exportedDataWith: anExportStrategy builder: aBuilder [
	^aBuilder columnedTreeOf: self
]
