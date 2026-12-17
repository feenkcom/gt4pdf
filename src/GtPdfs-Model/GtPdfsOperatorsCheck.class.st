"
I am oracle check 3: the content operators GtPdfi reads on the recorded pages and their forms are those the commands wrote. I verify every content operator; the oracle reports me only when every page of the file is recorded.
"
Class {
	#name : 'GtPdfsOperatorsCheck',
	#superclass : 'GtPdfsWriterOracleCheck',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsOperatorsCheck >> number [
	^3
]

{ #category : 'accessing' }
GtPdfsOperatorsCheck >> verifiedText [
	^'check 3: the content operators (those read on the recorded pages and their forms are those the commands wrote; reported only when every page is recorded)'
]

{ #category : 'testing' }
GtPdfsOperatorsCheck >> verifiesOperator: aString [
	^true
]
