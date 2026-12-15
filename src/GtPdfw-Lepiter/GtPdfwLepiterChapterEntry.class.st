"
I am one chapter of a Lepiter export before it is built: its title, level and destination.
"
Class {
	#name : 'GtPdfwLepiterChapterEntry',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterChapterEntry >> chapterIn: aLepiterChapterRun [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterChapterEntry >> destinationName [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterChapterEntry >> level [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLepiterChapterEntry >> printOn: aStream [
	aStream
		nextPutAll: 'chapter ';
		nextPutAll: (GtPdfwDescriptionText quoted: self title);
		nextPutAll: ' level ';
		print: self level
]

{ #category : 'accessing' }
GtPdfwLepiterChapterEntry >> title [
	self subclassResponsibility
]
