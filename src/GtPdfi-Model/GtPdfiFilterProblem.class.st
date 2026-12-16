"
I am the notification a stream filter signals when it decodes damaged data anyway, for example a final ASCII85 group of a single digit, which it ignores. GtPdfiDecodingFilter>>decode:name: resumes me and adds my message, after the filter name, to the problems of the outcome, so the bytes are kept and the scan still reports a GtPdfiStreamDecodeFailedFinding.
"
Class {
	#name : 'GtPdfiFilterProblem',
	#superclass : 'Notification',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}
