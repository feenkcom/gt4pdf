"
I am a backend event without geometry: a marker such as popClip, beginGroup or endLayer, with an optional label. My fact key is marker: followed by the marker name; GtPdfiPopClipEvent and GtPdfiStructureMarkerEvent are my subclasses.
"
Class {
	#name : 'GtPdfiMarkerEvent',
	#superclass : 'GtPdfiEvent',
	#instVars : [
		'marker',
		'label'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMarkerEvent class >> marker: aString label: aLabel [
	^self new setMarker: aString label: aLabel
]

{ #category : 'accessing' }
GtPdfiMarkerEvent >> details [
	^label printString
]

{ #category : 'accessing' }
GtPdfiMarkerEvent >> factKey [
	^'marker:' , marker
]

{ #category : 'views' }
GtPdfiMarkerEvent >> geometryItems [
	^
	{'Kind' -> self factKey.
	'Marker' -> marker.
	'Label' -> label}
]

{ #category : 'accessing' }
GtPdfiMarkerEvent >> kindName [
	^'marker'
]

{ #category : 'accessing' }
GtPdfiMarkerEvent >> label [
	^label
]

{ #category : 'accessing' }
GtPdfiMarkerEvent >> marker [
	^marker
]

{ #category : 'printing' }
GtPdfiMarkerEvent >> printOn: aStream [
	aStream nextPutAll: self factKey
]

{ #category : 'initialization' }
GtPdfiMarkerEvent >> setMarker: aString label: aLabel [
	marker := aString.
	label := aLabel
]
