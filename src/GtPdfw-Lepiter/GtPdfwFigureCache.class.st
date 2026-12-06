"
I keep finished figures in a directory, one STON file per cache key, so that a later export does not build them again.
"
Class {
	#name : 'GtPdfwFigureCache',
	#superclass : 'GtPdfwFigureCachePolicy',
	#instVars : [
		'directory'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwFigureCache class >> directory: aFileReference [
	^self new setDirectory: aFileReference
]

{ #category : 'caching' }
GtPdfwFigureCache >> captionedFiguresAt: aKey ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	"An entry that cannot be read (written by another version, or damaged) is a miss, and is deleted (once its read stream is closed) so that the figure is stored again"
	| file isDamaged captioned |
	file := self fileOf: aKey.
	file exists ifFalse: [^anAbsentBlock value].
	isDamaged := false.
	captioned := [self captionedFiguresIn: file] on: Error
				do: 
					[:anError |
					isDamaged := true.
					#()].
	isDamaged
		ifTrue: 
			[file ensureDelete.
			^anAbsentBlock value].
	^aPresentBlock value: captioned
]

{ #category : 'caching' }
GtPdfwFigureCache >> captionedFiguresIn: aFile [
	^(self entriesIn: aFile) collect: 
			[:each |
			(GtPdfwFigure fromCacheEntry: (each at: 'figure')) -> (each at: 'caption')]
]

{ #category : 'accessing' }
GtPdfwFigureCache >> description [
	^'figure cache ' , directory fullName
]

{ #category : 'accessing' }
GtPdfwFigureCache >> directory [
	^directory
]

{ #category : 'caching' }
GtPdfwFigureCache >> entriesIn: aFile [
	^aFile readStreamDo: [:aStream | (STON fromStream: aStream) asArray]
]

{ #category : 'caching' }
GtPdfwFigureCache >> fileOf: aKey [
	^directory / (aKey hex , '.ston')
]

{ #category : 'views' }
GtPdfwFigureCache >> gtEntriesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Entries';
		question: 'Which figures does this cache hold, of which kind and size, with which problems?';
		priority: 10;
		items: 
				[directory exists
					ifTrue: 
						[(directory files select: [:each | each extension = 'ston'])
							asSortedCollection: [:a :b | a basename <= b basename]]
					ifFalse: [#()]];
		column: 'Key' text: [:each | each basenameWithoutExtension];
		column: 'Kind'
			text: 
				[:each |
				', ' join: ((self entriesIn: each)
							collect: [:entry | (entry at: 'figure') at: 'kind'])]
			width: 100;
		column: 'Size'
			text: [:each | each size]
			width: 100;
		column: 'Problems'
			text: 
				[:each |
				(self entriesIn: each) inject: 0
					into: [:sum :entry | sum + ((entry at: 'figure') at: 'problems') size]]
			width: 80;
		send: [:each | self captionedFiguresIn: each]
]

{ #category : 'initialization' }
GtPdfwFigureCache >> setDirectory: aFileReference [
	directory := aFileReference
]

{ #category : 'caching' }
GtPdfwFigureCache >> store: aCollectionOfCaptionedFigures at: aKey [
	"WRITER.md §W11.7: written with STON, one file per key; written under <key>.ston.part and renamed, so that an image dying while writing leaves no truncated entry"
	| file partFile |
	directory ensureCreateDirectory.
	file := self fileOf: aKey.
	partFile := directory / (file basename , '.part').
	partFile ensureDelete.
	partFile writeStreamDo: 
			[:aStream |
			STON
				put: (aCollectionOfCaptionedFigures asArray collect: 
							[:each |
							(Dictionary new)
								at: 'caption' put: each value;
								at: 'figure' put: each key cacheEntry;
								yourself])
				onStream: aStream].
	file ensureDelete.
	partFile renameTo: file basename
]
