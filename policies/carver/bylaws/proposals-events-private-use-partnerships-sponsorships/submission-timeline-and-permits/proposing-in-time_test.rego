# The examples of Proposing in time, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["proposing-in-time_test"]

import data.handbook.carver.policies["proposing-in-time"] as policy
import data.org.fairgarden.events.policies.permits as standard
import rego.v1

# Example: Two months ahead
# It needs a permit, or MLT’s approval and the time between the proposal
# and the event is 42 days.
# The answer should be yes.

# METADATA
# title: "Two months ahead"
# custom:
#   example:
#     id: "early"
#     title: "Two months ahead"
#     facts: {"needs-a-permit": true, "days-ahead": 42}
#     expect: {allow: true}
test_early if {
	answer := policy.decision with input as {"facts": {"needs-a-permit": true, "days-ahead": 42}}
	answer.allow == true
}

# Example: Three weeks ahead
# It needs a permit, or MLT’s approval and the time between the proposal
# and the event is 21 days.
# The answer should be no.

# METADATA
# title: "Three weeks ahead"
# custom:
#   example:
#     id: "three-weeks"
#     title: "Three weeks ahead"
#     facts: {"needs-a-permit": true, "days-ahead": 21}
#     expect: {allow: false, because: ["six-weeks"]}
test_three_weeks if {
	answer := policy.decision with input as {"facts": {"needs-a-permit": true, "days-ahead": 21}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"six-weeks"}
}

# What it allows in "Two months ahead", nothing these documents follow refuses
# outright in the standard it answers.
test_early_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"needs-a-permit": true,
			"days-ahead": 42,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["proposing-in-time"].decision`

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
