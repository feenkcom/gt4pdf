"
I am one entry of a resource dictionary: its category (Font, XObject, ExtGState, ...), its name and its value. GtPdfiResources lists its entries as instances of me.
"
Class {
	#name : 'GtPdfiResourceEntry',
	#superclass : 'Object',
	#instVars : [
		'category',
		'name',
		'value'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiResourceEntry class >> category: aCategory name: aName value: aValue [
	^self new setCategory: aCategory name: aName value: aValue
]

{ #category : 'accessing' }
GtPdfiResourceEntry >> category [
	^category
]

{ #category : 'views' }
GtPdfiResourceEntry >> gtValueTreeFor: aView [
	<gtView>
	^(aView forward)
		title: 'Value tree';
		question: 'What value does this resource entry hold?';
		priority: 10;
		object: [value];
		view: #gtValueTreeFor:
]

{ #category : 'accessing' }
GtPdfiResourceEntry >> name [
	^name
]

{ #category : 'printing' }
GtPdfiResourceEntry >> printOn: aStream [
	aStream
		nextPutAll: category;
		nextPutAll: ' /';
		nextPutAll: name;
		nextPutAll: ' ';
		print: value
]

{ #category : 'initialization' }
GtPdfiResourceEntry >> setCategory: aCategory name: aName value: aValue [
	category := aCategory.
	name := aName.
	value := aValue
]

{ #category : 'accessing' }
GtPdfiResourceEntry >> value [
	^value
]
