"
I am the change of a value that document A has and document B lacks at a path of the object diff: a dictionary entry or array item only A has. I describe A by the diff description of the value and B as absent.
"
Class {
	#name : 'GtPdfiRemovedValue',
	#superclass : 'GtPdfiValueChange',
	#instVars : [
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRemovedValue class >> value: aValue [
	^self new setValue: aValue
]

{ #category : 'accessing' }
GtPdfiRemovedValue >> afterDescription [
	^'absent'
]

{ #category : 'accessing' }
GtPdfiRemovedValue >> beforeDescription [
	^value diffDescription
]

{ #category : 'accessing' }
GtPdfiRemovedValue >> kindName [
	^'removed'
]

{ #category : 'initialization' }
GtPdfiRemovedValue >> setValue: aValue [
	value := aValue
]

{ #category : 'views' }
GtPdfiRemovedValue >> summaryItems [
	^
	{'Change' -> self kindName.
	'A' -> value}
]

{ #category : 'accessing' }
GtPdfiRemovedValue >> value [
	^value
]
