# The examples of Announcing an activity, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["announcing-an-activity_test"]

import data.handbook.carver.policies["announcing-an-activity"] as policy
import data.org.fairgarden.events.policies.announcements as standard
import rego.v1

# Example: Announced after approval
# It has been approved.
# The answer should be yes.

# METADATA
# title: "Announced after approval"
# custom:
#   example:
#     id: "after"
#     title: "Announced after approval"
#     facts: {"activity-approved": true}
#     expect: {allow: true}
test_after if {
	answer := policy.decision with input as {"facts": {"activity-approved": true}}
	answer.allow == true
}

# Example: A flyer before approval
# It has not.
# The answer should be no.

# METADATA
# title: "A flyer before approval"
# custom:
#   example:
#     id: "early"
#     title: "A flyer before approval"
#     facts: {"activity-approved": false}
#     expect: {allow: false, because: ["approved"]}
test_early if {
	answer := policy.decision with input as {"facts": {"activity-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "Announced after approval", nothing these documents follow
# refuses outright in the standard it answers.
test_after_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"activity-approved": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["announcing-an-activity"].decision`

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
