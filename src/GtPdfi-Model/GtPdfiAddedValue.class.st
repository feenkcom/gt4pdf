"
I am the change of a value that document B has and document A lacks at a path of the object diff: a dictionary entry or array item only B has. I describe A as absent and B by the diff description of the value.
"
Class {
	#name : 'GtPdfiAddedValue',
	#superclass : 'GtPdfiValueChange',
	#instVars : [
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiAddedValue class >> value: aValue [
	^self new setValue: aValue
]

{ #category : 'accessing' }
GtPdfiAddedValue >> afterDescription [
	^value diffDescription
]

{ #category : 'accessing' }
GtPdfiAddedValue >> beforeDescription [
	^'absent'
]

{ #category : 'accessing' }
GtPdfiAddedValue >> kindName [
	^'added'
]

{ #category : 'initialization' }
GtPdfiAddedValue >> setValue: aValue [
	value := aValue
]

{ #category : 'views' }
GtPdfiAddedValue >> summaryItems [
	^
	{'Change' -> self kindName.
	'B' -> value}
]

{ #category : 'accessing' }
GtPdfiAddedValue >> value [
	^value
]
