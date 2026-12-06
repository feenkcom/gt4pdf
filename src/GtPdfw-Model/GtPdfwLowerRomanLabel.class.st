"
I label pages with lower-case roman numerals (/S /r).
"
Class {
	#name : 'GtPdfwLowerRomanLabel',
	#superclass : 'GtPdfwPageLabel',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwLowerRomanLabel >> numberText: anInteger [
	"Roman numerals in lower case, as PDF viewers show /S /r"
	| rest |
	rest := anInteger.
	^String streamContents: 
			[:aStream |
			#(1000 'm' 900 'cm' 500 'd' 400 'cd' 100 'c' 90 'xc' 50 'l' 40 'xl' 10 'x' 9 'ix' 5 'v' 4 'iv' 1 'i')
				pairsDo: 
					[:value :letters |
					[rest >= value] whileTrue: 
							[aStream nextPutAll: letters.
							rest := rest - value]]]
]

{ #category : 'accessing' }
GtPdfwLowerRomanLabel >> styleDescription [
	^'lower roman'
]

{ #category : 'accessing' }
GtPdfwLowerRomanLabel >> styleName [
	^'r'
]
