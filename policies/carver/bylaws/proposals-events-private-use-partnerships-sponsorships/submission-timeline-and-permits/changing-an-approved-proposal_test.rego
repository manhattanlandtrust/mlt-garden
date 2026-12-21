# The examples of Changing an approved proposal, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["changing-an-approved-proposal_test"]

import data.handbook.carver.policies["changing-an-approved-proposal"] as policy
import data.org.fairgarden.events.policies["proposal-changes"] as standard
import rego.v1

# Example: A new date, approved again
# The Executive Committee was told and the Executive Committee approves it.
# The answer should be yes.

# METADATA
# title: "A new date, approved again"
# custom:
#   example:
#     id: "new-date"
#     title: "A new date, approved again"
#     facts: {"executive-told": true, "change-approved": true}
#     expect: {allow: true}
test_new_date if {
	answer := policy.decision with input as {"facts": {"executive-told": true, "change-approved": true}}
	answer.allow == true
}

# Example: Doubled in size, nobody told
# It was not told and the Executive Committee approves it.
# The answer should be no.

# METADATA
# title: "Doubled in size, nobody told"
# custom:
#   example:
#     id: "quiet"
#     title: "Doubled in size, nobody told"
#     facts: {"executive-told": false, "change-approved": true}
#     expect: {allow: false, because: ["told"]}
test_quiet if {
	answer := policy.decision with input as {"facts": {"executive-told": false, "change-approved": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"told"}
}

# What it allows in "A new date, approved again",
# nothing these documents follow refuses outright in the standard it answers.
test_new_date_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"executive-told": true,
			"change-approved": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["changing-an-approved-proposal"].decision`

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
