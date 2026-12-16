"
I decode stream data for GtPdfiScanner. I build the filter chain of the stream from /Filter and /DecodeParms (a GtPdfiStreamFilter for each filter, ending in GtPdfiNoFilter): a /DecodeParms array pairs with a filter array and a dictionary with a single filter, as MuPDF and pdf.js read them, and indirect entries resolve in the table of the dictionary's owner (one that names no object gives a GtPdfiUnresolvedFilter). Running the chain answers a GtPdfiDecodedStream, GtPdfiEncodedImageData after an image filter, a GtPdfiUnsupportedEncodingStream for an unknown filter or predictor, or a GtPdfiDecodeFailedStream for malformed data or parameters.
"
Class {
	#name : 'GtPdfiStreamDecoder',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiStreamDecoder >> decode: aByteArray dictionary: aDictionary name: aString [
	^(self filterChainIn: aDictionary) decode: aByteArray name: aString
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> filterChainIn: aDictionary [
	"PDF 32000-1 §7.3.8.2: the filters apply in the order of /Filter; an array of filters takes the dictionaries of a /DecodeParms array at the same positions, and a single filter a /DecodeParms dictionary, as MuPDF and pdf.js pair them; null stands for the defaults"
	| unresolved filterValue filters parameters chain |
	unresolved := [:reason | ^GtPdfiUnresolvedFilter reason: reason].
	filterValue := self
				resolved: (aDictionary at: 'Filter')
				key: 'Filter'
				ifUnresolved: unresolved.
	filters := (self filtersIn: filterValue)
				collect: [:each | self resolved: each key: 'Filter' ifUnresolved: unresolved].
	parameters := (self parametersIn: (self
						resolved: (aDictionary at: 'DecodeParms')
						key: 'DecodeParms'
						ifUnresolved: unresolved)
				for: filterValue)
					collect: [:each | self resolved: each key: 'DecodeParms' ifUnresolved: unresolved].
	chain := GtPdfiNoFilter new.
	filters size to: 1
		by: -1
		do: 
			[:index |
			chain := GtPdfiStreamFilter
						forValue: (filters at: index)
						parameters: (parameters at: index ifAbsent: [GtPdfiDictionary empty])
								dictionaryOrEmpty
						next: chain].
	^chain
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> filtersIn: aValue [
	^aValue filterItems
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> parametersIn: aValue for: aFilterValue [
	^aFilterValue parameterItemsFrom: aValue
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> refersToObjects: aDictionary [
	^(aDictionary at: 'Filter') references notEmpty
		or: [(aDictionary at: 'DecodeParms') references notEmpty]
]

{ #category : 'decoding' }
GtPdfiStreamDecoder >> resolved: aValue key: aString ifUnresolved: aBlock [
	"PDF 32000-1 §7.3.10: /Filter, /DecodeParms and their items may be indirect references"
	^aValue resolvedIfMissing: 
			[aBlock value: 'the /' , aString , ' reference ' , aValue printString
						, ' names no object']
]
