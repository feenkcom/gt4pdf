"
I am a composition that PDF cannot draw; I keep its name for the fallback feature.
"
Class {
	#name : 'GtPdfwSpartaOtherComposition',
	#superclass : 'GtPdfwSpartaComposition',
	#instVars : [
		'name'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwSpartaOtherComposition class >> named: aString [
	^self new setName: aString
]

{ #category : 'testing' }
GtPdfwSpartaOtherComposition >> featuresForAlpha: aNumber [
	^{'the ' , name , ' composition'}
]

{ #category : 'initialization' }
GtPdfwSpartaOtherComposition >> setName: aString [
	name := aString
]
