"
I am the abstract root of the findings: something noteworthy about a PDF, found while scanning the file, reading the backend dump, building fonts, pages and their content, or comparing content with the rendering. I hold a subject, a byte range and a description; my subclasses define the severity (error, warning or info), and my kind name is derived from the class name.
"
Class {
	#name : 'GtPdfiFinding',
	#superclass : 'Object',
	#instVars : [
		'subject',
		'range',
		'description'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFinding class >> subject: anObject range: aRange description: aString [
	^self new setSubject: anObject range: aRange description: aString
]

{ #category : 'accessing' }
GtPdfiFinding >> description [
	^description
]

{ #category : 'views' }
GtPdfiFinding >> gtDescriptionFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Description';
		question: 'What does this finding report, and how severe is it?';
		priority: 10;
		text: 
				[self severity name , ' - ' , self kindName , String cr , String cr
					, description]
]

{ #category : 'views' }
GtPdfiFinding >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Where in the bytes is the problem that this finding reports?';
		priority: 30;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiFinding >> gtSubjectFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Subject' -> subject.
			'Range' -> range}]
		on: aView
		title: 'Subject'
		priority: 20)
		question: 'Which object and which byte range is this finding about?';
		yourself
]

{ #category : 'testing' }
GtPdfiFinding >> isUnsupportedFeature: aString [
	^false
]

{ #category : 'accessing' }
GtPdfiFinding >> kindName [
	^(self class name withoutPrefix: 'GtPdfi') withoutSuffix: 'Finding'
]

{ #category : 'printing' }
GtPdfiFinding >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		nextPutAll: ': ';
		nextPutAll: description
]

{ #category : 'accessing' }
GtPdfiFinding >> range [
	^range
]

{ #category : 'initialization' }
GtPdfiFinding >> setSubject: anObject range: aRange description: aString [
	subject := anObject.
	range := aRange.
	description := aString
]

{ #category : 'accessing' }
GtPdfiFinding >> severity [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiFinding >> subject [
	^subject
]
