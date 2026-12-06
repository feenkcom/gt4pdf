"
I am announced by a player after every step, step back, restart or run, so that its views update.
"
Class {
	#name : 'GtPdfwPlayerStepped',
	#superclass : 'Announcement',
	#instVars : [
		'player'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPlayerStepped class >> player: aPlayer [
	^self new setPlayer: aPlayer
]

{ #category : 'accessing' }
GtPdfwPlayerStepped >> player [
	^player
]

{ #category : 'initialization' }
GtPdfwPlayerStepped >> setPlayer: aPlayer [
	player := aPlayer
]
