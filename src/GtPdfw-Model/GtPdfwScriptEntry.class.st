"
I am one command of a script or page source, at its index.
"
Class {
	#name : 'GtPdfwScriptEntry',
	#superclass : 'Object',
	#instVars : [
		'script',
		'index'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'views' }
GtPdfwScriptEntry class >> listOf: aScriptOrPageSource question: aString on: aView [
	^(aView columnedList)
		title: 'Commands';
		question: aString;
		priority: 10;
		items: 
				[(1 to: aScriptOrPageSource commands size)
					collect: [:each | self script: aScriptOrPageSource index: each]];
		column: 'Index'
			text: [:each | each index]
			width: 50;
		column: 'Command'
			text: [:each | each command class name]
			width: 200;
		column: 'Description' text: [:each | each command description];
		column: 'Origin'
			text: [:each | each command origin description]
			width: 200
]

{ #category : 'instance creation' }
GtPdfwScriptEntry class >> script: aScriptOrPageSource index: anInteger [
	^self new setScript: aScriptOrPageSource index: anInteger
]

{ #category : 'accessing' }
GtPdfwScriptEntry >> command [
	^script commands at: index
]

{ #category : 'views' }
GtPdfwScriptEntry >> gtDescriptionFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Description';
		question: 'Which command is at this place of the script, and what does it do?';
		priority: 10;
		text: 
				[('Command ' , index printString , ' of '
					, script commands size printString , ': '
					, self command description) asRopedText]
]

{ #category : 'views' }
GtPdfwScriptEntry >> gtPreviewFor: aView [
	<gtView>
	^(aView forward)
		title: 'Preview';
		question: 'What does the page look like up to this command, with the command outlined?';
		priority: 15;
		object: [self preview];
		view: #gtPreviewFor:
]

{ #category : 'accessing' }
GtPdfwScriptEntry >> index [
	^index
]

{ #category : 'previewing' }
GtPdfwScriptEntry >> preview [
	^script previewUpTo: index
]

{ #category : 'printing' }
GtPdfwScriptEntry >> printOn: aStream [
	aStream
		print: index;
		space;
		nextPutAll: self command description
]

{ #category : 'accessing' }
GtPdfwScriptEntry >> script [
	^script
]

{ #category : 'initialization' }
GtPdfwScriptEntry >> setScript: aScriptOrPageSource index: anInteger [
	script := aScriptOrPageSource.
	index := anInteger
]
