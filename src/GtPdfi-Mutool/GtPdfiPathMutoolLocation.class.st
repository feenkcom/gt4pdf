"
I am the mutool location that runs the command mutool through the PATH, using a GtPdfiExecutableOnPath. I have priority 2 and am present on every platform except Windows.
"
Class {
	#name : 'GtPdfiPathMutoolLocation',
	#superclass : 'GtPdfiMutoolLocation',
	#category : 'GtPdfi-Mutool',
	#package : 'GtPdfi-Mutool'
}

{ #category : 'accessing' }
GtPdfiPathMutoolLocation >> executable [
	^GtPdfiExecutableOnPath name: 'mutool'
]

{ #category : 'testing' }
GtPdfiPathMutoolLocation >> isPresent [
	"Outside Windows mutool is assumed to be on the PATH; the user adds it there"
	^OSPlatform current isWindows not
]

{ #category : 'accessing' }
GtPdfiPathMutoolLocation >> priority [
	^2
]
