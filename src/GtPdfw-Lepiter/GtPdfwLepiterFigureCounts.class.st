"
I count the figures of one kind: drawn as raster or vector, failed, skipped, taken from the cache, and the time spent.
"
Class {
	#name : 'GtPdfwLepiterFigureCounts',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'count',
		'raster',
		'vector',
		'failed',
		'skipped',
		'cached',
		'milliseconds'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterFigureCounts class >> kind: aString [
	^self new setKind: aString
]

{ #category : 'counting' }
GtPdfwLepiterFigureCounts >> addCached: aCollectionOfFigures [
	cached := cached + aCollectionOfFigures size.
	aCollectionOfFigures do: [:each | self addFigure: each]
]

{ #category : 'counting' }
GtPdfwLepiterFigureCounts >> addFailed [
	failed := failed + 1
]

{ #category : 'counting' }
GtPdfwLepiterFigureCounts >> addFigure: aFigure [
	count := count + 1.
	aFigure addTo: self
]

{ #category : 'counting' }
GtPdfwLepiterFigureCounts >> addMilliseconds: anInteger [
	milliseconds := milliseconds + anInteger
]

{ #category : 'counting' }
GtPdfwLepiterFigureCounts >> addRaster [
	raster := raster + 1
]

{ #category : 'counting' }
GtPdfwLepiterFigureCounts >> addSkipped [
	count := count + 1.
	skipped := skipped + 1
]

{ #category : 'counting' }
GtPdfwLepiterFigureCounts >> addVector [
	vector := vector + 1
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> cached [
	^cached
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> count [
	^count
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> failed [
	^failed
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> kind [
	^kind
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> milliseconds [
	^milliseconds
]

{ #category : 'printing' }
GtPdfwLepiterFigureCounts >> printOn: aStream [
	aStream
		nextPutAll: kind;
		nextPutAll: ': ';
		print: count;
		nextPutAll: ' figures'
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> raster [
	^raster
]

{ #category : 'initialization' }
GtPdfwLepiterFigureCounts >> setKind: aString [
	kind := aString.
	count := 0.
	raster := 0.
	vector := 0.
	failed := 0.
	skipped := 0.
	cached := 0.
	milliseconds := 0
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> skipped [
	^skipped
]

{ #category : 'accessing' }
GtPdfwLepiterFigureCounts >> vector [
	^vector
]
