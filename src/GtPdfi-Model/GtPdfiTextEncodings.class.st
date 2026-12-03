"
I hold, on the class side, the tables and functions for decoding text: the WinAnsi, MacRoman and Standard base encodings, the code points of the standard Latin glyph names and of uniXXXX and uXXXX names, UTF-16BE decoding with surrogate pairs, and the U+ description of a string.
"
Class {
	#name : 'GtPdfiTextEncodings',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'tables' }
GtPdfiTextEncodings class >> baseEncodings [
	^(Dictionary new)
		at: 'WinAnsiEncoding' put: self winAnsiEncoding;
		at: 'MacRomanEncoding' put: self macRomanEncoding;
		at: 'StandardEncoding' put: self standardEncoding;
		yourself
]

{ #category : 'decoding' }
GtPdfiTextEncodings class >> codePointOfName: aString [
	"INSTRUCTIONS §7.8: a name is read up to its first period; 0 for a name without text"
	| name |
	name := aString copyUpTo: $..
	^self latinNames at: name ifAbsent: [self codePointOfUnicodeName: name]
]

{ #category : 'decoding' }
GtPdfiTextEncodings class >> codePointOfUnicodeName: aString [
	"INSTRUCTIONS §7.8: uniXXXX and uXXXX with exactly four hex digits, not a surrogate"
	| value |
	(aString matchesRegex: '(uni|u)[0-9A-Fa-f]{4}') ifFalse: [^0].
	value := Integer readFrom: (aString last: 4) asUppercase base: 16.
	^(value between: 16rD800 and: 16rDFFF) ifTrue: [0] ifFalse: [value]
]

{ #category : 'tables' }
GtPdfiTextEncodings class >> latinNameCodePoints [
	"INSTRUCTIONS §7.8, text-encodings.json: the 229 glyph names of the standard Latin character set and their code points"
	^#('A' 16r0041 'AE' 16r00C6 'Aacute' 16r00C1 'Acircumflex' 16r00C2 'Adieresis' 16r00C4 'Agrave' 16r00C0 'Aring' 16r00C5 'Atilde' 16r00C3 'B' 16r0042 'C' 16r0043 'Ccedilla' 16r00C7 'D' 16r0044 'E' 16r0045 'Eacute' 16r00C9 'Ecircumflex' 16r00CA 'Edieresis' 16r00CB 'Egrave' 16r00C8 'Eth' 16r00D0 'Euro' 16r20AC 'F' 16r0046 'G' 16r0047 'H' 16r0048 'I' 16r0049 'Iacute' 16r00CD 'Icircumflex' 16r00CE 'Idieresis' 16r00CF 'Igrave' 16r00CC 'J' 16r004A 'K' 16r004B 'L' 16r004C 'Lslash' 16r0141 'M' 16r004D 'N' 16r004E 'Ntilde' 16r00D1 'O' 16r004F 'OE' 16r0152 'Oacute' 16r00D3 'Ocircumflex' 16r00D4 'Odieresis' 16r00D6 'Ograve' 16r00D2 'Oslash' 16r00D8 'Otilde' 16r00D5 'P' 16r0050 'Q' 16r0051 'R' 16r0052 'S' 16r0053 'Scaron' 16r0160 'T' 16r0054 'Thorn' 16r00DE 'U' 16r0055 'Uacute' 16r00DA 'Ucircumflex' 16r00DB 'Udieresis' 16r00DC 'Ugrave' 16r00D9 'V' 16r0056 'W' 16r0057 'X' 16r0058 'Y' 16r0059 'Yacute' 16r00DD 'Ydieresis' 16r0178 'Z' 16r005A 'Zcaron' 16r017D 'a' 16r0061 'aacute' 16r00E1 'acircumflex' 16r00E2 'acute' 16r00B4 'adieresis' 16r00E4 'ae' 16r00E6 'agrave' 16r00E0 'ampersand' 16r0026 'aring' 16r00E5 'asciicircum' 16r005E 'asciitilde' 16r007E 'asterisk' 16r002A 'at' 16r0040 'atilde' 16r00E3 'b' 16r0062 'backslash' 16r005C 'bar' 16r007C 'braceleft' 16r007B 'braceright' 16r007D 'bracketleft' 16r005B 'bracketright' 16r005D 'breve' 16r02D8 'brokenbar' 16r00A6 'bullet' 16r2022 'c' 16r0063 'caron' 16r02C7 'ccedilla' 16r00E7 'cedilla' 16r00B8 'cent' 16r00A2 'circumflex' 16r02C6 'colon' 16r003A 'comma' 16r002C 'copyright' 16r00A9 'currency' 16r00A4 'd' 16r0064 'dagger' 16r2020 'daggerdbl' 16r2021 'degree' 16r00B0 'dieresis' 16r00A8 'divide' 16r00F7 'dollar' 16r0024 'dotaccent' 16r02D9 'dotlessi' 16r0131 'e' 16r0065 'eacute' 16r00E9 'ecircumflex' 16r00EA 'edieresis' 16r00EB 'egrave' 16r00E8 'eight' 16r0038 'ellipsis' 16r2026 'emdash' 16r2014 'endash' 16r2013 'equal' 16r003D 'eth' 16r00F0 'exclam' 16r0021 'exclamdown' 16r00A1 'f' 16r0066 'fi' 16rFB01 'five' 16r0035 'fl' 16rFB02 'florin' 16r0192 'four' 16r0034 'fraction' 16r2044 'g' 16r0067 'germandbls' 16r00DF 'grave' 16r0060 'greater' 16r003E 'guillemotleft' 16r00AB 'guillemotright' 16r00BB 'guilsinglleft' 16r2039 'guilsinglright' 16r203A 'h' 16r0068 'hungarumlaut' 16r02DD 'hyphen' 16r002D 'i' 16r0069 'iacute' 16r00ED 'icircumflex' 16r00EE 'idieresis' 16r00EF 'igrave' 16r00EC 'j' 16r006A 'k' 16r006B 'l' 16r006C 'less' 16r003C 'logicalnot' 16r00AC 'lslash' 16r0142 'm' 16r006D 'macron' 16r00AF 'minus' 16r2212 'mu' 16r00B5 'multiply' 16r00D7 'n' 16r006E 'nine' 16r0039 'ntilde' 16r00F1 'numbersign' 16r0023 'o' 16r006F 'oacute' 16r00F3 'ocircumflex' 16r00F4 'odieresis' 16r00F6 'oe' 16r0153 'ogonek' 16r02DB 'ograve' 16r00F2 'one' 16r0031 'onehalf' 16r00BD 'onequarter' 16r00BC 'onesuperior' 16r00B9 'ordfeminine' 16r00AA 'ordmasculine' 16r00BA 'oslash' 16r00F8 'otilde' 16r00F5 'p' 16r0070 'paragraph' 16r00B6 'parenleft' 16r0028 'parenright' 16r0029 'percent' 16r0025 'period' 16r002E 'periodcentered' 16r00B7 'perthousand' 16r2030 'plus' 16r002B 'plusminus' 16r00B1 'q' 16r0071 'question' 16r003F 'questiondown' 16r00BF 'quotedbl' 16r0022 'quotedblbase' 16r201E 'quotedblleft' 16r201C 'quotedblright' 16r201D 'quoteleft' 16r2018 'quoteright' 16r2019 'quotesinglbase' 16r201A 'quotesingle' 16r0027 'r' 16r0072 'registered' 16r00AE 'ring' 16r02DA 's' 16r0073 'scaron' 16r0161 'section' 16r00A7 'semicolon' 16r003B 'seven' 16r0037 'six' 16r0036 'slash' 16r002F 'space' 16r0020 'sterling' 16r00A3 't' 16r0074 'thorn' 16r00FE 'three' 16r0033 'threequarters' 16r00BE 'threesuperior' 16r00B3 'tilde' 16r02DC 'trademark' 16r2122 'two' 16r0032 'twosuperior' 16r00B2 'u' 16r0075 'uacute' 16r00FA 'ucircumflex' 16r00FB 'udieresis' 16r00FC 'ugrave' 16r00F9 'underscore' 16r005F 'v' 16r0076 'w' 16r0077 'x' 16r0078 'y' 16r0079 'yacute' 16r00FD 'ydieresis' 16r00FF 'yen' 16r00A5 'z' 16r007A 'zcaron' 16r017E 'zero' 16r0030)
]

{ #category : 'tables' }
GtPdfiTextEncodings class >> latinNames [
	| names pairs |
	pairs := self latinNameCodePoints.
	names := Dictionary new.
	1 to: pairs size
		by: 2
		do: [:index | names at: (pairs at: index) put: (pairs at: index + 1)].
	^names
]

{ #category : 'tables' }
GtPdfiTextEncodings class >> macRomanEncoding [
	"INSTRUCTIONS §7.8, text-encodings.json: one code point per code, 0 for no text"
	^#(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 16r0020 16r0021 16r0022 16r0023 16r0024 16r0025 16r0026 16r0027 16r0028 16r0029 16r002A 16r002B 16r002C 16r002D 16r002E 16r002F 16r0030 16r0031 16r0032 16r0033 16r0034 16r0035 16r0036 16r0037 16r0038 16r0039 16r003A 16r003B 16r003C 16r003D 16r003E 16r003F 16r0040 16r0041 16r0042 16r0043 16r0044 16r0045 16r0046 16r0047 16r0048 16r0049 16r004A 16r004B 16r004C 16r004D 16r004E 16r004F 16r0050 16r0051 16r0052 16r0053 16r0054 16r0055 16r0056 16r0057 16r0058 16r0059 16r005A 16r005B 16r005C 16r005D 16r005E 16r005F 16r0060 16r0061 16r0062 16r0063 16r0064 16r0065 16r0066 16r0067 16r0068 16r0069 16r006A 16r006B 16r006C 16r006D 16r006E 16r006F 16r0070 16r0071 16r0072 16r0073 16r0074 16r0075 16r0076 16r0077 16r0078 16r0079 16r007A 16r007B 16r007C 16r007D 16r007E 0 16r00C4 16r00C5 16r00C7 16r00C9 16r00D1 16r00D6 16r00DC 16r00E1 16r00E0 16r00E2 16r00E4 16r00E3 16r00E5 16r00E7 16r00E9 16r00E8 16r00EA 16r00EB 16r00ED 16r00EC 16r00EE 16r00EF 16r00F1 16r00F3 16r00F2 16r00F4 16r00F6 16r00F5 16r00FA 16r00F9 16r00FB 16r00FC 16r2020 16r00B0 16r00A2 16r00A3 16r00A7 16r2022 16r00B6 16r00DF 16r00AE 16r00A9 16r2122 16r00B4 16r00A8 16r203A 16r00C6 16r00D8 0 16r00B1 16r2020 16r2021 16r00A5 16r00B5 16r00B6 16r2022 16r201A 16r201E 16r201D 16r00AA 16r00BA 16r2030 16r00E6 16r00F8 16r00BF 16r00A1 16r00AC 16r02C6 16r0192 16r00AF 16r02D8 16r00AB 16r00BB 16r2026 16r0020 16r00C0 16r00C3 16r00D5 16r0152 16r0153 16r2013 16r2014 16r201C 16r201D 16r2018 16r2019 16r00F7 0 16r00FF 16r0178 16r2044 16r00A4 16r2039 16r203A 16rFB01 16rFB02 16r2021 16r00B7 16r201A 16r201E 16r2030 16r00C2 16r00CA 16r00C1 16r00CB 16r00C8 16r00CD 16r00CE 16r00CF 16r00CC 16r00D3 16r00D4 0 16r00D2 16r00DA 16r00DB 16r00D9 16r0131 16r02C6 16r02DC 16r00AF 16r02D8 16r02D9 16r02DA 16r00B8 16r02DD 16r02DB 16r02C7)
]

{ #category : 'decoding' }
GtPdfiTextEncodings class >> nextCharacterOf: someUnits at: anIndex on: aStream [
	"Answers how many units the character used"
	| unit |
	unit := someUnits at: anIndex.
	((unit between: 16rD800 and: 16rDBFF) and: 
			[anIndex < someUnits size
				and: [(someUnits at: anIndex + 1) between: 16rDC00 and: 16rDFFF]])
		ifTrue: 
			[aStream
				nextPut: (Character value: 16r10000 + (unit - 16rD800 bitShift: 10)
								+ ((someUnits at: anIndex + 1) - 16rDC00)).
			^2].
	aStream
		nextPut: (Character value: ((unit between: 16rD800 and: 16rDFFF)
						ifTrue: [16rFFFD]
						ifFalse: [unit])).
	^1
]

{ #category : 'tables' }
GtPdfiTextEncodings class >> standardEncoding [
	"INSTRUCTIONS §7.8, text-encodings.json: one code point per code, 0 for no text"
	^#(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 16r0020 16r0021 16r0022 16r0023 16r0024 16r0025 16r0026 16r2019 16r0028 16r0029 16r002A 16r002B 16r002C 16r002D 16r002E 16r002F 16r0030 16r0031 16r0032 16r0033 16r0034 16r0035 16r0036 16r0037 16r0038 16r0039 16r003A 16r003B 16r003C 16r003D 16r003E 16r003F 16r0040 16r0041 16r0042 16r0043 16r0044 16r0045 16r0046 16r0047 16r0048 16r0049 16r004A 16r004B 16r004C 16r004D 16r004E 16r004F 16r0050 16r0051 16r0052 16r0053 16r0054 16r0055 16r0056 16r0057 16r0058 16r0059 16r005A 16r005B 16r005C 16r005D 16r005E 16r005F 16r2018 16r0061 16r0062 16r0063 16r0064 16r0065 16r0066 16r0067 16r0068 16r0069 16r006A 16r006B 16r006C 16r006D 16r006E 16r006F 16r0070 16r0071 16r0072 16r0073 16r0074 16r0075 16r0076 16r0077 16r0078 16r0079 16r007A 16r007B 16r007C 16r007D 16r007E 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 16r00A1 16r00A2 16r00A3 16r2044 16r00A5 16r0192 16r00A7 16r00A4 16r0027 16r201C 16r00AB 16r2039 16r203A 16rFB01 16rFB02 0 16r2013 16r2020 16r2021 16r00B7 0 16r00B6 16r2022 16r201A 16r201E 16r201D 16r00BB 16r2026 16r2030 0 16r00BF 0 16r0060 16r00B4 16r02C6 16r02DC 16r00AF 16r02D8 16r02D9 16r00A8 0 16r02DA 16r00B8 0 16r02DD 16r02DB 16r02C7 16r2014 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 16r00C6 0 16r00AA 0 0 0 0 16r0141 16r00D8 16r0152 16r00BA 0 0 0 0 0 16r00E6 0 0 0 16r0131 0 0 16r0142 16r00F8 16r0153 16r00DF 0 0 0 0)
]

{ #category : 'decoding' }
GtPdfiTextEncodings class >> stringFromUtf16: aByteArray [
	"INSTRUCTIONS §7.8: UTF-16BE; a surrogate pair is one character, an unpaired surrogate is U+FFFD"
	| units |
	units := (1 to: aByteArray size - 1 by: 2)
				collect: [:index | ((aByteArray at: index) bitShift: 8) + (aByteArray at: index + 1)].
	^String streamContents: 
			[:stream |
			| position |
			position := 1.
			[position <= units size] whileTrue: 
					[position := position
								+ (self nextCharacterOf: units at: position on: stream)]]
]

{ #category : 'printing' }
GtPdfiTextEncodings class >> unicodeDescriptionOf: aString [
	^' ' join: (aString asArray
				collect: [:each | 'U+' , (each asInteger printPaddedWith: $0 to: 4 base: 16)])
]

{ #category : 'tables' }
GtPdfiTextEncodings class >> winAnsiEncoding [
	"INSTRUCTIONS §7.8, text-encodings.json: one code point per code, 0 for no text"
	^#(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 16r0020 16r0021 16r0022 16r0023 16r0024 16r0025 16r0026 16r0027 16r0028 16r0029 16r002A 16r002B 16r002C 16r002D 16r002E 16r002F 16r0030 16r0031 16r0032 16r0033 16r0034 16r0035 16r0036 16r0037 16r0038 16r0039 16r003A 16r003B 16r003C 16r003D 16r003E 16r003F 16r0040 16r0041 16r0042 16r0043 16r0044 16r0045 16r0046 16r0047 16r0048 16r0049 16r004A 16r004B 16r004C 16r004D 16r004E 16r004F 16r0050 16r0051 16r0052 16r0053 16r0054 16r0055 16r0056 16r0057 16r0058 16r0059 16r005A 16r005B 16r005C 16r005D 16r005E 16r005F 16r0060 16r0061 16r0062 16r0063 16r0064 16r0065 16r0066 16r0067 16r0068 16r0069 16r006A 16r006B 16r006C 16r006D 16r006E 16r006F 16r0070 16r0071 16r0072 16r0073 16r0074 16r0075 16r0076 16r0077 16r0078 16r0079 16r007A 16r007B 16r007C 16r007D 16r007E 16r2022 16r20AC 16r2022 16r201A 16r0192 16r201E 16r2026 16r2020 16r2021 16r02C6 16r2030 16r0160 16r2039 16r0152 16r2022 16r017D 16r2022 16r2022 16r2018 16r2019 16r201C 16r201D 16r2022 16r2013 16r2014 16r02DC 16r2122 16r0161 16r203A 16r0153 16r2022 16r017E 16r0178 16r0020 16r00A1 16r00A2 16r00A3 16r00A4 16r00A5 16r00A6 16r00A7 16r00A8 16r00A9 16r00AA 16r00AB 16r00AC 16r002D 16r00AE 16r00AF 16r00B0 16r00B1 16r00B2 16r00B3 16r00B4 16r00B5 16r00B6 16r00B7 16r00B8 16r00B9 16r00BA 16r00BB 16r00BC 16r00BD 16r00BE 16r00BF 16r00C0 16r00C1 16r00C2 16r00C3 16r00C4 16r00C5 16r00C6 16r00C7 16r00C8 16r00C9 16r00CA 16r00CB 16r00CC 16r00CD 16r00CE 16r00CF 16r00D0 16r00D1 16r00D2 16r00D3 16r00D4 16r00D5 16r00D6 16r00D7 16r00D8 16r00D9 16r00DA 16r00DB 16r00DC 16r00DD 16r00DE 16r00DF 16r00E0 16r00E1 16r00E2 16r00E3 16r00E4 16r00E5 16r00E6 16r00E7 16r00E8 16r00E9 16r00EA 16r00EB 16r00EC 16r00ED 16r00EE 16r00EF 16r00F0 16r00F1 16r00F2 16r00F3 16r00F4 16r00F5 16r00F6 16r00F7 16r00F8 16r00F9 16r00FA 16r00FB 16r00FC 16r00FD 16r00FE 16r00FF)
]
