"
I answer the Markdown of a Lepiter annotation: classes and methods as code linked to GitHub, pages as wiki links, examples as their label or their preview.
"
Class {
	#name : 'LeGitHubWikiAnnotationWriter',
	#superclass : 'Object',
	#traits : 'TLeAnnotationParseNodeVisitor',
	#classTraits : 'TLeAnnotationParseNodeVisitor classTrait',
	#instVars : [
		'textWriter'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiAnnotationWriter class >> textWriter: aTextWriter [
	^self new setTextWriter: aTextWriter
]

{ #category : 'accessing' }
LeGitHubWikiAnnotationWriter >> export [
	^textWriter pageWriter export
]

{ #category : 'private' }
LeGitHubWikiAnnotationWriter >> labelOf: anAnnotation for: anObject [
	"As GT labels the annotation: a label that starts with # is a message to the object; when the message fails, GT shows the error as the label, and the page reports it"
	| text |
	text := anAnnotation labelNode stringValue.
	(text beginsWith: '#') ifFalse: [^text].
	^[(anObject perform: text allButFirst trimBoth asSymbol) asString]
		on: Error
		do: 
			[:anError |
			self page addProblem: 'Label failed: ' , anAnnotation source.
			anError printString]
]

{ #category : 'accessing' }
LeGitHubWikiAnnotationWriter >> page [
	^textWriter pageWriter page
]

{ #category : 'initialization' }
LeGitHubWikiAnnotationWriter >> setTextWriter: aTextWriter [
	textWriter := aTextWriter
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitAnnotation: anAnnotation [
	self page addProblem: 'Annotation not exported: ' , anAnnotation source.
	^self export codeOf: anAnnotation source
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitClassAnnotation: anAnnotation [
	^anAnnotation imageObject
		ifNil: 
			[self page
				addProblem: 'No class named: ' , anAnnotation referencedClassName.
			self export codeOf: anAnnotation referencedClassName]
		ifNotNil: 
			[:aClass |
			self export linkOfClass: aClass
				code: (anAnnotation hasLabel
						ifTrue: [self labelOf: anAnnotation for: aClass]
						ifFalse: [anAnnotation referencedClassName])]
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitExampleAnnotation: anAnnotation [
	^(textWriter pageWriter resourcesOf: anAnnotation) ifEmpty: 
			[self page addProblem: 'Example not run: ' , anAnnotation source.
			self export codeOf: anAnnotation source]
		ifNotEmpty: [:resources | textWriter pageWriter markdownOf: resources first]
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitFileReferenceAnnotation: anAnnotation [
	^self visitAnnotation: anAnnotation
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitMethodAnnotation: anAnnotation [
	^anAnnotation imageObject
		ifNil: 
			[self page addProblem: 'No method: ' , anAnnotation nameNode source.
			self export codeOf: anAnnotation nameNode source]
		ifNotNil: 
			[:aMethod |
			self export linkOfMethod: aMethod compiledMethod
				code: (anAnnotation hasLabel
						ifTrue: [self labelOf: anAnnotation for: aMethod]
						ifFalse: [anAnnotation nameNode source])]
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitObjectReferenceAnnotation: anAnnotation [
	^self visitAnnotation: anAnnotation
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitPageAnnotation: anAnnotation [
	^textWriter linkToTitle: anAnnotation pageName
		label: (anAnnotation label ifNil: [anAnnotation pageName])
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitPictureAnnotation: anAnnotation [
	^self visitAnnotation: anAnnotation
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitPragmaAnnotation: anAnnotation [
	^self visitAnnotation: anAnnotation
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitSymbolAnnotation: anAnnotation [
	^anAnnotation symbolName
		ifNil: [self visitAnnotation: anAnnotation]
		ifNotNil: [:aName | self export codeOf: '#' , aName]
]

{ #category : 'visiting' }
LeGitHubWikiAnnotationWriter >> visitWordAnnotation: anAnnotation [
	^self visitAnnotation: anAnnotation
]
