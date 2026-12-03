"
I am the corpus stored in the corpus folder under GtPdfiFixtures specDirectory: the documents are the PDF files named by their keys, and the facts come from corpus-facts.json and pair-facts.json.
"
Class {
	#name : 'GtPdfiFileCorpus',
	#superclass : 'GtPdfiCorpus',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'accessing' }
GtPdfiFileCorpus >> bytesOf: aKey [
	"The key is the PDF's file name in the corpus directory"
	^(self directory / aKey) binaryContents
]

{ #category : 'accessing' }
GtPdfiFileCorpus >> directory [
	^GtPdfiFixtures specDirectory / 'corpus'
]

{ #category : 'accessing' }
GtPdfiFileCorpus >> factsFile [
	^self directory / 'corpus-facts.json'
]

{ #category : 'accessing' }
GtPdfiFileCorpus >> pairFacts [
	^(STONJSON fromString: (self directory / 'pair-facts.json') contents)
		at: 'pairs'
]
