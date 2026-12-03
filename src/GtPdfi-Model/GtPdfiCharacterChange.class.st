"
I am the abstract change of one shown character within a changed text showing operation. I keep the character in A and in B, a GtPdfiNoShownCharacter on a missing side, and describe and highlight both in the text difference; my subclasses name the kind.
"
Class {
	#name : 'GtPdfiCharacterChange',
	#superclass : 'Object',
	#instVars : [
		'characterA',
		'characterB'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiCharacterChange class >> from: aShownCharacter to: anotherShownCharacter [
	^self new setCharacterA: aShownCharacter characterB: anotherShownCharacter
]

{ #category : 'accessing' }
GtPdfiCharacterChange >> characterA [
	^characterA
]

{ #category : 'accessing' }
GtPdfiCharacterChange >> characterB [
	^characterB
]

{ #category : 'views' }
GtPdfiCharacterChange >> highlightIn: aText offsetA: anInteger offsetB: anotherInteger [
	characterA highlightIn: aText offset: anInteger.
	characterB highlightIn: aText offset: anotherInteger
]

{ #category : 'accessing' }
GtPdfiCharacterChange >> kindName [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiCharacterChange >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		space;
		print: characterA;
		nextPutAll: ' -> ';
		print: characterB
]

{ #category : 'printing' }
GtPdfiCharacterChange >> rowDescription [
	^(self kindName padRightTo: 10) , 'A '
		, (characterA indexDescription padRightTo: 4) , 'B '
		, (characterB indexDescription padRightTo: 4) , characterA description
		, ' -> ' , characterB description
]

{ #category : 'initialization' }
GtPdfiCharacterChange >> setCharacterA: aShownCharacter characterB: anotherShownCharacter [
	characterA := aShownCharacter.
	characterB := anotherShownCharacter
]
