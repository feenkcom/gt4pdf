"
I describe a figure an export needs: how to build it and the key it is cached under.
"
Class {
	#name : 'GtPdfwLepiterFigureRequest',
	#superclass : 'Object',
	#instVars : [
		'build',
		'snippet'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'caching' }
GtPdfwLepiterFigureRequest >> cacheKey [
	"WRITER.md §W11.7: the MD5 of the snippet uid, the location of an annotation, the code, the settings, the figure policy and the scale; the points per pixel too, because a cached natural size and a vector form's matrix depend on the template's frame width"
	| bytes |
	bytes := ByteArray streamContents: 
					[:aStream |
					
					{snippet uidString.
					self location.
					self code.
					self settings.
					build export figures cacheName.
					build export figures scale printString.
					build export pointsPerPixel printString}
							do: 
								[:each |
								aStream
									nextPutAll: each asString utf8Encoded;
									nextPut: 0]].
	^MD5 hashMessage: bytes
]

{ #category : 'building' }
GtPdfwLepiterFigureRequest >> captionedFigures [
	"Associations figure -> caption string"
	self subclassResponsibility
]

{ #category : 'caching' }
GtPdfwLepiterFigureRequest >> code [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterFigureRequest >> exampleName [
	"The example this figure runs, for the figure log"
	^''
]

{ #category : 'caching' }
GtPdfwLepiterFigureRequest >> figureCacheIn: aLepiterExport [
	^aLepiterExport figureCache
]

{ #category : 'building' }
GtPdfwLepiterFigureRequest >> figureOfElement: anElement height: aNumber identity: aByteArray [
	"WRITER.md §W11.7: 600 logical pixels wide"
	^GtPdfwElementFigureBuilder
		element: anElement
		width: 600
		height: aNumber
		pointsPerPixel: build export pointsPerPixel
		identity: aByteArray
		policy: build export figures
]

{ #category : 'testing' }
GtPdfwLepiterFigureRequest >> isSkippedIn: aLepiterExport [
	"WRITER.md §W11.1: skipped snippets give the placeholder Figure skipped"
	^aLepiterExport skippedSnippets includes: snippet uidString
]

{ #category : 'accessing' }
GtPdfwLepiterFigureRequest >> kindName [
	self subclassResponsibility
]

{ #category : 'caching' }
GtPdfwLepiterFigureRequest >> location [
	^''
]

{ #category : 'printing' }
GtPdfwLepiterFigureRequest >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		nextPutAll: ' figure of snippet ';
		nextPutAll: snippet uidString
]

{ #category : 'initialization' }
GtPdfwLepiterFigureRequest >> setBuild: aLepiterBuild snippet: aLeSnippet [
	build := aLepiterBuild.
	snippet := aLeSnippet
]

{ #category : 'caching' }
GtPdfwLepiterFigureRequest >> settings [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterFigureRequest >> snippet [
	^snippet
]
