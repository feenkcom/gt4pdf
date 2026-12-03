"
I represent the popClip marker recorded by the backend, which ends the most recent clip. Unlike other markers I give one actual unit, of kind popClip and without area.
"
Class {
	#name : 'GtPdfiPopClipEvent',
	#superclass : 'GtPdfiMarkerEvent',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPopClipEvent class >> label: aLabel [
	^self marker: 'popClip' label: aLabel
]

{ #category : 'attribution' }
GtPdfiPopClipEvent >> unitKind [
	^GtPdfiUnitKind popClip
]
