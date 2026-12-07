"
I build the ICC version 2.1 display profile of sRGB that PDF/A output intents name, from the numbers of IEC 61966-2-1, with the same bytes on every platform (WRITER.md §W5.11).
"
Class {
	#name : 'GtPdfwSrgbProfile',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwSrgbProfile >> bytes [
	"ICC.1:2001-04 §6: the 128-byte header, the tag table, then the tag data, each on a four-byte boundary; the three curves share their data"
	| tags tableSize data offsets |
	tags := self tags.
	tableSize := 4 + (12 * tags size).
	data := WriteStream on: ByteArray new.
	offsets := IdentityDictionary new.
	tags do: 
			[:each |
			offsets at: each value
				ifAbsentPut: 
					[| offset |
					offset := 128 + tableSize + data position.
					data
						nextPutAll: each value;
						nextPutAll: (ByteArray new: (4 - (each value size \\ 4)) \\ 4).
					offset]].
	^ByteArray streamContents: 
			[:aStream |
			aStream
				nextPutAll: (self headerOfSize: 128 + tableSize + data position);
				nextPutAll: (self uint32: tags size).
			tags do: 
					[:each |
					aStream
						nextPutAll: each key asByteArray;
						nextPutAll: (self uint32: (offsets at: each value));
						nextPutAll: (self uint32: each value size)].
			aStream nextPutAll: data contents]
]

{ #category : 'private' }
GtPdfwSrgbProfile >> curve [
	"ICC.1:2001-04 §6.5.3: curveType sampled at 1024 points"
	^ByteArray streamContents: 
			[:aStream |
			aStream
				nextPutAll: 'curv' asByteArray;
				nextPutAll: (ByteArray new: 4);
				nextPutAll: (self uint32: 1024).
			0 to: 1023
				do: [:each | aStream nextPutAll: (self uint16: (self linearOf: each / 1023))]]
]

{ #category : 'private' }
GtPdfwSrgbProfile >> descriptionOf: aString [
	"ICC.1:2001-04 §6.5.17: textDescriptionType with an ASCII description and empty Unicode and ScriptCode parts"
	^ByteArray streamContents: 
			[:aStream |
			aStream
				nextPutAll: 'desc' asByteArray;
				nextPutAll: (ByteArray new: 4);
				nextPutAll: (self uint32: aString size + 1);
				nextPutAll: aString asByteArray;
				nextPut: 0;
				nextPutAll: (ByteArray new: 8 + 2 + 1 + 67)]
]

{ #category : 'views' }
GtPdfwSrgbProfile >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'Which ICC profile is this, of which size, with which tags?';
		priority: 10;
		items: 
				[{'size' -> self bytes size}
					, (self tags collect: [:each | each key -> each value size])];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value printString]
]

{ #category : 'private' }
GtPdfwSrgbProfile >> headerOfSize: anInteger [
	"ICC.1:2001-04 §6.1: version 2.1, a display device in RGB with an XYZ connection space, a fixed date so the bytes never change, the D50 illuminant"
	^ByteArray streamContents: 
			[:aStream |
			aStream
				nextPutAll: (self uint32: anInteger);
				nextPutAll: (ByteArray new: 4);
				nextPutAll: #[2 16 0 0];
				nextPutAll: 'mntr' asByteArray;
				nextPutAll: 'RGB ' asByteArray;
				nextPutAll: 'XYZ ' asByteArray.
			#(2026 1 1 0 0 0) do: [:each | aStream nextPutAll: (self uint16: each)].
			aStream
				nextPutAll: 'acsp' asByteArray;
				nextPutAll: (ByteArray new: 28);
				nextPutAll: (self s15Fixed16: 9642 / 10000);
				nextPutAll: (self s15Fixed16: 1);
				nextPutAll: (self s15Fixed16: 8249 / 10000);
				nextPutAll: (ByteArray new: 48)]
]

{ #category : 'private' }
GtPdfwSrgbProfile >> integerFifthRootOf: aNumber [
	"The largest integer whose fifth power is at most aNumber, by Newton's method from above"
	| n x next |
	n := aNumber floor.
	n < 2 ifTrue: [^n].
	x := 1 bitShift: n highBit // 5 + 1.
	
	[next := (4 * x + (n // (x raisedTo: 4))) // 5.
	next < x]
			whileTrue: [x := next].
	^x
]

{ #category : 'private' }
GtPdfwSrgbProfile >> linearOf: aFraction [
	"IEC 61966-2-1 §5.2: the decoded value in 1/65535, computed with integers so every platform writes the same table; t^2.4 is the fifth root of t^12"
	| t scale |
	aFraction <= (4045 / 100000)
		ifTrue: [^(aFraction / (1292 / 100) * 65535) rounded].
	t := (aFraction + (55 / 1000)) / (1055 / 1000).
	scale := 2 raisedTo: 32.
	^((self integerFifthRootOf: (t raisedTo: 12) * (65535 * scale raisedTo: 5))
		floor + (scale / 2))
		// scale
]

{ #category : 'private' }
GtPdfwSrgbProfile >> s15Fixed16: aNumber [
	^self uint32: (aNumber * 65536) rounded
]

{ #category : 'private' }
GtPdfwSrgbProfile >> tags [
	"ICC.1:2001-04 §6.3: the tags a three-component matrix/TRC display profile requires; colorants are the IEC 61966-2-1 primaries adapted to D50 (Bradford), the white point is D65"
	| curve |
	curve := self curve.
	^
	{'desc' -> (self descriptionOf: 'sRGB IEC61966-2.1').
	'cprt' -> (self textOf: 'No copyright, use freely').
	'wtpt' -> (self xyzOf: #(9504559 10000000 10890578)).
	'rXYZ' -> (self xyzOf: #(4360747 2225045 139322)).
	'gXYZ' -> (self xyzOf: #(3850649 7168786 971045)).
	'bXYZ' -> (self xyzOf: #(1430804 606169 7141733)).
	'rTRC' -> curve.
	'gTRC' -> curve.
	'bTRC' -> curve}
]

{ #category : 'private' }
GtPdfwSrgbProfile >> textOf: aString [
	"ICC.1:2001-04 §6.5.18: textType"
	^ByteArray streamContents: 
			[:aStream |
			aStream
				nextPutAll: 'text' asByteArray;
				nextPutAll: (ByteArray new: 4);
				nextPutAll: aString asByteArray;
				nextPut: 0]
]

{ #category : 'private' }
GtPdfwSrgbProfile >> uint16: anInteger [
	^(ByteArray new: 2)
		unsignedShortAt: 1 put: anInteger bigEndian: true;
		yourself
]

{ #category : 'private' }
GtPdfwSrgbProfile >> uint32: anInteger [
	^(ByteArray new: 4)
		unsignedLongAt: 1 put: anInteger bigEndian: true;
		yourself
]

{ #category : 'private' }
GtPdfwSrgbProfile >> xyzOf: anArrayOfTenMillionths [
	"ICC.1:2001-04 §6.5.26: XYZType with one XYZ number"
	^ByteArray streamContents: 
			[:aStream |
			aStream
				nextPutAll: 'XYZ ' asByteArray;
				nextPutAll: (ByteArray new: 4).
			anArrayOfTenMillionths
				do: [:each | aStream nextPutAll: (self s15Fixed16: each / 10000000)]]
]
