"
I count what one export did with figures and links.
"
Class {
	#name : 'GtPdfwLepiterStatistics',
	#superclass : 'Object',
	#instVars : [
		'figureCounts',
		'internalLinks',
		'publicLinks',
		'appendixLinks',
		'unresolvedLinks'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'counting' }
GtPdfwLepiterStatistics >> addAppendixLink [
	appendixLinks := appendixLinks + 1
]

{ #category : 'counting' }
GtPdfwLepiterStatistics >> addInternalLink [
	internalLinks := internalLinks + 1
]

{ #category : 'counting' }
GtPdfwLepiterStatistics >> addPublicLink [
	publicLinks := publicLinks + 1
]

{ #category : 'counting' }
GtPdfwLepiterStatistics >> addUnresolvedLink [
	unresolvedLinks := unresolvedLinks + 1
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> appendixLinks [
	^appendixLinks
]

{ #category : 'counting' }
GtPdfwLepiterStatistics >> countsOfKind: aString [
	^figureCounts at: aString
		ifAbsentPut: [GtPdfwLepiterFigureCounts kind: aString]
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> figureCount [
	^self figureCounts inject: 0 into: [:sum :each | sum + each count]
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> figureCounts [
	^figureCounts values asArray
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> figureMilliseconds [
	^self figureCounts inject: 0 into: [:sum :each | sum + each milliseconds]
]

{ #category : 'initialization' }
GtPdfwLepiterStatistics >> initialize [
	super initialize.
	figureCounts := OrderedDictionary new.
	internalLinks := 0.
	publicLinks := 0.
	appendixLinks := 0.
	unresolvedLinks := 0
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> internalLinks [
	^internalLinks
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> linkCounts [
	^
	{'internal' -> internalLinks.
	'public' -> publicLinks.
	'appendix' -> appendixLinks.
	'unresolved' -> unresolvedLinks}
]

{ #category : 'printing' }
GtPdfwLepiterStatistics >> printOn: aStream [
	aStream
		print: self figureCount;
		nextPutAll: ' figures, ';
		print: internalLinks + publicLinks + appendixLinks;
		nextPutAll: ' links, ';
		print: unresolvedLinks;
		nextPutAll: ' unresolved'
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> publicLinks [
	^publicLinks
]

{ #category : 'accessing' }
GtPdfwLepiterStatistics >> unresolvedLinks [
	^unresolvedLinks
]
