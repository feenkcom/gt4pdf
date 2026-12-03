"
I am a trailer keyword and its dictionary in the file, holding the GtPdfiTrailer built from it.
"
Class {
	#name : 'GtPdfiTrailerSegment',
	#superclass : 'GtPdfiSegment',
	#instVars : [
		'trailer'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiTrailerSegment class >> range: aRange trailer: aTrailer [
	^(self range: aRange) setTrailer: aTrailer
]

{ #category : 'views' }
GtPdfiTrailerSegment >> gtValueTreeFor: aView [
	<gtView>
	^(aView forward)
		title: 'Value tree';
		question: 'Which entries does the trailer dictionary of this segment contain?';
		priority: 5;
		object: [trailer dictionary];
		view: #gtValueTreeFor:
]

{ #category : 'testing' }
GtPdfiTrailerSegment >> isTrailerSegment [
	^true
]

{ #category : 'accessing' }
GtPdfiTrailerSegment >> kindName [
	^'trailer'
]

{ #category : 'initialization' }
GtPdfiTrailerSegment >> setTrailer: aTrailer [
	trailer := aTrailer
]

{ #category : 'accessing' }
GtPdfiTrailerSegment >> trailer [
	^trailer
]

{ #category : 'accessing' }
GtPdfiTrailerSegment >> trailers [
	^Array with: trailer
]
