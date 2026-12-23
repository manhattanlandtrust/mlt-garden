# The examples of Approving a proposal, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["approving-a-proposal_test"]

import data.handbook.carver.policies["approving-a-proposal"] as policy
import data.org.fairgarden.events.policies["event-approval"] as standard
import rego.v1

# Example: Presented in May, approved
# It was presented at a general member meeting and the Executive Committee voted
# to approve it.
# The answer should be yes.

# METADATA
# title: "Presented in May, approved"
# custom:
#   example:
#     id: "approved"
#     title: "Presented in May, approved"
#     facts: {"discussed-at-meeting": true, "event-endorsed": true}
#     expect: {allow: true}
test_approved if {
	answer := policy.decision with input as {"facts": {"discussed-at-meeting": true, "event-endorsed": true}}
	answer.allow == true
}

# Example: Never presented
# It was not and the Executive Committee voted to approve it.
# The answer should be no, because of (a).

# METADATA
# title: "Never presented"
# custom:
#   example:
#     id: "unheard"
#     title: "Never presented"
#     facts: {"discussed-at-meeting": false, "event-endorsed": true}
#     expect: {allow: false, because: ["discussed"]}
test_unheard if {
	answer := policy.decision with input as {"facts": {"discussed-at-meeting": false, "event-endorsed": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discussed"}
}

# Example: Denied
# It was presented at a general member meeting and it has not.
# The answer should be no, because of (b).

# METADATA
# title: "Denied"
# custom:
#   example:
#     id: "denied"
#     title: "Denied"
#     facts: {"discussed-at-meeting": true, "event-endorsed": false}
#     expect: {allow: false, because: ["voted"]}
test_denied if {
	answer := policy.decision with input as {"facts": {"discussed-at-meeting": true, "event-endorsed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "Presented in May, approved",
# nothing these documents follow refuses outright in the standard it answers.
test_approved_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"discussed-at-meeting": true,
			"event-endorsed": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["approving-a-proposal"].decision`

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
