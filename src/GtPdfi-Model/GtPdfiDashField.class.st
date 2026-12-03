"
I am the dash pattern field of the graphics state, set by d and by the /D entry of an ExtGState. I compare as the dash array and the phase, and describe myself as [array] phase.
"
Class {
	#name : 'GtPdfiDashField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiDashField >> descriptionIn: aGraphicsState [
	^String streamContents: 
			[:stream |
			stream nextPut: $[.
			aGraphicsState dashArray do: [:each | stream print: each]
				separatedBy: [stream space].
			stream
				nextPutAll: '] ';
				print: aGraphicsState dashPhase]
]

{ #category : 'accessing' }
GtPdfiDashField >> extGStateKey [
	^'D'
]

{ #category : 'accessing' }
GtPdfiDashField >> name [
	^'dash'
]

{ #category : 'accessing' }
GtPdfiDashField >> valueIn: aGraphicsState [
	"INSTRUCTIONS §14.3: the dash compares as its array and its phase"
	^Array with: aGraphicsState dashArray asArray
		with: aGraphicsState dashPhase
]
