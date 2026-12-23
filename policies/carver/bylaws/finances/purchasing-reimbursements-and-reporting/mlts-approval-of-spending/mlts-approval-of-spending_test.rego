# The examples of MLT’s approval of spending, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["mlts-approval-of-spending_test"]

import data.handbook.carver.policies["mlts-approval-of-spending"] as policy
import rego.v1

# Example: Soil, requested through MLT and approved
# MLT approved it, it is from MLT’s main account,
# or above the threshold MLT sets, it is not paid by a check from the
# sub-account, and the number of authorized signers who signed the check is 0.
# The answer should be yes.

# METADATA
# title: "Soil, requested through MLT and approved"
# custom:
#   example:
#     id: "through-mlt"
#     title: "Soil, requested through MLT and approved"
#     facts:
#       "mlt-approved": true
#       "within-sub-account-threshold": false
#       "paid-by-check": false
#       signers: 0
#     expect: {allow: true}
test_through_mlt if {
	answer := policy.decision with input as {"facts": {
		"mlt-approved": true,
		"within-sub-account-threshold": false,
		"paid-by-check": false,
		"signers": 0,
	}}
	answer.allow == true
}

# Example: A small check from the sub-account, signed by two
# MLT did not approve it, it is from a garden sub-account,
# and no more than the threshold MLT sets, it is paid by a check from the
# sub-account, and the number of authorized signers who signed the check is 2.
# The answer should be yes.

# METADATA
# title: "A small check from the sub-account, signed by two"
# custom:
#   example:
#     id: "small-check"
#     title: "A small check from the sub-account, signed by two"
#     facts:
#       "mlt-approved": false
#       "within-sub-account-threshold": true
#       "paid-by-check": true
#       signers: 2
#     expect: {allow: true}
test_small_check if {
	answer := policy.decision with input as {"facts": {
		"mlt-approved": false,
		"within-sub-account-threshold": true,
		"paid-by-check": true,
		"signers": 2,
	}}
	answer.allow == true
}

# Example: Lumber bought before MLT was asked
# MLT did not approve it, it is from MLT’s main account,
# or above the threshold MLT sets, it is not paid by a check from the
# sub-account, and the number of authorized signers who signed the check is 0.
# The answer should be no, because of (a).

# METADATA
# title: "Lumber bought before MLT was asked"
# custom:
#   example:
#     id: "not-asked"
#     title: "Lumber bought before MLT was asked"
#     facts:
#       "mlt-approved": false
#       "within-sub-account-threshold": false
#       "paid-by-check": false
#       signers: 0
#     expect: {allow: false, because: ["approved"]}
test_not_asked if {
	answer := policy.decision with input as {"facts": {
		"mlt-approved": false,
		"within-sub-account-threshold": false,
		"paid-by-check": false,
		"signers": 0,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# Example: A check with one signature
# MLT approved it, it is from MLT’s main account,
# or above the threshold MLT sets, it is paid by a check from the sub-account,
# and the number of authorized signers who signed the check is 1.
# The answer should be no, because of (b).

# METADATA
# title: "A check with one signature"
# custom:
#   example:
#     id: "one-signature"
#     title: "A check with one signature"
#     facts:
#       "mlt-approved": true
#       "within-sub-account-threshold": false
#       "paid-by-check": true
#       signers: 1
#     expect: {allow: false, because: ["signed"]}
test_one_signature if {
	answer := policy.decision with input as {"facts": {
		"mlt-approved": true,
		"within-sub-account-threshold": false,
		"paid-by-check": true,
		"signers": 1,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"signed"}
}
