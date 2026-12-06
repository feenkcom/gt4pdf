"
I am the deferred content of the examples: one line per destination naming the label of its page, with a link to it.
"
Class {
	#name : 'GtPdfwExamplesDeferredContent',
	#superclass : 'GtPdfwDeferredContent',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'accessing' }
GtPdfwExamplesDeferredContent >> commandsForPage: anInteger context: aDeferredContext [
	"EXPECTED-FACTS W4.5: one line per destination, naming the label of the page it is on, and a link to it"
	^(#('alpha' 'beta') withIndexCollect: 
			[:name :index |
			| baseline |
			baseline := 700 - ((index - 1) * 20).

			{GtPdfwTextCommand
				glyphRun: (GtPdfwFonts sansRegular
						glyphRunFor: name , ' ' , (aDeferredContext
										labelTextOfPageIndex: (aDeferredContext destinationPageIndexOf: name))
						size: 12)
				at: 72 @ baseline
				color: Color black.
			GtPdfwLinkCommand rectangle: (72 @ (baseline - 4) extent: 60 @ 14)
				target: (GtPdfwDestinationTarget name: name)}])
		flatCollect: [:each | each]
]

{ #category : 'printing' }
GtPdfwExamplesDeferredContent >> description [
	^'the labels of the pages of the destinations alpha and beta'
]
