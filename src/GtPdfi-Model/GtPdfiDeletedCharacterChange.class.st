"
I am a shown character of A left over in a run of unmatched characters, with no character of B to replace it. My B side is a GtPdfiNoShownCharacter.
"
Class {
	#name : 'GtPdfiDeletedCharacterChange',
	#superclass : 'GtPdfiCharacterChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDeletedCharacterChange class >> character: aShownCharacter [
	^self from: aShownCharacter to: GtPdfiNoShownCharacter new
]

{ #category : 'accessing' }
GtPdfiDeletedCharacterChange >> kindName [
	^'deleted'
]
