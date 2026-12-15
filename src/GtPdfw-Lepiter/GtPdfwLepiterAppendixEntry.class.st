"
I am the last chapter of an export with a code appendix, Code references.
"
Class {
	#name : 'GtPdfwLepiterAppendixEntry',
	#superclass : 'GtPdfwLepiterChapterEntry',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterAppendixEntry >> chapterIn: aLepiterChapterRun [
	^aLepiterChapterRun appendixChapter
]

{ #category : 'accessing' }
GtPdfwLepiterAppendixEntry >> destinationName [
	^'code-references'
]

{ #category : 'accessing' }
GtPdfwLepiterAppendixEntry >> level [
	^1
]

{ #category : 'accessing' }
GtPdfwLepiterAppendixEntry >> title [
	^'Code references'
]
