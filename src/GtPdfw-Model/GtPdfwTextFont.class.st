"
I am the font in effect in a content stream: the resource name and the point size of the last Tf operator. Two equal fonts let the target leave out a repeated Tf.
"
Class {
	#name : 'GtPdfwTextFont',
	#superclass : 'GtPdfwTextFontState',
	#instVars : [
		'name',
		'pointSize'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTextFont class >> name: aString pointSize: aNumber [
	^self new setName: aString pointSize: aNumber
]

{ #category : 'comparing' }
GtPdfwTextFont >> = anObject [
	^self class = anObject class
		and: [name = anObject name and: [pointSize = anObject pointSize]]
]

{ #category : 'accessing' }
GtPdfwTextFont >> description [
	^'/' , name , ' ' , (GtPdfwDescriptionText real: pointSize)
]

{ #category : 'comparing' }
GtPdfwTextFont >> hash [
	^name hash bitXor: pointSize hash
]

{ #category : 'accessing' }
GtPdfwTextFont >> name [
	^name
]

{ #category : 'accessing' }
GtPdfwTextFont >> pointSize [
	^pointSize
]

{ #category : 'initialization' }
GtPdfwTextFont >> setName: aString pointSize: aNumber [
	name := aString.
	pointSize := aNumber
]
