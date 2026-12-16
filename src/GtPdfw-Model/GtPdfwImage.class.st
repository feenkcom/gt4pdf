"
I am the abstract image of a PDF: an image XObject identified by the MD5 of its kind, size and source bytes, so that the same picture drawn twice is one object. My identity is this content key, not ==; forms, in contrast, are identified by ==.
"
Class {
	#name : 'GtPdfwImage',
	#superclass : 'Object',
	#instVars : [
		'width',
		'height',
		'identity'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'identity' }
GtPdfwImage class >> identityOfKind: aString width: aWidth height: aHeight source: aByteArray [
	"WRITER.md §W5.4: the MD5 of the kind name, the width, the height and the source bytes"
	^MD5
		hashMessage: (ByteArray streamContents: 
					[:aStream |
					aStream nextPutAll: aString asByteArray.
					(Array with: aWidth with: aHeight) do: 
							[:each |
							4 to: 1
								by: -1
								do: [:index | aStream nextPut: ((each bitShift: (index - 1) * -8) bitAnd: 255)]].
					aStream nextPutAll: aByteArray])
]

{ #category : 'writing' }
GtPdfwImage >> addPendingObjectsAs: aReference on: aPage reservingWith: aFileWriter [
	self subclassResponsibility
]

{ #category : 'converting' }
GtPdfwImage >> asForm [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwImage >> componentCount [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwImage >> description [
	^self kindName asLowercase , ' image ' , self sizeDescription
]

{ #category : 'layout' }
GtPdfwImage >> figureCommandIn: aRectangle [
	^GtPdfwImageCommand image: self in: aRectangle
]

{ #category : 'accessing' }
GtPdfwImage >> filterName [
	self subclassResponsibility
]

{ #category : 'views' }
GtPdfwImage >> gtPictureFor: aView [
	<gtView>
	^(aView forward)
		title: 'Picture';
		question: 'What does this image show?';
		priority: 10;
		object: [self asForm];
		view: #gtFormFor:
]

{ #category : 'views' }
GtPdfwImage >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'Which size, components, filter and bytes has this image?';
		priority: 20;
		items: [self summaryItems];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'accessing' }
GtPdfwImage >> height [
	^height
]

{ #category : 'accessing' }
GtPdfwImage >> identity [
	^identity
]

{ #category : 'writing' }
GtPdfwImage >> imageDictionaryWithColorSpace: aString [
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'XObject');
		at: 'Subtype' put: (GtPdfwName named: 'Image');
		at: 'Width' put: (GtPdfwInteger value: width);
		at: 'Height' put: (GtPdfwInteger value: height);
		at: 'ColorSpace' put: (GtPdfwName named: aString);
		at: 'BitsPerComponent' put: (GtPdfwInteger value: 8);
		yourself
]

{ #category : 'testing' }
GtPdfwImage >> isVectorPicture [
	^false
]

{ #category : 'accessing' }
GtPdfwImage >> kindName [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwImage >> naturalSize [
	"WRITER.md §W8.4: an image's natural size is its pixel size × 0.75 points"
	^(width * 3 / 4) @ (height * 3 / 4)
]

{ #category : 'printing' }
GtPdfwImage >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwImage >> setWidth: aWidth height: aHeight identity: anIdentity [
	width := aWidth.
	height := aHeight.
	identity := anIdentity
]

{ #category : 'printing' }
GtPdfwImage >> sizeDescription [
	^width printString , 'x' , height printString
]

{ #category : 'accessing' }
GtPdfwImage >> sourceSize [
	self subclassResponsibility
]

{ #category : 'views' }
GtPdfwImage >> summaryItems [
	^
	{'Kind' -> self kindName.
	'Size in pixels' -> self sizeDescription.
	'Components' -> self componentCount.
	'Filter' -> self filterName.
	'Source bytes' -> self sourceSize.
	'Identity' -> identity}
]

{ #category : 'accessing' }
GtPdfwImage >> width [
	^width
]

{ #category : 'copying' }
GtPdfwImage >> withCommandOrigin: anOrigin [
	"An image has no commands"
	^self
]
