"
I am a command source over a list of commands.
"
Class {
	#name : 'GtPdfwListCommandSource',
	#superclass : 'GtPdfwCommandSource',
	#instVars : [
		'commands',
		'position',
		'problems'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwListCommandSource class >> commands: aCollection [
	^self commands: aCollection problems: #()
]

{ #category : 'instance creation' }
GtPdfwListCommandSource class >> commands: aCollection problems: aCollectionOfProblems [
	^self new setCommands: (Array withAll: aCollection)
		problems: (Array withAll: aCollectionOfProblems)
]

{ #category : 'testing' }
GtPdfwListCommandSource >> atEnd [
	^position >= commands size
]

{ #category : 'accessing' }
GtPdfwListCommandSource >> commands [
	^commands
]

{ #category : 'accessing' }
GtPdfwListCommandSource >> description [
	^'list of ' , commands size printString , ' commands, '
		, position printString , ' taken'
]

{ #category : 'accessing' }
GtPdfwListCommandSource >> next [
	self atEnd
		ifTrue: [GtPdfwWriterError signal: 'The command source is at its end'].
	position := position + 1.
	^commands at: position
]

{ #category : 'accessing' }
GtPdfwListCommandSource >> pendingCommands [
	^commands allButFirst: position
]

{ #category : 'accessing' }
GtPdfwListCommandSource >> problems [
	^problems
]

{ #category : 'initialization' }
GtPdfwListCommandSource >> setCommands: anArray problems: anArrayOfProblems [
	commands := anArray.
	problems := anArrayOfProblems.
	position := 0
]
