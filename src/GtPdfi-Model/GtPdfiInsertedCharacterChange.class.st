"
I am a shown character of B left over in a run of unmatched characters, with no character of A that it replaces. My A side is a GtPdfiNoShownCharacter.
"
Class {
	#name : 'GtPdfiInsertedCharacterChange',
	#superclass : 'GtPdfiCharacterChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInsertedCharacterChange class >> character: aShownCharacter [
	^self from: GtPdfiNoShownCharacter new to: aShownCharacter
]

{ #category : 'accessing' }
GtPdfiInsertedCharacterChange >> kindName [
	^'inserted'
]
