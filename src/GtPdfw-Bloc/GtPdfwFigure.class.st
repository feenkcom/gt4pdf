"
I am a figure drawn from a Bloc element or read from a picture file: an image or a form, its natural size in points and the problems met while drawing it.
"
Class {
	#name : 'GtPdfwFigure',
	#superclass : 'GtPdfwFigureResult',
	#instVars : [
		'picture',
		'naturalSize',
		'problems'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwFigure class >> fromCacheEntry: aDictionary [
	"The kind is the cache file's data"
	^(aDictionary at: 'kind') = 'vector'
		ifTrue: 
			[self
				picture: (aDictionary at: 'form')
				naturalSize: (aDictionary at: 'naturalSize')
				problems: (aDictionary at: 'problems')]
		ifFalse: 
			[self
				picture: (GtPdfwRasterImage
						rgb: (aDictionary at: 'samples')
						width: (aDictionary at: 'width')
						height: (aDictionary at: 'height')
						identity: (aDictionary at: 'identity'))
				naturalSize: (aDictionary at: 'naturalSize')
				problems: (aDictionary at: 'problems')]
]

{ #category : 'instance creation' }
GtPdfwFigure class >> picture: anImageOrForm naturalSize: aPoint problems: aCollection [
	^self new
		setPicture: anImageOrForm
		naturalSize: aPoint
		problems: aCollection asArray
]

{ #category : 'counting' }
GtPdfwFigure >> addTo: aFigureCounts [
	self isVector
		ifTrue: [aFigureCounts addVector]
		ifFalse: [aFigureCounts addRaster]
]

{ #category : 'flow' }
GtPdfwFigure >> blocksWithCaption: aCollectionOfRuns style: aStyle [
	^
	{GtPdfwFigureBlock
		picture: picture
		size: naturalSize
		caption: aCollectionOfRuns}
]

{ #category : 'caching' }
GtPdfwFigure >> cacheEntry [
	^picture cacheEntryOfFigure: self
]

{ #category : 'views' }
GtPdfwFigure >> gtPictureFor: aView [
	<gtView>
	^(aView forward)
		title: 'Picture';
		question: 'What does this figure show?';
		priority: 10;
		object: [picture];
		view: #gtPictureFor:
]

{ #category : 'views' }
GtPdfwFigure >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'What is this figure, how large is it in the PDF, and what went wrong?';
		priority: 20;
		items: 
				[
				{'picture' -> picture.
				'natural size'
					-> ((GtPdfwDescriptionText real: naturalSize x) , ' x '
							, (GtPdfwDescriptionText real: naturalSize y) , ' points').
				'cacheable' -> self isCacheable}
						, (problems collect: [:each | 'problem' -> each])];
		column: 'Property'
			text: [:each | each key]
			width: 120;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'testing' }
GtPdfwFigure >> isCacheable [
	^problems allSatisfy: [:each | each allowsFigureCaching]
]

{ #category : 'testing' }
GtPdfwFigure >> isFailed [
	^false
]

{ #category : 'testing' }
GtPdfwFigure >> isVector [
	^picture isVectorPicture
]

{ #category : 'accessing' }
GtPdfwFigure >> naturalSize [
	^naturalSize
]

{ #category : 'accessing' }
GtPdfwFigure >> picture [
	^picture
]

{ #category : 'printing' }
GtPdfwFigure >> printOn: aStream [
	aStream
		nextPutAll: 'figure: ';
		nextPutAll: picture description;
		nextPutAll: ' at ';
		nextPutAll: (GtPdfwDescriptionText real: naturalSize x);
		nextPutAll: 'x';
		nextPutAll: (GtPdfwDescriptionText real: naturalSize y);
		nextPutAll: ' points'
]

{ #category : 'accessing' }
GtPdfwFigure >> problems [
	^problems
]

{ #category : 'caching' }
GtPdfwFigure >> rasterCacheEntry [
	"WRITER.md §W11.7: a raster figure is cached as its width, height and samples, with its problems"
	^(Dictionary new)
		at: 'kind' put: 'raster';
		at: 'width' put: picture width;
		at: 'height' put: picture height;
		at: 'samples' put: picture samples;
		at: 'identity' put: picture identity;
		at: 'naturalSize' put: naturalSize;
		at: 'problems' put: problems;
		yourself
]

{ #category : 'initialization' }
GtPdfwFigure >> setPicture: anImageOrForm naturalSize: aPoint problems: anArray [
	picture := anImageOrForm.
	naturalSize := aPoint.
	problems := anArray
]

{ #category : 'caching' }
GtPdfwFigure >> vectorCacheEntry [
	"WRITER.md §W11.7: a vector figure is cached as its form: bounds and commands without origins, faces by family, weight and style"
	^(Dictionary new)
		at: 'kind' put: 'vector';
		at: 'form' put: picture;
		at: 'naturalSize' put: naturalSize;
		at: 'problems' put: problems;
		yourself
]

{ #category : 'copying' }
GtPdfwFigure >> withCommandOrigin: anOrigin [
	"WRITER.md §W11.7: the commands of a vector figure get the figure's origin"
	^GtPdfwFigure
		picture: (picture withCommandOrigin: anOrigin)
		naturalSize: naturalSize
		problems: problems
]

{ #category : 'copying' }
GtPdfwFigure >> withProblems: aCollection [
	^GtPdfwFigure
		picture: picture
		naturalSize: naturalSize
		problems: problems , aCollection asArray
]
