"
I am a geometry check that could not run because mutool is not available; I do not fail.
"
Class {
	#name : 'GtPdfwSkippedGeometryCheck',
	#superclass : 'Object',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfw-Tools',
	#package : 'GtPdfw-Tools'
}

{ #category : 'instance creation' }
GtPdfwSkippedGeometryCheck class >> reason: aString [
	^self new setReason: aString
]

{ #category : 'accessing' }
GtPdfwSkippedGeometryCheck >> cells [
	^#()
]

{ #category : 'views' }
GtPdfwSkippedGeometryCheck >> gtReasonFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Cells';
		question: 'Which cells of 16 x 16 pixels differ between the preview and the mutool raster?';
		priority: 10;
		text: [reason asRopedText]
]

{ #category : 'testing' }
GtPdfwSkippedGeometryCheck >> isSuccess [
	"A check that cannot run does not fail (WRITER.md §W14.2)"
	^true
]

{ #category : 'printing' }
GtPdfwSkippedGeometryCheck >> printOn: aStream [
	aStream
		nextPutAll: 'geometry check ';
		nextPutAll: reason
]

{ #category : 'accessing' }
GtPdfwSkippedGeometryCheck >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfwSkippedGeometryCheck >> setReason: aString [
	reason := aString
]

{ #category : 'testing' }
GtPdfwSkippedGeometryCheck >> wasRun [
	^false
]
