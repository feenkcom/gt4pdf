"
I am the halt policy that never halts: the default of every execution.
"
Class {
	#name : 'GtPdfwNoHalt',
	#superclass : 'GtPdfwHaltPolicy',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoHalt >> description [
	^'no halt'
]

{ #category : 'testing' }
GtPdfwNoHalt >> haltsBefore: anExecution [
	^false
]
