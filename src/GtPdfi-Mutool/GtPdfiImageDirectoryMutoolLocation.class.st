"
I am the mutool location next to the image, libraries-extra/mutool-1.24.2/mutool.exe in the image directory. I have priority 1 and am present when that file exists.
"
Class {
	#name : 'GtPdfiImageDirectoryMutoolLocation',
	#superclass : 'GtPdfiMutoolLocation',
	#category : 'GtPdfi-Mutool',
	#package : 'GtPdfi-Mutool'
}

{ #category : 'accessing' }
GtPdfiImageDirectoryMutoolLocation >> executable [
	"GT distributions ship mutool next to the image"
	^FileLocator imageDirectory asFileReference / 'libraries-extra'
		/ 'mutool-1.24.2' / 'mutool.exe'
]

{ #category : 'accessing' }
GtPdfiImageDirectoryMutoolLocation >> priority [
	^1
]
