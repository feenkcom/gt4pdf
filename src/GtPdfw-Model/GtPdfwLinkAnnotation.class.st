"
I am a link annotation of a page being written: a rectangle and a target.
"
Class {
	#name : 'GtPdfwLinkAnnotation',
	#superclass : 'Object',
	#instVars : [
		'rectangle',
		'target'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLinkAnnotation class >> rectangle: aRectangle target: aLinkTarget [
	^self new setRectangle: aRectangle target: aLinkTarget
]

{ #category : 'writing' }
GtPdfwLinkAnnotation >> dictionary [
	"WRITER.md §W5.6: a link without a border, printable (/F 4)"
	| annotation |
	annotation := (GtPdfwDictionary new)
				at: 'Type' put: (GtPdfwName named: 'Annot');
				at: 'Subtype' put: (GtPdfwName named: 'Link');
				at: 'Rect'
					put: (GtPdfwArray
							withAll: (
								{rectangle origin x.
								rectangle origin y.
								rectangle corner x.
								rectangle corner y}
										collect: [:each | GtPdfwReal value: each]));
				at: 'Border'
					put: (GtPdfwArray withAll: 
								{GtPdfwInteger value: 0.
								GtPdfwInteger value: 0.
								GtPdfwInteger value: 0});
				at: 'F' put: (GtPdfwInteger value: 4);
				yourself.
	target addEntryTo: annotation.
	^annotation
]

{ #category : 'printing' }
GtPdfwLinkAnnotation >> printOn: aStream [
	aStream
		nextPutAll: 'link ';
		nextPutAll: (GtPdfwDescriptionText rectangle: rectangle);
		space;
		nextPutAll: target description
]

{ #category : 'accessing' }
GtPdfwLinkAnnotation >> rectangle [
	^rectangle
]

{ #category : 'initialization' }
GtPdfwLinkAnnotation >> setRectangle: aRectangle target: aLinkTarget [
	rectangle := aRectangle.
	target := aLinkTarget
]

{ #category : 'accessing' }
GtPdfwLinkAnnotation >> target [
	^target
]
