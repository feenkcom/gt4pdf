"
I am the error GtPdfiDumpReader signals when a dump is invalid: a missing file, invalid JSON, or a value that breaks the dump format. I carry the path of the offending file or member and prefix it to my description.
"
Class {
	#name : 'GtPdfiDumpFormatError',
	#superclass : 'Error',
	#instVars : [
		'path'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'signalling' }
GtPdfiDumpFormatError class >> signalAt: aPath message: aString [
	^(self new)
		setPath: aPath;
		signal: aString
]

{ #category : 'accessing' }
GtPdfiDumpFormatError >> description [
	^path , ': ' , self messageText
]

{ #category : 'accessing' }
GtPdfiDumpFormatError >> path [
	^path
]

{ #category : 'initialization' }
GtPdfiDumpFormatError >> setPath: aPath [
	path := aPath
]
