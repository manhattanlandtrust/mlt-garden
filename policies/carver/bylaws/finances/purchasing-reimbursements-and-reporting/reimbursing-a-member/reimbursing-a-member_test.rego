# The examples of Reimbursing a member, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["reimbursing-a-member_test"]

import data.handbook.carver.policies["reimbursing-a-member"] as policy
import data.org.fairgarden.finances.policies.reimbursement as standard
import rego.v1

# Example: Approved soil, receipt in hand
# The purchase was approved in advance and they gave the receipt.
# The answer should be yes.

# METADATA
# title: "Approved soil, receipt in hand"
# custom:
#   example:
#     id: "soil"
#     title: "Approved soil, receipt in hand"
#     facts: {"approved-first": true, "receipt-given": true}
#     expect: {allow: true}
test_soil if {
	answer := policy.decision with input as {"facts": {"approved-first": true, "receipt-given": true}}
	answer.allow == true
}

# Example: Bought first, asked after
# It was not approved first and they gave the receipt.
# The answer should be no.

# METADATA
# title: "Bought first, asked after"
# custom:
#   example:
#     id: "unapproved"
#     title: "Bought first, asked after"
#     facts: {"approved-first": false, "receipt-given": true}
#     expect: {allow: false, because: ["approved"]}
test_unapproved if {
	answer := policy.decision with input as {"facts": {"approved-first": false, "receipt-given": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# Example: The receipt lost
# The purchase was approved in advance and there is no receipt.
# The answer should be no.

# METADATA
# title: "The receipt lost"
# custom:
#   example:
#     id: "no-receipt"
#     title: "The receipt lost"
#     facts: {"approved-first": true, "receipt-given": false}
#     expect: {allow: false, because: ["approved"]}
test_no_receipt if {
	answer := policy.decision with input as {"facts": {"approved-first": true, "receipt-given": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "Approved soil, receipt in hand",
# nothing these documents follow refuses outright in the standard it answers.
test_soil_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"approved-first": true,
			"receipt-given": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["reimbursing-a-member"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
