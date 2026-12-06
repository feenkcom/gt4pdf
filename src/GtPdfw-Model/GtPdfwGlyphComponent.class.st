"
I am one component of a composite TrueType glyph: the glyph index and the offset of its index field (rewritten in subsets), the flags, the two arguments and the 2x2 transform.
"
Class {
	#name : 'GtPdfwGlyphComponent',
	#superclass : 'Object',
	#instVars : [
		'glyphIndex',
		'indexOffset',
		'flags',
		'arguments',
		'transform'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphComponent class >> glyphIndex: aGlyph indexOffset: anOffset flags: aFlags arguments: anArray transform: aTransformArray [
	^self new
		setGlyphIndex: aGlyph
		indexOffset: anOffset
		flags: aFlags
		arguments: anArray
		transform: aTransformArray
]

{ #category : 'accessing' }
GtPdfwGlyphComponent >> arguments [
	^arguments
]

{ #category : 'accessing' }
GtPdfwGlyphComponent >> flags [
	^flags
]

{ #category : 'accessing' }
GtPdfwGlyphComponent >> glyphIndex [
	^glyphIndex
]

{ #category : 'accessing' }
GtPdfwGlyphComponent >> indexOffset [
	^indexOffset
]

{ #category : 'testing' }
GtPdfwGlyphComponent >> isPositionedByOffsets [
	"TrueType glyf, ARGS_ARE_XY_VALUES: the arguments are offsets; otherwise they are point numbers to match"
	^(flags bitAnd: 16r0002) ~= 0
]

{ #category : 'accessing' }
GtPdfwGlyphComponent >> matrix [
	^GtPdfwMatrix
		a: transform first
		b: transform second
		c: transform third
		d: transform fourth
		e: self offset x
		f: self offset y
]

{ #category : 'accessing' }
GtPdfwGlyphComponent >> offset [
	"WRITER.md §W7.7: components positioned by point matching are placed at offset 0"
	^self isPositionedByOffsets
		ifTrue: [arguments first @ arguments second]
		ifFalse: [0 @ 0]
]

{ #category : 'printing' }
GtPdfwGlyphComponent >> printOn: aStream [
	aStream
		nextPutAll: 'component glyph ';
		print: glyphIndex;
		nextPutAll: ' flags 16r';
		nextPutAll: (GtPdfwValue hexOf: flags digits: 4)
]

{ #category : 'initialization' }
GtPdfwGlyphComponent >> setGlyphIndex: aGlyph indexOffset: anOffset flags: aFlags arguments: anArray transform: aTransformArray [
	glyphIndex := aGlyph.
	indexOffset := anOffset.
	flags := aFlags.
	arguments := anArray.
	transform := aTransformArray
]

{ #category : 'accessing' }
GtPdfwGlyphComponent >> transform [
	^transform
]
