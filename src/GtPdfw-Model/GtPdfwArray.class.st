"
I am a PDF array, filled while an object is built. Once written by the file writer I can no longer change.
"
Class {
	#name : 'GtPdfwArray',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'elements',
		'isWritten'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwArray class >> withAll: aCollection [
	^(self new)
		addAll: aCollection;
		yourself
]

{ #category : 'adding' }
GtPdfwArray >> add: aValue [
	self ensureNotWritten.
	^elements add: aValue
]

{ #category : 'adding' }
GtPdfwArray >> addAll: aCollection [
	aCollection do: [:each | self add: each].
	^aCollection
]

{ #category : 'accessing' }
GtPdfwArray >> elements [
	^elements asArray
]

{ #category : 'private' }
GtPdfwArray >> ensureNotWritten [
	isWritten
		ifTrue: 
			[GtPdfwWriterError
				signal: 'An array cannot change after it has been written']
]

{ #category : 'initialization' }
GtPdfwArray >> initialize [
	super initialize.
	elements := OrderedCollection new.
	isWritten := false
]

{ #category : 'testing' }
GtPdfwArray >> isWritten [
	^isWritten
]

{ #category : 'writing' }
GtPdfwArray >> markWritten [
	isWritten := true.
	elements do: [:each | each markWritten]
]

{ #category : 'accessing' }
GtPdfwArray >> size [
	^elements size
]

{ #category : 'accessing' }
GtPdfwArray >> treeChildren [
	^elements asArray
		withIndexCollect: [:each :index | index printString -> each]
]

{ #category : 'writing' }
GtPdfwArray >> writeOn: aByteSink [
	aByteSink nextPut: 16r5B.
	elements do: [:each | each writeOn: aByteSink]
		separatedBy: [aByteSink space].
	aByteSink nextPut: 16r5D
]
