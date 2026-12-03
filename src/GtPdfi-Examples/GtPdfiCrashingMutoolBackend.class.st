"
I am a GtPdfiMutoolBackend used by the examples. My extractor script throws an error in every run except the document run, so the whole run and every page run fail and a document shows the per-page fallback of GtPdfiMutoolRunner with its failed pages.
"
Class {
	#name : 'GtPdfiCrashingMutoolBackend',
	#superclass : 'GtPdfiMutoolBackend',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'accessing' }
GtPdfiCrashingMutoolBackend >> extractorScript [
	"Simulates the mutool crashes of §4.3: every run except the document run fails"
	^'if (scriptArgs[3] !== "document") throw new Error("simulated crash");'
		, (String with: Character lf) , super extractorScript
]
