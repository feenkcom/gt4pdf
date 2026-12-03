"
I am the noise rule that hides differences of one key of the Info dictionary, at the paths where the object diff first reached the /Info object of either trailer. The default rules use me for /CreationDate, /ModDate, /Producer and /Creator.
"
Class {
	#name : 'GtPdfiInfoEntryNoiseRule',
	#superclass : 'GtPdfiNoiseRule',
	#instVars : [
		'key'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInfoEntryNoiseRule class >> key: aString [
	^self new setKey: aString
]

{ #category : 'testing' }
GtPdfiInfoEntryNoiseRule >> coversPath: aPath in: anObjectDiff [
	^anObjectDiff infoPaths anySatisfy: [:each | (each , '/' , key) = aPath]
]

{ #category : 'accessing' }
GtPdfiInfoEntryNoiseRule >> description [
	^'/' , key , ' of the Info dictionary'
]

{ #category : 'accessing' }
GtPdfiInfoEntryNoiseRule >> key [
	^key
]

{ #category : 'initialization' }
GtPdfiInfoEntryNoiseRule >> setKey: aString [
	key := aString
]
