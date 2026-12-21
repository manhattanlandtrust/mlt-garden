# The examples of An emergency election, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["an-emergency-election_test"]

import data.handbook.carver.policies["an-emergency-election"] as policy
import data.org.fairgarden.membership.policies["vacancy-elections"] as standard
import rego.v1

# Example: The Secretary stepped down
# An office is empty, or held by someone not voted in
# and it is at the next membership meeting.
# The answer should be yes.

# METADATA
# title: "The Secretary stepped down"
# custom:
#   example:
#     id: "stepped-down"
#     title: "The Secretary stepped down"
#     facts: {"office-empty": true, "elected-at-next-meeting": true}
#     expect: {allow: true}
test_stepped_down if {
	answer := policy.decision with input as {"facts": {"office-empty": true, "elected-at-next-meeting": true}}
	answer.allow == true
}

# Example: Every office held
# Every office is held and it is at the next membership meeting.
# The answer should be no.

# METADATA
# title: "Every office held"
# custom:
#   example:
#     id: "none-empty"
#     title: "Every office held"
#     facts: {"office-empty": false, "elected-at-next-meeting": true}
#     expect: {allow: false, because: ["vacancy"]}
test_none_empty if {
	answer := policy.decision with input as {"facts": {"office-empty": false, "elected-at-next-meeting": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"vacancy"}
}

# What it allows in "The Secretary stepped down",
# nothing these documents follow refuses outright in the standard it answers.
test_stepped_down_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"office-empty": true,
			"elected-at-next-meeting": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["an-emergency-election"].decision`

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
