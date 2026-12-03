"
I read a dump from a dump source. I validate manifest.json, the optional run.json, objects.json, the stream files and the page files, signalling a GtPdfiDumpFormatError at the first error, then convert them into a GtPdfiDump. A page whose file is missing but which run.json lists as failed becomes a GtPdfiFailedPageDump.
"
Class {
	#name : 'GtPdfiDumpReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'manifest',
		'run',
		'objects',
		'pages',
		'failedPages'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'reading' }
GtPdfiDumpReader class >> read: aDumpSource [
	^(self new setSource: aDumpSource) read
]

{ #category : 'converting' }
GtPdfiDumpReader >> addObjectEntry: aJson to: aTable [
	(aJson at: 'kind') = 'missing' ifTrue: [^self].
	aTable at: (aJson at: 'num')
		put: (GtPdfiIndirectObject
				number: (aJson at: 'num')
				generation: 0
				value: (self objectValueFrom: aJson)
				range: GtPdfiNoRange new
				revision: GtPdfiNoRevision new
				location: GtPdfiNoLocation new
				table: aTable)
]

{ #category : 'converting' }
GtPdfiDumpReader >> arrayValueFrom: aJson [
	^GtPdfiArray
		items: ((aJson at: 'items') collect: [:each | self valueFrom: each])
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> bboxMember [
	^'bbox' -> 
			[:value :path |
			self
				checkNullOr: value
				at: path
				with: [:rect :rectPath | self checkNumbers: rect at: rectPath count: 4]]
]

{ #category : 'converting' }
GtPdfiDumpReader >> boolValueFrom: aJson [
	^GtPdfiBoolean value: (aJson at: 'value')
]

{ #category : 'checking' }
GtPdfiDumpReader >> check [
	"§4.2: the order of validate_dump.py; the first error stops the reader"
	manifest := self jsonFile: 'manifest.json'.
	self checkManifest: manifest at: 'manifest.json'.
	self hasRunFile
		ifTrue: 
			[run := self jsonFile: 'run.json'.
			self checkRunFile: run at: 'run.json'.
			failedPages := run at: 'failedPages'].
	objects := self jsonFile: 'objects.json'.
	self checkObjectsFile: objects at: 'objects.json'.
	self checkStreamFiles.
	self checkObjectNumbering.
	self checkObjectCount.
	self checkPageNumbering.
	self checkPageCount.
	self checkPageFiles
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> check: aJson at: aPath byKindIn: aDictionary [
	self
		perform: (aDictionary at: (self
						kindOf: aJson
						at: aPath
						in: aDictionary keys))
		with: aJson
		with: aPath
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkAlpha: aJson at: aPath [
	self checkNumber: aJson at: aPath minimum: 0.
	aJson > 1 ifTrue: [self fail: aPath message: 'greater than maximum 1']
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkArray: aJson at: aPath items: aBlock [
	aJson isArray ifFalse: [self fail: aPath message: 'expected an array'].
	aJson doWithIndex: 
			[:each :index |
			aBlock value: each value: aPath , '[' , (index - 1) printString , ']']
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkArrayValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'array' at: path].
			'items' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:item :itemPath | self checkValue: item at: itemPath]]}
]

{ #category : 'checking - manifest' }
GtPdfiDumpReader >> checkBackend: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'name' -> [:value :path | self checkString: value at: path minLength: 1].
			'version'
				-> [:value :path | self checkString: value at: path minLength: 1]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkBoolValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'bool' at: path].
			'value' -> [:value :path | self checkBoolean: value at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkBoolean: aJson at: aPath [
	aJson isBoolean ifFalse: [self fail: aPath message: 'expected a boolean']
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkClipImageMaskEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: {self kindMember: 'clipImageMask'} , self imagePlacementMembers
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkClipPathEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{self kindMember: 'clipPath'.
			'evenOdd' -> [:value :path | self checkBoolean: value at: path].
			self pathMember.
			self bboxMember}
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkClipStrokePathEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{self kindMember: 'clipStrokePath'.
			self pathMember.
			self bboxMember.
			'lineWidth'
				-> [:value :path | self checkNumber: value at: path minimum: 0]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkConst: aJson equals: aValue at: aPath [
	aJson = aValue
		ifFalse: [self fail: aPath message: 'expected const ' , aValue printString]
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkDictEntry: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'key' -> [:value :path | self checkString: value at: path].
			'value' -> [:value :path | self checkValue: value at: path]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkDictValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'dict' at: path].
			'entries' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:entry :entryPath | self checkDictEntry: entry at: entryPath]]}
]

{ #category : 'checking - manifest' }
GtPdfiDumpReader >> checkDocument: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'pdfVersion' -> [:value :path | self checkNullableString: value at: path].
			'pageCount'
				-> [:value :path | self checkInteger: value at: path minimum: 0].
			'repaired' -> [:value :path | self checkBoolean: value at: path].
			'needsPassword' -> [:value :path | self checkBoolean: value at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkEnum: aJson in: aCollection at: aPath [
	(aCollection includes: aJson)
		ifFalse: [self fail: aPath message: aJson printString , ' not in enum']
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkEvent: aJson at: aPath [
	self
		check: aJson
		at: aPath
		byKindIn: self eventCheckers
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkFileName: aJson at: aPath prefix: aPrefix digits: aCount suffix: aSuffix [
	self checkString: aJson at: aPath.
	(self
		isFileName: aJson
		prefix: aPrefix
		digits: aCount
		suffix: aSuffix)
			ifFalse: 
				[self fail: aPath
					message: aJson printString , ' does not match ' , aPrefix , '<digits>'
							, aSuffix]
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkFillPathEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{self kindMember: 'fillPath'.
			'evenOdd' -> [:value :path | self checkBoolean: value at: path].
			self pathMember.
			self bboxMember.
			'colorSpace' -> [:value :path | self checkString: value at: path].
			'color' -> [:value :path | self checkNumbers: value at: path].
			'alpha' -> [:value :path | self checkAlpha: value at: path]}
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkGlyph: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'gid' -> [:value :path | self checkInteger: value at: path].
			'unicode'
				-> [:value :path | self checkInteger: value at: path minimum: -1].
			'font' -> [:value :path | self checkString: value at: path].
			'origin' -> [:value :path | self checkNumbers: value at: path count: 2].
			'size' -> [:value :path | self checkNumber: value at: path].
			'trm' -> [:value :path | self checkNumbers: value at: path count: 6].
			'advance' -> [:value :path | self checkNumber: value at: path]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkHex: aJson at: aPath [
	"Pattern ^([0-9a-f]{2})*$"
	self checkString: aJson at: aPath.
	(aJson size even
		and: [aJson allSatisfy: [:each | '0123456789abcdef' includes: each]])
			ifFalse: 
				[self fail: aPath message: aJson printString , ' is not lowercase hex']
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkImageEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: {self kindMember: 'image'} , self imagePlacementMembers
				, {'alpha' -> [:value :path | self checkAlpha: value at: path]}
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkImageMaskEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: {self kindMember: 'imageMask'} , self imagePlacementMembers , 
					{'colorSpace' -> [:value :path | self checkString: value at: path].
					'color' -> [:value :path | self checkNumbers: value at: path].
					'alpha' -> [:value :path | self checkAlpha: value at: path]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkIntValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'int' at: path].
			'value' -> [:value :path | self checkInteger: value at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkInteger: aJson at: aPath [
	aJson isInteger ifFalse: [self fail: aPath message: 'expected an integer']
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkInteger: aJson at: aPath minimum: aMinimum [
	self checkInteger: aJson at: aPath.
	self checkMinimum: aMinimum of: aJson at: aPath
]

{ #category : 'checking - run' }
GtPdfiDumpReader >> checkInvocation: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'arguments' -> [:value :path | self checkStrings: value at: path].
			'exitStatus' -> [:value :path | self checkInteger: value at: path].
			'stderr' -> [:value :path | self checkStrings: value at: path]}
]

{ #category : 'checking - manifest' }
GtPdfiDumpReader >> checkManifest: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'schema'
				-> [:value :path | self checkConst: value equals: 'gtpdfi-dump' at: path].
			'version' -> [:value :path | self checkConst: value equals: 1 at: path].
			'backend' -> [:value :path | self checkBackend: value at: path].
			'source' -> [:value :path | self checkSource: value at: path].
			'document' -> [:value :path | self checkDocument: value at: path].
			'trailer' -> [:value :path | self checkDictValue: value at: path].
			'objects' -> [:value :path | self checkManifestObjects: value at: path].
			'pages' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:page :pagePath | self checkManifestPage: page at: pagePath]]}
]

{ #category : 'checking - manifest' }
GtPdfiDumpReader >> checkManifestObjects: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'file'
				-> [:value :path | self checkConst: value equals: 'objects.json' at: path].
			'count' -> [:value :path | self checkInteger: value at: path minimum: 0]}
]

{ #category : 'checking - manifest' }
GtPdfiDumpReader >> checkManifestPage: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'number' -> [:value :path | self checkInteger: value at: path minimum: 1].
			'file' -> 
					[:value :path |
					self
						checkFileName: value
						at: path
						prefix: 'pages/'
						digits: 4
						suffix: '.json']}
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkMarkerEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{self kindMember: 'marker'.
			'marker' -> 
					[:value :path |
					self
						checkEnum: value
						in: self markerNames
						at: path].
			'label' -> [:value :path | self checkNullableString: value at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkMinimum: aMinimum of: aNumber at: aPath [
	aNumber < aMinimum
		ifTrue: 
			[self fail: aPath
				message: aNumber printString , ' is less than the minimum '
						, aMinimum printString]
]

{ #category : 'checking - objects' }
GtPdfiDumpReader >> checkMissingObjectEntry: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind'
				-> [:value :path | self checkConst: value equals: 'missing' at: path].
			'num' -> [:value :path | self checkInteger: value at: path minimum: 1]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkNameValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'name' at: path].
			'value' -> [:value :path | self checkString: value at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNullOr: aJson at: aPath with: aBlock [
	"A oneOf of null and one schema is reported at the value's path"
	aJson isNil ifTrue: [^self].
	[aBlock value: aJson value: aPath] on: GtPdfiDumpFormatError
		do: 
			[:error |
			self fail: aPath
				message: 'expected exactly one oneOf match (' , error description , ')']
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkNullValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'null' at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNullableAlpha: aJson at: aPath [
	aJson isNil ifFalse: [self checkAlpha: aJson at: aPath]
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNullableInteger: aJson at: aPath minimum: aMinimum [
	aJson isNil
		ifFalse: [self checkInteger: aJson at: aPath minimum: aMinimum]
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNullableString: aJson at: aPath [
	aJson isNil ifFalse: [self checkString: aJson at: aPath]
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNumber: aJson at: aPath [
	aJson isNumber ifFalse: [self fail: aPath message: 'expected a number']
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNumber: aJson at: aPath minimum: aMinimum [
	self checkNumber: aJson at: aPath.
	self checkMinimum: aMinimum of: aJson at: aPath
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNumbers: aJson at: aPath [
	self
		checkArray: aJson
		at: aPath
		items: [:each :path | self checkNumber: each at: path]
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkNumbers: aJson at: aPath count: anInteger [
	aJson isArray ifFalse: [self fail: aPath message: 'expected an array'].
	aJson size < anInteger
		ifTrue: 
			[self fail: aPath message: 'fewer than ' , anInteger printString , ' items'].
	aJson size > anInteger
		ifTrue: 
			[self fail: aPath message: 'more than ' , anInteger printString , ' items'].
	self checkNumbers: aJson at: aPath
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkObject: aJson at: aPath members: anArray [
	"§4.2: missing required keys in schema order, then unexpected keys in sorted order, then the members in schema order"
	| keys |
	keys := anArray collect: [:each | each key].
	aJson isDictionary
		ifFalse: [self fail: aPath message: 'expected an object'].
	keys do: 
			[:each |
			(aJson includesKey: each)
				ifFalse: [self fail: aPath , '.' , each message: 'missing required key']].
	(self sortedKeysOf: aJson) do: 
			[:each |
			(keys includes: each)
				ifFalse: [self fail: aPath , '.' , each message: 'unexpected key']].
	anArray
		do: [:each | each value value: (aJson at: each key) value: aPath , '.' , each key]
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkObjectCount [
	((manifest at: 'objects') at: 'count')
		= ((objects at: 'objects') size + 1)
			ifFalse: 
				[self fail: 'manifest.json.objects.count'
					message: 'must equal the number of object entries + 1 (object 0)']
]

{ #category : 'checking - objects' }
GtPdfiDumpReader >> checkObjectEntry: aJson at: aPath [
	self
		check: aJson
		at: aPath
		byKindIn: self objectEntryCheckers
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkObjectNumbering [
	(objects at: 'objects') doWithIndex: 
			[:each :index |
			(each at: 'num') = index
				ifFalse: 
					[self fail: 'objects.json.objects[' , (index - 1) printString , '].num'
						message: 'object numbers must be 1, 2, 3, ... without gaps']]
]

{ #category : 'checking - objects' }
GtPdfiDumpReader >> checkObjectsFile: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'objects' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:entry :entryPath | self checkObjectEntry: entry at: entryPath]]}
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkPageCount [
	(manifest at: 'pages') size = ((manifest at: 'document') at: 'pageCount')
		ifFalse: 
			[self fail: 'manifest.json.pages' message: 'must have pageCount entries']
]

{ #category : 'checking - pages' }
GtPdfiDumpReader >> checkPageFile: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'number' -> [:value :path | self checkInteger: value at: path minimum: 1].
			'objectNum'
				-> [:value :path | self checkInteger: value at: path minimum: 1].
			'bounds' -> [:value :path | self checkNumbers: value at: path count: 4].
			'userToDevice'
				-> [:value :path | self checkNumbers: value at: path count: 6].
			'raster' -> 
					[:value :path |
					self
						checkNullOr: value
						at: path
						with: [:raster :rasterPath | self checkRaster: raster at: rasterPath]].
			'sources' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:each :sourcePath | self checkPageSource: each at: sourcePath]]}
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkPageFileOf: aJson at: aPath [
	| name page |
	name := aJson at: 'file'.
	(source includesFile: name)
		ifFalse: 
			[(failedPages includes: (aJson at: 'number')) ifTrue: [^self].
			self fail: aPath , '.file'
				message: name , ' missing and page ' , (aJson at: 'number') printString
						, ' is not in run.json failedPages'].
	page := self jsonFile: name.
	self checkPageFile: page at: name.
	(page at: 'number') = (aJson at: 'number')
		ifFalse: [self fail: name , '.number' message: 'differs from the manifest'].
	((page at: 'raster') notNil
		and: [(source includesFile: ((page at: 'raster') at: 'file')) not])
			ifTrue: 
				[self fail: name , '.raster.file'
					message: ((page at: 'raster') at: 'file') , ' missing'].
	pages at: (aJson at: 'number') put: page
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkPageFiles [
	(manifest at: 'pages') doWithIndex: 
			[:each :index |
			self checkPageFileOf: each
				at: 'manifest.json.pages[' , (index - 1) printString , ']']
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkPageNumbering [
	(manifest at: 'pages') doWithIndex: 
			[:each :index |
			(each at: 'number') = index
				ifFalse: 
					[self fail: 'manifest.json.pages[' , (index - 1) printString , '].number'
						message: 'pages must list numbers 1..pageCount in order']]
]

{ #category : 'checking - pages' }
GtPdfiDumpReader >> checkPageSource: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> 
					[:value :path |
					self
						checkEnum: value
						in: #('pageContents' 'annotation' 'widget')
						at: path].
			'objectNum'
				-> [:value :path | self checkInteger: value at: path minimum: 0].
			'annotsIndex'
				-> [:value :path | self checkNullableInteger: value at: path minimum: 0].
			'annotationType'
				-> [:value :path | self checkNullableString: value at: path].
			'appearanceObjectNum'
				-> [:value :path | self checkNullableInteger: value at: path minimum: 1].
			'operatorNames' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: 
							[:each :namePath |
							self
								checkEnum: each
								in: self operatorNames
								at: namePath]].
			'events' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:each :eventPath | self checkEvent: each at: eventPath]]}
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkPath: aJson at: aPath [
	self
		checkArray: aJson
		at: aPath
		items: 
			[:each :elementPath |
			self
				checkObject: each
				at: elementPath
				members: 
					{'op' -> 
							[:value :path |
							self
								checkEnum: value
								in: #('moveTo' 'lineTo' 'curveTo' 'closePath')
								at: path].
					'points' -> [:value :path | self checkNumbers: value at: path]}]
]

{ #category : 'checking - objects' }
GtPdfiDumpReader >> checkPlainObjectEntry: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind'
				-> [:value :path | self checkConst: value equals: 'object' at: path].
			'num' -> [:value :path | self checkInteger: value at: path minimum: 1].
			'value' -> [:value :path | self checkValue: value at: path]}
]

{ #category : 'checking - pages' }
GtPdfiDumpReader >> checkRaster: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'file' -> 
					[:value :path |
					self
						checkFileName: value
						at: path
						prefix: 'pages/'
						digits: 4
						suffix: '.png'].
			'scale' -> 
					[:value :path |
					self checkNumber: value at: path.
					value > 0
						ifFalse: [self fail: path message: 'not greater than the exclusive minimum 0']].
			'width' -> [:value :path | self checkInteger: value at: path minimum: 1].
			'height' -> [:value :path | self checkInteger: value at: path minimum: 1]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkRealValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'real' at: path].
			'value' -> [:value :path | self checkNumber: value at: path]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkRefValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind' -> [:value :path | self checkConst: value equals: 'ref' at: path].
			'num' -> [:value :path | self checkInteger: value at: path minimum: 0]}
]

{ #category : 'checking - run' }
GtPdfiDumpReader >> checkRunFile: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'schema'
				-> [:value :path | self checkConst: value equals: 'gtpdfi-run' at: path].
			'version' -> [:value :path | self checkConst: value equals: 1 at: path].
			'executable' -> [:value :path | self checkString: value at: path].
			'invocations' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:invocation :invocationPath | self checkInvocation: invocation at: invocationPath]].
			'failedPages' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:page :pagePath | self checkInteger: page at: pagePath minimum: 1]]}
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkShadingEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{self kindMember: 'shading'.
			'ctm' -> [:value :path | self checkNumbers: value at: path count: 6].
			'alpha' -> [:value :path | self checkAlpha: value at: path]}
]

{ #category : 'checking - manifest' }
GtPdfiDumpReader >> checkSource: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'fileName'
				-> [:value :path | self checkString: value at: path minLength: 1].
			'byteSize'
				-> [:value :path | self checkInteger: value at: path minimum: 0]}
]

{ #category : 'checking - objects' }
GtPdfiDumpReader >> checkStreamData: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'rawFile' -> 
					[:value :path |
					self
						checkFileName: value
						at: path
						prefix: 'streams/'
						digits: 0
						suffix: '.raw'].
			'rawLength'
				-> [:value :path | self checkInteger: value at: path minimum: 0].
			'decodedFile' -> 
					[:value :path |
					value isNil
						ifFalse: 
							[self
								checkFileName: value
								at: path
								prefix: 'streams/'
								digits: 0
								suffix: '.decoded']].
			'decodedLength'
				-> [:value :path | self checkNullableInteger: value at: path minimum: 0].
			'decodeError' -> [:value :path | self checkNullableString: value at: path]}
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkStreamFiles [
	(objects at: 'objects') doWithIndex: 
			[:each :index |
			(each includesKey: 'stream')
				ifTrue: 
					[self checkStreamFilesOf: (each at: 'stream')
						at: 'objects.json.objects[' , (index - 1) printString , '].stream']]
]

{ #category : 'checking - cross-file' }
GtPdfiDumpReader >> checkStreamFilesOf: aJson at: aPath [
	#('rawFile' 'decodedFile') do: 
			[:key |
			((aJson at: key) isString
				and: [(source includesFile: (aJson at: key)) not])
					ifTrue: 
						[self fail: aPath , '.' , key
							message: 'file ' , (aJson at: key) , ' does not exist']].
	(source sizeOf: (aJson at: 'rawFile')) = (aJson at: 'rawLength')
		ifFalse: 
			[self fail: aPath , '.rawLength' message: 'differs from the file size']
]

{ #category : 'checking - objects' }
GtPdfiDumpReader >> checkStreamObjectEntry: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind'
				-> [:value :path | self checkConst: value equals: 'stream' at: path].
			'num' -> [:value :path | self checkInteger: value at: path minimum: 1].
			'value' -> [:value :path | self checkDictValue: value at: path].
			'stream' -> [:value :path | self checkStreamData: value at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkString: aJson at: aPath [
	aJson isString ifFalse: [self fail: aPath message: 'expected a string']
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkString: aJson at: aPath minLength: anInteger [
	self checkString: aJson at: aPath.
	aJson size < anInteger
		ifTrue: 
			[self fail: aPath message: 'string shorter than ' , anInteger printString]
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkStringValue: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{'kind'
				-> [:value :path | self checkConst: value equals: 'string' at: path].
			'hex' -> [:value :path | self checkHex: value at: path]}
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> checkStrings: aJson at: aPath [
	self
		checkArray: aJson
		at: aPath
		items: [:each :path | self checkString: each at: path]
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkStrokePathEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{self kindMember: 'strokePath'.
			self pathMember.
			self bboxMember.
			'lineWidth'
				-> [:value :path | self checkNumber: value at: path minimum: 0].
			'colorSpace' -> [:value :path | self checkString: value at: path].
			'color' -> [:value :path | self checkNumbers: value at: path].
			'alpha' -> [:value :path | self checkAlpha: value at: path]}
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> checkTextEvent: aJson at: aPath [
	self
		checkObject: aJson
		at: aPath
		members: 
			{self kindMember: 'text'.
			'mode' -> 
					[:value :path |
					self
						checkEnum: value
						in: #('fill' 'stroke' 'clip' 'clipStroke' 'invisible')
						at: path].
			'glyphs' -> 
					[:value :path |
					self
						checkArray: value
						at: path
						items: [:each :glyphPath | self checkGlyph: each at: glyphPath]].
			'colorSpace' -> [:value :path | self checkNullableString: value at: path].
			'color' -> 
					[:value :path |
					self
						checkNullOr: value
						at: path
						with: [:color :colorPath | self checkNumbers: color at: colorPath]].
			'alpha' -> [:value :path | self checkNullableAlpha: value at: path]}
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> checkValue: aJson at: aPath [
	self
		check: aJson
		at: aPath
		byKindIn: self valueCheckers
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> clipImageMaskEventFrom: aJson [
	^GtPdfiClipImageMaskEvent
		ctm: (GtPdfiMatrix fromArray: (aJson at: 'ctm'))
		bbox: (self rectFrom: (aJson at: 'bbox'))
		width: (aJson at: 'width')
		height: (aJson at: 'height')
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> clipPathEventFrom: aJson [
	^GtPdfiClipPathEvent
		evenOdd: (aJson at: 'evenOdd')
		path: (self pathFrom: (aJson at: 'path'))
		bbox: (self optionalRectFrom: (aJson at: 'bbox'))
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> clipStrokePathEventFrom: aJson [
	^GtPdfiClipStrokePathEvent
		path: (self pathFrom: (aJson at: 'path'))
		bbox: (self optionalRectFrom: (aJson at: 'bbox'))
		lineWidth: (aJson at: 'lineWidth')
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> dataFrom: aJson [
	^aJson isNil ifTrue: [GtPdfiNoData new] ifFalse: [aJson]
]

{ #category : 'converting' }
GtPdfiDumpReader >> decodedPartOf: aJson number: aNumber [
	(aJson at: 'decodedFile') isString
		ifTrue: 
			[^GtPdfiDecodedStream bytes: (source bytesOf: (aJson at: 'decodedFile'))
				name: 'object ' , aNumber printString , ' decoded by the backend'].
	(aJson at: 'decodeError') isString
		ifTrue: [^GtPdfiDecodeFailedStream reason: (aJson at: 'decodeError')].
	^GtPdfiUndecodedStream reason: 'the backend gave no decoded data'
]

{ #category : 'converting' }
GtPdfiDumpReader >> dictValueFrom: aJson [
	^GtPdfiDictionary
		associations: ((aJson at: 'entries') collect: 
					[:each |
					(GtPdfiName value: (each at: 'key'))
						-> (self valueFrom: (each at: 'value'))])
]

{ #category : 'converting' }
GtPdfiDumpReader >> dump [
	| table document |
	table := GtPdfiObjectTable new.
	(objects at: 'objects') do: [:each | self addObjectEntry: each to: table].
	document := manifest at: 'document'.
	^GtPdfiDump
		backendName: ((manifest at: 'backend') at: 'name')
		backendVersion: ((manifest at: 'backend') at: 'version')
		fileName: ((manifest at: 'source') at: 'fileName')
		byteSize: ((manifest at: 'source') at: 'byteSize')
		pdfVersion: (self versionFrom: (document at: 'pdfVersion'))
		pageCount: (document at: 'pageCount')
		repaired: (document at: 'repaired')
		needsPassword: (document at: 'needsPassword')
		trailer: (GtPdfiTrailer
				dictionary: (self valueFrom: (manifest at: 'trailer'))
				range: GtPdfiNoRange new
				table: table)
		objectCount: ((manifest at: 'objects') at: 'count')
		table: table
		pages: self pageDumps
		runRecord: self runRecord
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> eventCheckers [
	^(Dictionary new)
		at: 'fillPath' put: #checkFillPathEvent:at:;
		at: 'strokePath' put: #checkStrokePathEvent:at:;
		at: 'clipPath' put: #checkClipPathEvent:at:;
		at: 'clipStrokePath' put: #checkClipStrokePathEvent:at:;
		at: 'text' put: #checkTextEvent:at:;
		at: 'image' put: #checkImageEvent:at:;
		at: 'imageMask' put: #checkImageMaskEvent:at:;
		at: 'clipImageMask' put: #checkClipImageMaskEvent:at:;
		at: 'shading' put: #checkShadingEvent:at:;
		at: 'marker' put: #checkMarkerEvent:at:;
		yourself
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> eventConverters [
	^(Dictionary new)
		at: 'fillPath' put: #fillPathEventFrom:;
		at: 'strokePath' put: #strokePathEventFrom:;
		at: 'clipPath' put: #clipPathEventFrom:;
		at: 'clipStrokePath' put: #clipStrokePathEventFrom:;
		at: 'text' put: #textEventFrom:;
		at: 'image' put: #imageEventFrom:;
		at: 'imageMask' put: #imageMaskEventFrom:;
		at: 'clipImageMask' put: #clipImageMaskEventFrom:;
		at: 'shading' put: #shadingEventFrom:;
		at: 'marker' put: #markerEventFrom:;
		yourself
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> eventFrom: aJson [
	^self perform: (self eventConverters at: (aJson at: 'kind')) with: aJson
]

{ #category : 'checking' }
GtPdfiDumpReader >> fail: aPath message: aString [
	^GtPdfiDumpFormatError signalAt: aPath message: aString
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> fillPathEventFrom: aJson [
	^GtPdfiFillPathEvent
		evenOdd: (aJson at: 'evenOdd')
		path: (self pathFrom: (aJson at: 'path'))
		bbox: (self optionalRectFrom: (aJson at: 'bbox'))
		colorSpace: (aJson at: 'colorSpace')
		color: (aJson at: 'color') asArray
		alpha: (aJson at: 'alpha')
]

{ #category : 'converting' }
GtPdfiDumpReader >> glyphClassFor: aGid [
	"§7.5: MuPDF reports the extra characters of a multi-character /ToUnicode mapping as glyphs with gid -1"
	^aGid < 0 ifTrue: [GtPdfiCharacterContinuation] ifFalse: [GtPdfiGlyph]
]

{ #category : 'converting' }
GtPdfiDumpReader >> glyphFrom: aJson [
	^(self glyphClassFor: (aJson at: 'gid'))
		gid: (aJson at: 'gid')
		unicode: (aJson at: 'unicode')
		font: (aJson at: 'font')
		origin: ((aJson at: 'origin') at: 1) @ ((aJson at: 'origin') at: 2)
		size: (aJson at: 'size')
		trm: (GtPdfiMatrix fromArray: (aJson at: 'trm'))
		advance: (aJson at: 'advance')
]

{ #category : 'checking' }
GtPdfiDumpReader >> hasRunFile [
	^source includesFile: 'run.json'
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> imageEventFrom: aJson [
	^GtPdfiImageEvent
		ctm: (GtPdfiMatrix fromArray: (aJson at: 'ctm'))
		bbox: (self rectFrom: (aJson at: 'bbox'))
		width: (aJson at: 'width')
		height: (aJson at: 'height')
		alpha: (aJson at: 'alpha')
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> imageMaskEventFrom: aJson [
	^GtPdfiImageMaskEvent
		ctm: (GtPdfiMatrix fromArray: (aJson at: 'ctm'))
		bbox: (self rectFrom: (aJson at: 'bbox'))
		width: (aJson at: 'width')
		height: (aJson at: 'height')
		colorSpace: (aJson at: 'colorSpace')
		color: (aJson at: 'color') asArray
		alpha: (aJson at: 'alpha')
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> imagePlacementMembers [
	^
	{'ctm' -> [:value :path | self checkNumbers: value at: path count: 6].
	'bbox' -> [:value :path | self checkNumbers: value at: path count: 4].
	'width' -> [:value :path | self checkInteger: value at: path minimum: 0].
	'height' -> [:value :path | self checkInteger: value at: path minimum: 0]}
]

{ #category : 'converting' }
GtPdfiDumpReader >> intValueFrom: aJson [
	^GtPdfiInteger value: (aJson at: 'value')
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> isFileName: aString prefix: aPrefix digits: aCount suffix: aSuffix [
	"Patterns ^pages/[0-9]{4}\.json$ and ^streams/[0-9]+\.raw$; aCount 0 means one or more digits"
	| digits |
	((aString beginsWith: aPrefix) and: [aString endsWith: aSuffix])
		ifFalse: [^false].
	aString size > (aPrefix size + aSuffix size) ifFalse: [^false].
	digits := aString copyFrom: aPrefix size + 1
				to: aString size - aSuffix size.
	^(digits allSatisfy: [:each | each between: $0 and: $9])
		and: [aCount = 0 or: [digits size = aCount]]
]

{ #category : 'checking' }
GtPdfiDumpReader >> jsonFile: aName [
	(source includesFile: aName)
		ifFalse: [self fail: aName message: 'file missing'].
	^[STONJSON fromString: (source bytesOf: aName) utf8Decoded] on: Error
		do: 
			[:error |
			self fail: aName
				message: 'not valid JSON (' , error messageText asString , ')']
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> kindMember: aKind [
	^'kind' -> [:value :path | self checkConst: value equals: aKind at: path]
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> kindOf: aJson at: aPath in: aCollection [
	"§4.2: a tagged union is dispatched on its kind; a missing or unknown kind is reported at <union>.kind"
	aJson isDictionary
		ifFalse: [self fail: aPath message: 'expected an object with a kind'].
	(aJson includesKey: 'kind')
		ifFalse: [self fail: aPath , '.kind' message: 'missing required key'].
	(aCollection includes: (aJson at: 'kind'))
		ifFalse: 
			[self fail: aPath , '.kind'
				message: 'unknown kind ' , (aJson at: 'kind') printString].
	^aJson at: 'kind'
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> markerEventFrom: aJson [
	^(aJson at: 'marker') = 'popClip'
		ifTrue: [GtPdfiPopClipEvent label: (self dataFrom: (aJson at: 'label'))]
		ifFalse: 
			[GtPdfiStructureMarkerEvent marker: (aJson at: 'marker')
				label: (self dataFrom: (aJson at: 'label'))]
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> markerNames [
	^#('popClip' 'beginGroup' 'endGroup' 'beginMask' 'endMask' 'beginTile' 'endTile' 'beginLayer' 'endLayer' 'beginStructure' 'endStructure' 'beginMetatext' 'endMetatext')
]

{ #category : 'converting' }
GtPdfiDumpReader >> nameValueFrom: aJson [
	^GtPdfiName value: (aJson at: 'value')
]

{ #category : 'converting' }
GtPdfiDumpReader >> nullValueFrom: aJson [
	^GtPdfiNull absent
]

{ #category : 'checking - objects' }
GtPdfiDumpReader >> objectEntryCheckers [
	^(Dictionary new)
		at: 'object' put: #checkPlainObjectEntry:at:;
		at: 'stream' put: #checkStreamObjectEntry:at:;
		at: 'missing' put: #checkMissingObjectEntry:at:;
		yourself
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> objectNumberFrom: aJson [
	^aJson isNil
		ifTrue: [GtPdfiNoObjectNumber new]
		ifFalse: [GtPdfiObjectNumber number: aJson]
]

{ #category : 'converting' }
GtPdfiDumpReader >> objectValueFrom: aJson [
	| stream |
	(aJson includesKey: 'stream')
		ifFalse: [^self valueFrom: (aJson at: 'value')].
	stream := aJson at: 'stream'.
	^GtPdfiStream
		dictionary: (self valueFrom: (aJson at: 'value'))
		raw: (source bytesOf: (stream at: 'rawFile'))
		rawRange: GtPdfiNoRange new
		decoded: (self decodedPartOf: stream number: (aJson at: 'num'))
		range: GtPdfiNoRange new
]

{ #category : 'checking - pages' }
GtPdfiDumpReader >> operatorNames [
	^#('w' 'J' 'j' 'M' 'd' 'ri' 'i' 'q' 'Q' 'cm' 'm' 'l' 'c' 'v' 'y' 'h' 're' 'S' 's' 'f' 'F' 'f*' 'B' 'B*' 'b' 'b*' 'n' 'W' 'W*' 'BT' 'ET' 'Tc' 'Tw' 'Tz' 'TL' 'Tf' 'Tr' 'Ts' 'Td' 'TD' 'Tm' 'T*' 'Tj' 'TJ' '''' '"' 'd0' 'd1' 'CS' 'cs' 'SCN' 'scn' 'G' 'g' 'RG' 'rg' 'K' 'k' 'sh' 'Do' 'MP' 'DP' 'BMC' 'BDC' 'EMC' 'BX' 'EX')
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> optionalRectFrom: aJson [
	^aJson isNil ifTrue: [GtPdfiNoRect new] ifFalse: [self rectFrom: aJson]
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> pageDumpFrom: aJson [
	^GtPdfiPageDump
		number: (aJson at: 'number')
		objectNum: (aJson at: 'objectNum')
		bounds: (self rectFrom: (aJson at: 'bounds'))
		userToDevice: (GtPdfiMatrix fromArray: (aJson at: 'userToDevice'))
		raster: (self rasterFrom: (aJson at: 'raster'))
		sources: ((aJson at: 'sources')
				collect: [:each | self sourceDumpFrom: each])
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> pageDumps [
	^(manifest at: 'pages') collect: 
			[:each |
			pages
				at: (each at: 'number')
				ifPresent: [:page | self pageDumpFrom: page]
				ifAbsent: 
					[GtPdfiFailedPageDump number: (each at: 'number') file: (each at: 'file')]]
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> pathElementClasses [
	^(Dictionary new)
		at: 'moveTo' put: GtPdfiPathMoveTo;
		at: 'lineTo' put: GtPdfiPathLineTo;
		at: 'curveTo' put: GtPdfiPathCurveTo;
		at: 'closePath' put: GtPdfiPathClose;
		yourself
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> pathFrom: anArray [
	^GtPdfiPath
		elements: (anArray collect: 
					[:each |
					(self pathElementClasses at: (each at: 'op'))
						points: (self pointsFrom: (each at: 'points'))])
]

{ #category : 'checking - events' }
GtPdfiDumpReader >> pathMember [
	^'path' -> [:value :path | self checkPath: value at: path]
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> pointsFrom: anArray [
	^(1 to: anArray size - 1 by: 2)
		collect: [:index | (anArray at: index) @ (anArray at: index + 1)]
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> rasterFrom: aJson [
	aJson isNil ifTrue: [^GtPdfiNoRaster new].
	^GtPdfiRaster
		pngBytes: (source bytesOf: (aJson at: 'file'))
		scale: (aJson at: 'scale')
		width: (aJson at: 'width')
		height: (aJson at: 'height')
]

{ #category : 'reading' }
GtPdfiDumpReader >> read [
	self check.
	^self dump
]

{ #category : 'converting' }
GtPdfiDumpReader >> realValueFrom: aJson [
	^GtPdfiReal value: (aJson at: 'value') asFloat
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> rectFrom: anArray [
	^GtPdfiRect
		left: (anArray at: 1)
		top: (anArray at: 2)
		right: (anArray at: 3)
		bottom: (anArray at: 4)
]

{ #category : 'converting' }
GtPdfiDumpReader >> refValueFrom: aJson [
	^GtPdfiReference number: (aJson at: 'num')
]

{ #category : 'converting' }
GtPdfiDumpReader >> runRecord [
	self hasRunFile ifFalse: [^GtPdfiNoRunRecord new].
	^GtPdfiRunRecord
		executable: (run at: 'executable')
		invocations: ((run at: 'invocations') collect: 
					[:each |
					GtPdfiInvocation
						arguments: (each at: 'arguments')
						exitStatus: (each at: 'exitStatus')
						stderr: (each at: 'stderr')])
		failedPages: failedPages
]

{ #category : 'initialization' }
GtPdfiDumpReader >> setSource: aDumpSource [
	source := aDumpSource.
	manifest := Dictionary new.
	run := Dictionary new.
	objects := Dictionary new.
	pages := Dictionary new.
	failedPages := #()
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> shadingEventFrom: aJson [
	^GtPdfiShadingEvent ctm: (GtPdfiMatrix fromArray: (aJson at: 'ctm'))
		alpha: (aJson at: 'alpha')
]

{ #category : 'checking - generic' }
GtPdfiDumpReader >> sortedKeysOf: aDictionary [
	^aDictionary keys
		asSortedCollection: [:first :second | GtPdfiValue string: first precedes: second]
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> sourceDumpFrom: aJson [
	^GtPdfiSourceDump
		kind: (aJson at: 'kind')
		objectNum: (aJson at: 'objectNum')
		annotsIndex: (self dataFrom: (aJson at: 'annotsIndex'))
		annotationType: (self dataFrom: (aJson at: 'annotationType'))
		appearanceObjectNum: (self
				objectNumberFrom: (aJson at: 'appearanceObjectNum'))
		operatorNames: (aJson at: 'operatorNames')
		events: ((aJson at: 'events') collect: [:each | self eventFrom: each])
]

{ #category : 'converting' }
GtPdfiDumpReader >> stringValueFrom: aJson [
	^GtPdfiString bytes: (ByteArray readHexFrom: (aJson at: 'hex'))
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> strokePathEventFrom: aJson [
	^GtPdfiStrokePathEvent
		path: (self pathFrom: (aJson at: 'path'))
		bbox: (self optionalRectFrom: (aJson at: 'bbox'))
		lineWidth: (aJson at: 'lineWidth')
		colorSpace: (aJson at: 'colorSpace')
		color: (aJson at: 'color') asArray
		alpha: (aJson at: 'alpha')
]

{ #category : 'converting - events' }
GtPdfiDumpReader >> textEventFrom: aJson [
	^GtPdfiTextEvent
		mode: (self textModes at: (aJson at: 'mode')) new
		glyphs: ((aJson at: 'glyphs') collect: [:each | self glyphFrom: each])
		colorSpace: (self dataFrom: (aJson at: 'colorSpace'))
		color: (self dataFrom: (aJson at: 'color'))
		alpha: (self dataFrom: (aJson at: 'alpha'))
]

{ #category : 'converting - pages' }
GtPdfiDumpReader >> textModes [
	^(Dictionary new)
		at: 'fill' put: GtPdfiFillTextMode;
		at: 'stroke' put: GtPdfiStrokeTextMode;
		at: 'clip' put: GtPdfiClipTextMode;
		at: 'clipStroke' put: GtPdfiClipStrokeTextMode;
		at: 'invisible' put: GtPdfiInvisibleTextMode;
		yourself
]

{ #category : 'checking - values' }
GtPdfiDumpReader >> valueCheckers [
	^(Dictionary new)
		at: 'null' put: #checkNullValue:at:;
		at: 'bool' put: #checkBoolValue:at:;
		at: 'int' put: #checkIntValue:at:;
		at: 'real' put: #checkRealValue:at:;
		at: 'name' put: #checkNameValue:at:;
		at: 'string' put: #checkStringValue:at:;
		at: 'array' put: #checkArrayValue:at:;
		at: 'dict' put: #checkDictValue:at:;
		at: 'ref' put: #checkRefValue:at:;
		yourself
]

{ #category : 'converting' }
GtPdfiDumpReader >> valueConverters [
	^(Dictionary new)
		at: 'null' put: #nullValueFrom:;
		at: 'bool' put: #boolValueFrom:;
		at: 'int' put: #intValueFrom:;
		at: 'real' put: #realValueFrom:;
		at: 'name' put: #nameValueFrom:;
		at: 'string' put: #stringValueFrom:;
		at: 'array' put: #arrayValueFrom:;
		at: 'dict' put: #dictValueFrom:;
		at: 'ref' put: #refValueFrom:;
		yourself
]

{ #category : 'converting' }
GtPdfiDumpReader >> valueFrom: aJson [
	^self perform: (self valueConverters at: (aJson at: 'kind')) with: aJson
]

{ #category : 'converting' }
GtPdfiDumpReader >> versionFrom: aJson [
	aJson isNil ifTrue: [^GtPdfiNoVersion new].
	^[GtPdfiVersion fromString: aJson] on: Error
		do: [:error | GtPdfiNoVersion new]
]
