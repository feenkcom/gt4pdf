"
I am the abstract corpus of test PDF documents for GtPdfiCorpusCheck. I answer the expected facts of every document from a facts file; my subclasses provide the bytes of a document by key, the facts file and the facts of diff pairs.
"
Class {
	#name : 'GtPdfiCorpus',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'accessing' }
GtPdfiCorpus >> bytesOf: aKey [
	"The bytes of the document with this key"
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiCorpus >> facts [
	"Key -> the facts of that document"
	^(STONJSON fromString: self factsFile contents) at: 'documents'
]

{ #category : 'accessing' }
GtPdfiCorpus >> factsFile [
	"The corpus-facts.json of this corpus (INSTRUCTIONS §11.3)"
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiCorpus >> keys [
	^self facts keys asSortedCollection asArray
]

{ #category : 'accessing' }
GtPdfiCorpus >> pairFacts [
	"Pair key 'A -> B' -> the facts of that diff pair (INSTRUCTIONS §11.3)"
	^self subclassResponsibility
]
