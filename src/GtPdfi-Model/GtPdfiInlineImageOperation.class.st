"
I am an operation of the BI operator, an inline image. My operands are the entries of the image dictionary, keys and values in order, followed by the image data; my Image dictionary view shows the entries and the data size.
"
Class {
	#name : 'GtPdfiInlineImageOperation',
	#superclass : 'GtPdfiDrawingOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiInlineImageOperation >> categoryNoun [
	^'inline image'
]

{ #category : 'accessing' }
GtPdfiInlineImageOperation >> dataSize [
	^operands last bytes size
]

{ #category : 'views' }
GtPdfiInlineImageOperation >> gtImageDictionaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Image dictionary';
		question: 'Which dictionary entries and how many data bytes does this inline image have?';
		priority: 1;
		items: 
				[(self imageEntries collect: [:each | each key key -> each value key])
					, (Array with: 'data' -> (self dataSize printString , ' bytes'))];
		column: 'Key'
			text: [:each | each key]
			width: 120;
		column: 'Value' text: [:each | each value]
]

{ #category : 'accessing' }
GtPdfiInlineImageOperation >> imageEntries [
	"INSTRUCTIONS §7.1: the dictionary entries, keys and values in order, come before the image data"
	^(1 to: operands size - 2 by: 2)
		collect: [:each | (operands at: each) -> (operands at: each + 1)]
]
