"
I am the absent text map. A CIDFont and a missing font always have me, and a Type0 font has me when it has no /ToUnicode stream. I map no code and answer a GtPdfiNoCodeText for every code; falling back from me answers the other map itself.
"
Class {
	#name : 'GtPdfiNoTextMap',
	#superclass : 'GtPdfiTextMap',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoTextMap >> codeTexts [
	^#()
]

{ #category : 'combining' }
GtPdfiNoTextMap >> fallbackTo: aTextMap [
	^aTextMap
]

{ #category : 'testing' }
GtPdfiNoTextMap >> includesCodeValue: anInteger [
	^false
]

{ #category : 'printing' }
GtPdfiNoTextMap >> kindName [
	^'no'
]

{ #category : 'accessing' }
GtPdfiNoTextMap >> textOf: aCode [
	^GtPdfiNoCodeText new
]
