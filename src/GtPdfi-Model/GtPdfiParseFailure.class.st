"
I am the error that GtPdfiObjectParser, and so also GtPdfiContentTokenizer, signals on bytes it cannot parse, carrying the byte position. The scanner, the object reader and the content tokenizer catch me and go on, treating the bytes as malformed, unrecognized or skipped instead of failing.
"
Class {
	#name : 'GtPdfiParseFailure',
	#superclass : 'Error',
	#instVars : [
		'position'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiParseFailure >> position [
	^position
]

{ #category : 'accessing' }
GtPdfiParseFailure >> position: anInteger [
	position := anInteger
]
