"
I am the change of a value that differs between documents A and B at a path of the object diff. I keep both values and their descriptions; the object diff creates me for different values of the same kind, values of different kinds, different stream contents, a stream facing a non-stream, and an object shared differently.
"
Class {
	#name : 'GtPdfiChangedValue',
	#superclass : 'GtPdfiValueChange',
	#instVars : [
		'before',
		'beforeDescription',
		'after',
		'afterDescription'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiChangedValue class >> before: anObject description: aString after: anotherObject description: anotherString [
	^self new
		setBefore: anObject
		description: aString
		after: anotherObject
		description: anotherString
]

{ #category : 'instance creation' }
GtPdfiChangedValue class >> from: aValue to: anotherValue [
	^self
		before: aValue
		description: aValue diffDescription
		after: anotherValue
		description: anotherValue diffDescription
]

{ #category : 'accessing' }
GtPdfiChangedValue >> after [
	^after
]

{ #category : 'accessing' }
GtPdfiChangedValue >> afterDescription [
	^afterDescription
]

{ #category : 'accessing' }
GtPdfiChangedValue >> before [
	^before
]

{ #category : 'accessing' }
GtPdfiChangedValue >> beforeDescription [
	^beforeDescription
]

{ #category : 'accessing' }
GtPdfiChangedValue >> kindName [
	^'changed'
]

{ #category : 'initialization' }
GtPdfiChangedValue >> setBefore: anObject description: aString after: anotherObject description: anotherString [
	before := anObject.
	beforeDescription := aString.
	after := anotherObject.
	afterDescription := anotherString
]

{ #category : 'accessing' }
GtPdfiChangedValue >> summary [
	^'changed ' , beforeDescription , ' -> ' , afterDescription
]

{ #category : 'views' }
GtPdfiChangedValue >> summaryItems [
	^
	{'Change' -> self summary.
	'A' -> before.
	'B' -> after}
]
